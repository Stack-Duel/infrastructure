# infrastructure

Stack Duel Infrastructure

## Layout

```
terraform/
  modules/
    app-platform/   Shared module: resource group(s), Container App (Linux
                     container, websockets work natively), Azure SQL
                     Database (serverless, Always Free limit), storage
                     account, static web app client, Log Analytics + App
                     Insights, subscription budget,
                     (redirect URLs, allowlist, JWT template, Svix).
  environments/
    scrum/           Non-prod/dev environment. Container App scaled to
                      zero by default, Azure SQL serverless on the Always
                      Free limit.
    prod/            Production environment. Applied only from a cut
                      release/vX.Y.Z branch.
```

Everything in the `app-platform` module targets Azure's Always Free tier
(Container Apps consumption grant, Azure SQL serverless free limit, Static
Web Apps Free plan, Blob Storage). There is no 12-month-free or trial-credit
resource anywhere in this config, so it runs the same way on a Pay-As-You-Go
subscription.

## Setup

To run this repository you need to first run `az login`.

Create a `secret.tfvars` file in the environment directory you're working in
and fill in secret values (see that environment's `variables.tf` for the
full list). `*.tfvars` is gitignored — never commit one.

### Scrum

```bash
cd terraform/environments/scrum
terraform init
terraform plan -var-file="secret.tfvars"
terraform apply -var-file="secret.tfvars"
```

## Pipelines

Both environments are HCP Terraform workspaces (`stackduel/Scrum` and
`stackduel/Production`) in the CLI-driven workflow. GitHub Actions uploads the
configuration and HCP executes the run; approval lives in GitHub environments.

| Workflow | Trigger | Gate | Applies |
| --- | --- | --- | --- |
| `terraform.yml` | pull request | none | nothing (fmt, validate, test, plan) |
| `infracost.yml` | pull request | none | nothing (comments the cost change) |
| `apply-scrum.yml` | push to `main` under `terraform/` | `Scrum` reviewer | `environments/scrum` |
| `auto-tag-release.yml` | create `release/vX.Y.Z` | `Production` reviewer | nothing (tags, publishes release) |
| `apply-production.yml` | push to `release/**` | `Production` reviewer | `environments/prod` |

Cutting a release is the promotion step. Scrum has already applied the commit
on `main`, so branching `release/vX.Y.Z` from `main` tags it and applies the
same configuration to production after approval.

```bash
git switch main && git pull
git switch -c release/v1.4.0
git push -u origin release/v1.4.0
```

To apply a specific commit instead, run `Apply Production` manually with
`target_ref`.

Apply output is written to a file and never echoed: terraform prints app
settings and connection strings in clear text and this repository is public.
Only an allowlisted summary of action counts and resource addresses reaches
the job summary, and a tripwire suppresses even that if anything secret
shaped survives the allowlist.

### Cost estimation

`infracost.yml` at the repository root declares both environments as projects.
Infracost parses the HCL directly, so it needs no Azure or HCP credentials,
and it comments the monthly delta on pull requests that touch `terraform/`.
The workflow skips itself when `INFRACOST_API_KEY` is absent.

Most of this configuration is on Azure's Always Free tier, so expect the
estimate to be near zero and to flag anything that silently leaves it.

### Prerequisites

- `TF_API_TOKEN`, an HCP team token with apply rights on both workspaces. It
  already exists as a repository secret, which the environment jobs inherit.
  Scoping it to the `Scrum` and `Production` environments instead would keep
  it out of pull request workflows.
- Workspace variables in HCP, since nothing is passed from CI. Scrum needs
  `contact_emails`, `subscription_id`, `aiven_api_token`, `aiven_project_name`,
  `aiven_cloud_name` and `aiven_pg_plan`; production needs `subscription_id`.
  The first four are declared sensitive in `variables.tf`, so mark them
  sensitive in the workspace too.
- `TF_PLAN_PROD` as a repository variable set to `true` to include production
  in pull request plans.
- `INFRACOST_API_KEY` as a repository secret, from `infracost auth login`.
  Without it the cost workflow is skipped rather than failed.

## Notes

- The container app's `image` is set to a placeholder quickstart image and
  then ignored (`lifecycle.ignore_changes`) — real deploys update the
  running image via CI (`az containerapp update`), not via Terraform.
- SignalR runs self-hosted inside the API container, not via Azure SignalR
  Service — keep `container_max_replicas = 1` until a Redis/SignalR Service
  backplane is added, since a self-hosted hub can't broadcast across
  replicas on its own.
- The SQL database is enrolled in Azure's Always Free limit
  (`useFreeLimit = true`, `freeLimitExhaustionBehavior = "AutoPause"`) via
  an `azapi_update_resource` patch, since the azurerm provider (checked up
  to 4.81.0) doesn't expose those two properties itself. The behavior is
  set to `AutoPause`, not `BillForUsage` — if the monthly free vCore-second
  allowance is exhausted the database pauses instead of silently billing.
  Only one free database is allowed per subscription per region, so don't
  reuse `enable_sql = true` for a second environment in the same region.

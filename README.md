# infrastructure

Stack Duel Infrastructure

## Layout

```
terraform/
  modules/
    app-platform/   Shared module: resource group(s), Container App (Linux
                     container, websockets work natively), optional Postgres
                     flexible server, optional Key Vault, storage account and
                     container, static web app client, Log Analytics + App
                     Insights, Service Bus namespace with its queues and the
                     api-send-listen rule, subscription budget and alerts.
  environments/
    scrum/           Non-prod/QA environment. Container App scaled to zero by
                      default, Postgres provided by Aiven rather than Azure.
    prod/            Production environment. Azure Postgres flexible server
                      and Key Vault. Applied only from a cut release/vX.Y.Z
                      branch.
```

The module leans on Azure's consumption and free plans where they exist:
the Container Apps consumption grant, Static Web Apps Free, and Blob
Storage. The Service Bus namespace (Standard) and production's Postgres
flexible server (`B_Standard_B1ms`) are billed, which is what the
subscription budget and its alert thresholds watch.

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
Each apply runs in two jobs. An ungated `plan` job publishes a redacted
summary to the job summary, then a gated `apply` job waits for a reviewer.
The approval button therefore sits next to a plan you have already read,
rather than before terraform has run at all. HCP plans again during the
apply, so the two jobs cost two plans.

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

Plan and apply output is written to a file and never echoed: terraform prints
app settings and connection strings in clear text and this repository is
public.
Only an allowlisted summary of action counts and resource addresses reaches
the job summary, and a tripwire suppresses even that if anything secret
shaped survives the allowlist.

### Cost estimation

`infracost.yml` at the repository root declares both environments as projects.
Infracost parses the HCL directly, so it needs no Azure or HCP credentials,
and it comments the monthly delta on pull requests that touch `terraform/`.
The workflow skips itself when `INFRACOST_API_KEY` is absent.

The Infracost CI image is v2, which needs a **CLI v2 token** rather than a
v0.1 API key. Create one under Organization settings, CLI tokens in the
Infracost dashboard. A v0.1 key fails the run with an authentication error.

### Prerequisites

- `TF_PLAN_TOKEN` as a **repository** secret: an HCP team token with plan
  rights. The plan job and the pull request plans run outside any GitHub
  environment, so they cannot see environment scoped secrets.
- `TF_API_TOKEN` as a secret on the `Scrum` and `Production` **environments**:
  an HCP team token with apply rights. Keeping it environment scoped is what
  stops a pull request workflow from ever holding an apply token.
- Workspace variables in HCP, since nothing is passed from CI. Scrum needs
  `contact_emails`, `subscription_id`, `aiven_api_token`, `aiven_project_name`
  and `container_registry_password`; production needs `subscription_id`. Mark every variable that `variables.tf`
  declares sensitive as sensitive in the workspace too.
- Scrum's Aiven database is created in the Aiven console. Terraform only looks it
  up, by `aiven_project_name` and `aiven_service_name`, to build the connection
  string for the API and the jobs. The previous server's database is no longer
  tracked here and is not deleted.
- `container_registry_password` is a GitHub token with `read:packages`. The
  server and jobs images are private, so without it neither can start.
- The identity `server-minimal` deploys scrum with needs both `Container Apps
  Contributor` and `Container Apps Jobs Contributor` on
  `rg-sd-scrum-centralus-01`. The first does not cover jobs. Grant these by
  hand: CI is only a Contributor, so it cannot assign roles.
- `TF_PLAN_PROD` as a repository variable set to `true` to include production
  in pull request plans.
- `INFRACOST_API_KEY` as a repository secret, holding a CLI v2 token. Without
  it the cost workflow is skipped rather than failed.

## Notes

- `log_workspace_daily_quota_gb` caps everything written to the log workspace each
  day, container console logs included. Scrum's 0.15 GB stays inside the 5 GB a
  month Azure gives for free. Logging stops until the next day once it is reached.
- Scrum's API accepts browser requests only from `web_origins`, which defaults
  to the Vercel site, https://stack-duel-web-scrum.vercel.app. Add an origin
  there when the website gets another address.
- The container app's `image` is set to a placeholder quickstart image and
  then ignored (`lifecycle.ignore_changes`) — real deploys update the
  running image via CI (`az containerapp update`), not via Terraform.
- SignalR runs self-hosted inside the API container, not via Azure SignalR
  Service — keep `container_max_replicas = 1` until a Redis/SignalR Service
  backplane is added, since a self-hosted hub can't broadcast across
  replicas on its own.
- Every setting the module computes reaches the container app as an
  environment variable. Anything whose name looks like a credential becomes a
  container app secret and is referenced by `secret_name`, so it never appears
  as a plain value in the revision definition.
- Changing a secret's *value* under an unchanged name does not restart the
  running container. Azure surfaces a new secret value only to revisions
  started after the change, so rotate by letting the next `deploy-scrum` push
  a revision, or restart the active one with
  `az containerapp revision restart`. A changed secret *name* does create a
  revision, since the env reference changes with it.
- The API talks to Service Bus through the `api-send-listen` rule, which has
  send and listen but not manage. The namespace's own root key is never wired
  into the app.
- Production's Postgres database carries `prevent_destroy`, so removing
  `enable_postgres` will fail the plan rather than drop the database. The
  admin password is generated by `random_password` and, when the Key Vault is
  enabled, stored as `postgres-admin-password`.

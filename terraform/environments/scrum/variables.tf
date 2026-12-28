variable "contact_emails" {
  type      = list(string)
  sensitive = true
}

variable "region_configurations" {
  type = list(object({
    key            = string
    location       = string
    resource_group = string
  }))
  default = [
    {
      key            = "centralus"
      location       = "centralus"
      resource_group = "rg-sd-scrum-centralus-01"
    },
    {
      key            = "eastus2"
      location       = "eastus2"
      resource_group = "rg-sd-scrum-eastus2-01"
    }
  ]
}

variable "primary_region_key" {
  type    = string
  default = "centralus"
}

variable "client_region_key" {
  type    = string
  default = "eastus2"
}

variable "subscription_id" {
  type      = string
  sensitive = true
}


variable "aiven_api_token" {
  type      = string
  sensitive = true
}

variable "aiven_project_name" {
  type      = string
  sensitive = true
}

variable "aiven_cloud_name" {
  type = string
}

variable "aiven_pg_plan" {
  type = string
}

variable "container_registry_username" {
  type    = string
  default = "admclamb"
}

variable "container_registry_password" {
  description = "GitHub token with read:packages, used to pull the private server and jobs images."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.container_registry_password) > 0
    error_message = "Set container_registry_password in the Scrum workspace, or the containers cannot pull their images."
  }
}

variable "web_origins" {
  description = "Websites allowed to call the API from a browser."
  type        = list(string)
  default     = ["https://stack-duel-web-scrum.vercel.app"]

  validation {
    condition     = alltrue([for origin in var.web_origins : can(regex("^https://[^/]+$", origin))])
    error_message = "Each web origin must be an https address with no path or trailing slash."
  }
}

variable "auth0_domain" {
  type    = string
  default = "aw-dev01.us.auth0.com"
}

variable "auth0_audience" {
  type    = string
  default = "https://api.aw-dev-01.com"
}

variable "aiven_server_api_token" {
  description = "Aiven token for the project that holds the server-minimal database."
  type        = string
  sensitive   = true
}

variable "aiven_server_project_name" {
  description = "Aiven project that holds the server-minimal database."
  type        = string
  sensitive   = true
}

variable "aiven_server_service_name" {
  description = "Aiven service that server-minimal connects to and migrates."
  type        = string
  default     = "pg-11cbba7"
}

variable "contact_emails" {
  type    = list(string)
  default = []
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
      resource_group = "rg-sd-prod-centralus-01"
    }
  ]
}

variable "primary_region_key" {
  type    = string
  default = "centralus"
}

variable "client_region_key" {
  type    = string
  default = "centralus"
}

variable "subscription_id" {
  type      = string
  sensitive = true
}

variable "container_registry_server" {
  type    = string
  default = null
}

variable "container_registry_username" {
  type    = string
  default = null
}

variable "container_registry_password" {
  type      = string
  sensitive = true
  default   = null
}

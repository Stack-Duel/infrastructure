resource "aiven_pg" "sql" {
  project      = var.aiven_project_name
  cloud_name   = var.aiven_cloud_name
  plan         = var.aiven_pg_plan
  service_name = "pg-3c675c6d"

  lifecycle {
    prevent_destroy = true
  }
}

data "aiven_pg" "server" {
  provider = aiven.server

  project      = var.aiven_server_project_name
  service_name = var.aiven_server_service_name
}

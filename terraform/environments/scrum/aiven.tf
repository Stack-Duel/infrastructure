removed {
  from = aiven_pg.sql

  lifecycle {
    destroy = false
  }
}

data "aiven_pg" "server" {
  project      = var.aiven_project_name
  service_name = var.aiven_service_name
}

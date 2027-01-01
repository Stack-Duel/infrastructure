locals {
  service_bus_queues = [
    { name = "game-created" },
    { name = "game-time-expired" },
    { name = "problem-validation-job-continuation" },
    { name = "submission-created" },
    { name = "submission-job-continuation" },
    { name = "test-case-generation-job-completed" },
    { name = "test-case-generation-job-continuation" },
  ]

  database_connection_string = join(";", [
    "Host=${data.aiven_pg.server.service_host}",
    "Port=${data.aiven_pg.server.service_port}",
    "Database=defaultdb",
    "Username=${data.aiven_pg.server.service_username}",
    "Password=${data.aiven_pg.server.service_password}",
    "SslMode=Require",
  ])

  cors_app_settings = {
    for index, origin in var.web_origins : "Cors__AllowedOrigins__${index}" => origin
  }
}

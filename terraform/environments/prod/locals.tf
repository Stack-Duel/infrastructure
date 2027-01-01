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
}

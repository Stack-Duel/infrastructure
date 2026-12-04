locals {
  service_bus_namespace_id = join("", [
    "/subscriptions/", var.subscription_id,
    "/resourceGroups/rg-aw-scrum-centralus-01",
    "/providers/Microsoft.ServiceBus/namespaces/sbns-aw-scrum-centralus-01",
  ])

  imported_service_bus_queues = toset([
    "game-created",
    "game-time-expired",
    "problem-validation-job-continuation",
    "submission-created",
    "submission-job-continuation",
    "test-case-generation-job-completed",
    "test-case-generation-job-continuation",
  ])
}

import {
  to = module.scrum.azurerm_servicebus_namespace.this[0]
  id = local.service_bus_namespace_id
}

import {
  for_each = local.imported_service_bus_queues

  to = module.scrum.azurerm_servicebus_queue.this[each.value]
  id = "${local.service_bus_namespace_id}/queues/${each.value}"
}

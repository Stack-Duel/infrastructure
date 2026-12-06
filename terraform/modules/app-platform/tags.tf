locals {
  common_tags = merge(
    {
      managed_by  = "terraform"
      source      = "Stack-Duel/infrastructure"
      environment = var.environment_key
    },
    var.extra_tags
  )
}

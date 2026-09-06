resource "aws_dlm_lifecycle_policy" "this" {
  description        = var.name
  execution_role_arn = var.execution_role_arn
  state              = var.enable ? "ENABLED" : "DISABLED"

  policy_details {
    resource_types = [var.resource_type]

    target_tags = {
      backup_status = var.target_tag
    }

    schedule {
      name = var.name

      create_rule {
        cron_expression = lookup(var.createrule, "cron_expression", null)
        interval        = lookup(var.createrule, "interval", null)
        interval_unit   = lookup(var.createrule, "interval_unit", null)
      }

      retain_rule {
        count = var.retainrule
      }
    }
  }

  tags = merge(var.tags, {
    Name = var.name
  })
}

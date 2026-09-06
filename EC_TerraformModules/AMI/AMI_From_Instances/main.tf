# Compatibility alias for the original AMI_From_Instances path.
module "this" {
  source                  = "../AMI_From_Instance"
  name                    = var.name
  source_instance_id      = var.source_instance_id
  snapshot_without_reboot = var.snapshot_without_reboot
  tags                    = var.tags
}

output "id" {
  value = module.this.id
}

output "arn" {
  value = module.this.arn
}

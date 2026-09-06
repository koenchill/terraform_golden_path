# Compatibility alias for stacks that still use SecurityGroups (plural).
module "this" {
  source = "../SecurityGroup"

  name                = var.name
  description         = var.description
  vpc_id              = var.vpc_id
  team_name           = var.team_name
  ingress_rules       = var.ingress_rules
  egress_rules        = var.egress_rules
  ingress             = var.ingress
  egress              = var.egress
  tags                = var.tags
  allowed_cidr_blocks = var.allowed_cidr_blocks
  public_web_ports    = var.public_web_ports
}

output "id" {
  value = module.this.id
}

output "arn" {
  value = module.this.arn
}

output "name" {
  value = module.this.name
}

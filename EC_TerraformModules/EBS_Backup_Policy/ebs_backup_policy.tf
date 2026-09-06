module "dlm" {
  source             = "../DLMPolicy"
  name               = var.name
  execution_role_arn = var.execution_role_arn
  target_tag         = var.target_tag
  enable             = var.enable
  retainrule         = var.retainrule
  createrule         = var.createrule
  resource_type      = "VOLUME"
  tags               = var.tags
}

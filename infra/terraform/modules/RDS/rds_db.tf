resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnets"
  subnet_ids = var.subnets
  tags       = var.tags
}

resource "aws_db_instance" "this" {
  identifier                      = var.identifier
  db_name                         = var.name
  username                        = var.username
  password                        = var.password
  instance_class                  = var.instance_class
  engine                          = var.engine
  engine_version                  = var.engine_version
  license_model                   = var.license_model
  allocated_storage               = var.allocated_storage
  max_allocated_storage           = var.max_allocated_storage
  backup_retention_period         = var.backup_retention_period
  multi_az                        = var.multi_az
  vpc_security_group_ids          = var.security_group_ids
  db_subnet_group_name            = aws_db_subnet_group.this.name
  monitoring_interval             = var.monitoring_interval
  enabled_cloudwatch_logs_exports = var.enabled_cloudwatch_logs_exports
  skip_final_snapshot             = var.skip_final_snapshot
  auto_minor_version_upgrade      = true
  copy_tags_to_snapshot           = true
  storage_encrypted               = true
  tags                            = var.tags
}

locals {
  root_options   = var.root_options == null ? {} : var.root_options
  volume_options = var.volume_options == null ? [] : var.volume_options
}

resource "aws_instance" "this" {
  ami                    = var.ami_image
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  private_ip             = var.private_ip
  key_name               = var.key_pair
  vpc_security_group_ids = var.security_group_ids
  iam_instance_profile   = var.instance_profile
  monitoring             = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "optional"
    http_put_response_hop_limit = 2
  }

  dynamic "root_block_device" {
    for_each = length(local.root_options) > 0 ? [local.root_options] : []
    content {
      volume_size           = lookup(root_block_device.value, "size", null)
      volume_type           = lookup(root_block_device.value, "type", null)
      encrypted             = lookup(root_block_device.value, "encrypted", true)
      delete_on_termination = lookup(root_block_device.value, "delete_on_termination", true)
    }
  }

  dynamic "ebs_block_device" {
    for_each = local.volume_options
    content {
      device_name           = ebs_block_device.value.device_name
      volume_size           = lookup(ebs_block_device.value, "size", null)
      volume_type           = lookup(ebs_block_device.value, "type", null)
      encrypted             = lookup(ebs_block_device.value, "encrypted", true)
      delete_on_termination = lookup(ebs_block_device.value, "delete_on_termination", true)
    }
  }

  tags = merge(var.tags, {
    Name = var.resource_name
    Team = var.team_name
  })
}

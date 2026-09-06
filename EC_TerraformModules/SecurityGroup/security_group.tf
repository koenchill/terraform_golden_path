locals {
  raw_ingress = length(var.ingress_rules) > 0 ? var.ingress_rules : var.ingress
  raw_egress  = length(var.egress_rules) > 0 ? var.egress_rules : var.egress

  # OWASP A01/A05: do not expose admin or data ports to the internet.
  ingress_rules = [
    for r in local.raw_ingress : merge(r, {
      cidr_blocks = contains(var.public_web_ports, r.from_port) ? lookup(r, "cidr_blocks", null) : (
        contains(coalesce(lookup(r, "cidr_blocks", null), []), "0.0.0.0/0") && length(var.allowed_cidr_blocks) > 0
        ? var.allowed_cidr_blocks
        : [for c in coalesce(lookup(r, "cidr_blocks", null), []) : c if c != "0.0.0.0/0"]
      )
      ipv6_cidr_blocks = contains(var.public_web_ports, r.from_port) ? lookup(r, "ipv6_cidr_blocks", null) : [
        for c in coalesce(lookup(r, "ipv6_cidr_blocks", null), []) : c if c != "::/0"
      ]
    })
    if(
      contains(var.public_web_ports, r.from_port)
      || length(var.allowed_cidr_blocks) > 0
      || length([for c in coalesce(lookup(r, "cidr_blocks", null), []) : c if c != "0.0.0.0/0"]) > 0
    )
  ]
}

resource "aws_security_group" "this" {
  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = [
      for r in local.ingress_rules : r
      if length(lookup(r, "cidr_blocks", [])) > 0 || length(lookup(r, "ipv6_cidr_blocks", [])) > 0
    ]
    content {
      description      = lookup(ingress.value, "description", null)
      from_port        = ingress.value.from_port
      to_port          = ingress.value.to_port
      protocol         = ingress.value.protocol
      cidr_blocks      = length(lookup(ingress.value, "cidr_blocks", [])) > 0 ? ingress.value.cidr_blocks : null
      ipv6_cidr_blocks = length(lookup(ingress.value, "ipv6_cidr_blocks", [])) > 0 ? ingress.value.ipv6_cidr_blocks : null
    }
  }

  dynamic "egress" {
    for_each = local.raw_egress
    content {
      description      = lookup(egress.value, "description", null)
      from_port        = egress.value.from_port
      to_port          = egress.value.to_port
      protocol         = egress.value.protocol
      cidr_blocks      = lookup(egress.value, "cidr_blocks", null)
      ipv6_cidr_blocks = lookup(egress.value, "ipv6_cidr_blocks", null)
    }
  }

  tags = merge(var.tags, {
    Name = var.name
    Team = var.team_name
  })
}

resource "aws_security_group" "this" {
  name        = var.name
  description = "Managed database access for ${var.name}"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = var.name })
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = var.ingress_rules

  security_group_id            = aws_security_group.this.id
  description                  = each.value.description
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.protocol
  referenced_security_group_id = each.value.source_security_group_id
  cidr_ipv4                    = length(each.value.cidr_blocks) == 1 ? each.value.cidr_blocks[0] : null

  lifecycle {
    precondition {
      condition = (each.value.source_security_group_id != null) != (length(each.value.cidr_blocks) > 0)
      error_message = "Specify exactly one source security group or one IPv4 CIDR per ingress rule."
    }
    precondition {
      condition     = length(each.value.cidr_blocks) <= 1
      error_message = "Use one CIDR per rule to keep rule identity explicit."
    }
  }
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.this.id
  description       = "HTTPS egress for AWS service endpoints where required"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}
output "security_group_id" {
  value = aws_security_group.this.id
}

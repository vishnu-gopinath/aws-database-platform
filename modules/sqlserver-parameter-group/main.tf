variable "name" { type = string }
variable "family" { type = string }
variable "parameters" {
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
resource "aws_db_parameter_group" "this" {
  name   = var.name
  family = var.family
  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }
  tags = var.tags
}
output "name" {
  value = aws_db_parameter_group.this.name
}

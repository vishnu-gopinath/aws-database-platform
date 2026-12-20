variable "name" { type = string }
variable "engine_name" {
  type    = string
  default = "sqlserver-se"
}
variable "major_engine_version" { type = string }
variable "options" {
  type = list(object({
    option_name = string
    port        = optional(number)
    version     = optional(string)
    settings    = optional(map(string), {})
  }))
  default = []
}
variable "tags" {
  type    = map(string)
  default = {}
}
resource "aws_db_option_group" "this" {
  name                     = var.name
  engine_name              = var.engine_name
  major_engine_version     = var.major_engine_version
  option_group_description = "Managed SQL Server option group ${var.name}"
  dynamic "option" {
    for_each = var.options
    content {
      option_name = option.value.option_name
      port        = option.value.port
      version     = option.value.version
      dynamic "option_settings" {
        for_each = option.value.settings
        content {
          name  = option_settings.key
          value = option_settings.value
        }
      }
    }
  }
  tags = var.tags
}
output "name" {
  value = aws_db_option_group.this.name
}

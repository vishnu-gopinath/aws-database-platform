variable "name" { type = string }
variable "kms_key_arn" { type = string }
variable "description" {
  type    = string
  default = "Application-managed secret metadata; value is populated outside Terraform."
}
variable "recovery_window_in_days" {
  type    = number
  default = 30
}
variable "tags" {
  type    = map(string)
  default = {}
}
resource "aws_secretsmanager_secret" "this" {
  name                    = var.name
  description             = var.description
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = var.recovery_window_in_days
  tags                    = var.tags
}
output "secret_arn" {
  value = aws_secretsmanager_secret.this.arn
}

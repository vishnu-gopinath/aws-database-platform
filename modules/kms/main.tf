variable "name" {
  type = string
}
variable "description" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}
resource "aws_kms_key" "this" {
  description             = var.description
  enable_key_rotation     = true
  deletion_window_in_days = 30
  tags                    = merge(var.tags, { Name = var.name })
}
resource "aws_kms_alias" "this" {
  name          = "alias/${var.name}"
  target_key_id = aws_kms_key.this.key_id
}
output "key_arn" {
  value = aws_kms_key.this.arn
}
output "key_id" {
  value = aws_kms_key.this.key_id
}

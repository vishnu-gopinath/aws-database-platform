variable "name" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
resource "aws_sns_topic" "this" {
  name = var.name
  tags = var.tags
}
output "topic_arn" {
  value = aws_sns_topic.this.arn
}

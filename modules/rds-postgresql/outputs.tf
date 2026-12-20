output "db_instance_arn" {
  value       = aws_db_instance.this.arn
  description = "RDS instance ARN."
}
output "identifier" {
  value = aws_db_instance.this.identifier
}
output "endpoint" {
  value = aws_db_instance.this.address
}
output "master_secret_arn" {
  value = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}

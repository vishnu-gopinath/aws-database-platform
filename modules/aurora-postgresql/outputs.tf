output "cluster_arn" {
  value = aws_rds_cluster.this.arn
}
output "writer_endpoint" {
  value = aws_rds_cluster.this.endpoint
}
output "reader_endpoint" {
  value = aws_rds_cluster.this.reader_endpoint
}
output "master_secret_arn" {
  value = try(aws_rds_cluster.this.master_user_secret[0].secret_arn, null)
}
output "instance_identifiers" {
  value = [for instance in aws_rds_cluster_instance.this : instance.identifier]
}

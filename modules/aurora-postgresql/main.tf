resource "random_id" "final_snapshot" {
  byte_length = 4
}
variable "cluster_parameter_group_family" {
  type    = string
  default = "aurora-postgresql16"
}
variable "instance_parameter_group_family" {
  type    = string
  default = "aurora-postgresql16"
}
variable "instance_parameters" {
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}
variable "cluster_parameters" {
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}
resource "aws_rds_cluster_parameter_group" "this" {
  name   = "${var.cluster_identifier}-cluster"
  family = var.cluster_parameter_group_family
  dynamic "parameter" {
    for_each = var.cluster_parameters
    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }
  tags = var.tags
}
resource "aws_db_parameter_group" "instance" {
  name   = "${var.cluster_identifier}-instance"
  family = var.instance_parameter_group_family
  dynamic "parameter" {
    for_each = var.instance_parameters
    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }
  tags = var.tags
}
resource "aws_rds_cluster" "this" {
  cluster_identifier              = var.cluster_identifier
  engine                          = "aurora-postgresql"
  engine_version                  = var.engine_version
  database_name                   = var.database_name
  master_username                 = var.master_username
  manage_master_user_password     = true
  master_user_secret_kms_key_id   = var.kms_key_arn
  storage_encrypted               = true
  kms_key_id                      = var.kms_key_arn
  db_subnet_group_name            = var.subnet_group_name
  vpc_security_group_ids          = var.security_group_ids
  backup_retention_period         = var.backup_retention_period
  preferred_backup_window         = "02:00-03:00"
  preferred_maintenance_window    = "sun:03:30-sun:04:30"
  deletion_protection             = var.deletion_protection
  copy_tags_to_snapshot           = true
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name
  enabled_cloudwatch_logs_exports = ["postgresql"]
  apply_immediately               = false
  skip_final_snapshot             = false
  final_snapshot_identifier       = "${var.cluster_identifier}-final-${random_id.final_snapshot.hex}"
  tags                            = var.tags
}
resource "aws_rds_cluster_instance" "this" {
  count                        = var.instance_count
  identifier                   = "${var.cluster_identifier}-${count.index + 1}"
  cluster_identifier           = aws_rds_cluster.this.id
  engine                       = aws_rds_cluster.this.engine
  engine_version               = aws_rds_cluster.this.engine_version
  instance_class               = var.instance_class
  publicly_accessible          = false
  auto_minor_version_upgrade   = false
  apply_immediately            = false
  performance_insights_enabled = true
  tags                         = var.tags
}
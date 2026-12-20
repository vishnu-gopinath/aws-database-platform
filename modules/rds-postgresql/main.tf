resource "random_id" "final_snapshot" {
  byte_length = 4
}
resource "aws_db_instance" "this" {
  identifier                   = var.identifier
  engine                       = "postgres"
  engine_version               = var.engine_version
  instance_class               = var.instance_class
  allocated_storage            = var.allocated_storage
  max_allocated_storage        = var.max_allocated_storage
  storage_type                 = "gp3"
  storage_encrypted            = true
  kms_key_id                   = var.kms_key_arn
  db_name                      = var.db_name
  username                     = var.username
  manage_master_user_password  = true
  master_user_secret_kms_key_id = var.kms_key_arn
  db_subnet_group_name         = var.subnet_group_name
  vpc_security_group_ids       = var.security_group_ids
  parameter_group_name         = var.parameter_group_name
  backup_retention_period      = var.backup_retention_period
  backup_window                = "02:00-03:00"
  maintenance_window           = "sun:03:30-sun:04:30"
  multi_az                     = var.multi_az
  publicly_accessible          = false
  deletion_protection          = var.deletion_protection
  skip_final_snapshot          = false
  final_snapshot_identifier    = "${var.identifier}-final-${random_id.final_snapshot.hex}"
  copy_tags_to_snapshot        = true
  auto_minor_version_upgrade   = false
  monitoring_interval          = var.monitoring_interval
  monitoring_role_arn          = aws_iam_role.enhanced_monitoring.arn
  performance_insights_enabled = true
  apply_immediately            = false
  tags                         = var.tags
}

data "aws_iam_policy_document" "monitoring_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}
resource "aws_iam_role" "enhanced_monitoring" {
  name               = "${var.identifier}-rds-monitoring"
  assume_role_policy = data.aws_iam_policy_document.monitoring_assume.json
  tags               = var.tags
}
resource "aws_iam_role_policy_attachment" "monitoring" {
  role       = aws_iam_role.enhanced_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}
output "db_instance_arn" { value = aws_db_instance.this.arn }
output "endpoint" { value = aws_db_instance.this.address }
output "master_secret_arn" { value = try(aws_db_instance.this.master_user_secret[0].secret_arn, null) }

resource "aws_cloudwatch_metric_alarm" "instance_cpu" {
  for_each            = var.db_instance_identifiers
  alarm_name          = "${var.name}-${each.value}-cpu"
  alarm_description   = "RDS CPU sustained above threshold."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  dimensions          = { DBInstanceIdentifier = each.value }
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]
  tags                = var.tags
}
resource "aws_cloudwatch_metric_alarm" "instance_free_storage" {
  for_each            = var.db_instance_identifiers
  alarm_name          = "${var.name}-${each.value}-free-storage"
  alarm_description   = "RDS free storage below threshold."
  namespace           = "AWS/RDS"
  metric_name         = "FreeStorageSpace"
  statistic           = "Minimum"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.free_storage_threshold_bytes
  comparison_operator = "LessThanThreshold"
  dimensions          = { DBInstanceIdentifier = each.value }
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]
  tags                = var.tags
}
resource "aws_cloudwatch_metric_alarm" "instance_connections" {
  for_each            = var.db_instance_identifiers
  alarm_name          = "${var.name}-${each.value}-connections"
  alarm_description   = "RDS connections above threshold."
  namespace           = "AWS/RDS"
  metric_name         = "DatabaseConnections"
  statistic           = "Maximum"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.connection_threshold
  comparison_operator = "GreaterThanThreshold"
  dimensions          = { DBInstanceIdentifier = each.value }
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]
  tags                = var.tags
}
resource "aws_cloudwatch_metric_alarm" "aurora_cpu" {
  for_each            = var.aurora_cluster_identifiers
  alarm_name          = "${var.name}-${each.value}-cpu"
  alarm_description   = "Aurora CPU sustained above threshold."
  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.cpu_threshold
  comparison_operator = "GreaterThanThreshold"
  dimensions          = { DBClusterIdentifier = each.value }
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]
  tags                = var.tags
}

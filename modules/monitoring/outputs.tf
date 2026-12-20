output "alarm_names" {
  value = concat(
    [for a in aws_cloudwatch_metric_alarm.instance_cpu : a.alarm_name],
    [for a in aws_cloudwatch_metric_alarm.instance_free_storage : a.alarm_name],
    [for a in aws_cloudwatch_metric_alarm.instance_connections : a.alarm_name],
    [for a in aws_cloudwatch_metric_alarm.aurora_cpu : a.alarm_name]
  )
}

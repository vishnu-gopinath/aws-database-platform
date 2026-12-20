output "vpc_id" { value = module.networking.vpc_id }
output "private_subnet_ids" { value = module.networking.private_subnet_ids }
output "database_kms_key_arn" { value = module.database_kms.key_arn }

output "application_sqlserver_security_group_ids" {
  value = { for app, sg in module.database_security_group : app => sg.security_group_id if contains(keys(var.database_catalog), app) && var.database_catalog[app].engine == "sqlserver" }
}

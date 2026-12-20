output "vpc_id" { value = module.networking.vpc_id }
output "private_subnet_ids" { value = module.networking.private_subnet_ids }
output "database_kms_key_arn" { value = module.database_kms.key_arn }

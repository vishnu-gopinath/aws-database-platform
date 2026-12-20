locals {
  catalog_security_groups = {
    for app, cfg in var.database_catalog : app => {
      ingress = merge(
        {
          for idx, source_sg in cfg.application_security_group_ids : "application-sg-${idx}" => {
            description              = "Application ${app} security group access"
            from_port                = cfg.engine == "sqlserver" ? 1433 : 5432
            to_port                  = cfg.engine == "sqlserver" ? 1433 : 5432
            protocol                 = "tcp"
            source_security_group_id = source_sg
            cidr_blocks              = []
          }
        },
        {
          for idx, cidr in cfg.application_ingress_cidrs : "application-cidr-${idx}" => {
            description              = "Approved application CIDR access for ${app}"
            from_port                = cfg.engine == "sqlserver" ? 1433 : 5432
            to_port                  = cfg.engine == "sqlserver" ? 1433 : 5432
            protocol                 = "tcp"
            source_security_group_id = null
            cidr_blocks              = [cidr]
          }
        }
      )
    }
  }
}

module "database_security_group" {
  for_each      = var.database_catalog
  source        = "../../modules/security-groups"
  name          = "${each.key}-${var.aws_region}-db"
  vpc_id        = module.networking.vpc_id
  ingress_rules = local.catalog_security_groups[each.key].ingress
  tags          = merge(local.tags, { Application = each.key })
}


module "postgres_parameter_group" {
  for_each   = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "postgresql" }
  source     = "../../modules/postgres-parameter-group"
  name       = "${each.key}-${var.aws_region}-postgres"
  family     = each.value.postgres_parameter_group_family
  parameters = each.value.postgres_parameters
  tags       = merge(local.tags, { Application = each.key })
}


module "sqlserver_parameter_group" {
  for_each   = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "sqlserver" }
  source     = "../../modules/sqlserver-parameter-group"
  name       = "${each.key}-${var.aws_region}-sqlserver"
  family     = each.value.sqlserver_parameter_group_family
  parameters = each.value.sqlserver_parameters
  tags       = merge(local.tags, { Application = each.key })
}

module "sqlserver_option_group" {
  for_each             = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "sqlserver" }
  source               = "../../modules/sqlserver-option-group"
  name                 = "${each.key}-${var.aws_region}-sqlserver"
  engine_name          = each.value.sqlserver_engine
  major_engine_version = each.value.sqlserver_option_group_major_version
  options              = each.value.sqlserver_options
  tags                 = merge(local.tags, { Application = each.key })
}

module "application_postgresql" {
  for_each                = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "postgresql" }
  source                  = "../../modules/rds-postgresql"
  identifier              = "${each.key}-${var.aws_region}"
  engine_version          = each.value.engine_version
  instance_class          = each.value.instance_class
  allocated_storage       = each.value.allocated_storage
  max_allocated_storage   = each.value.max_allocated_storage
  db_name                 = each.value.db_name
  username                = each.value.username
  subnet_group_name       = module.networking.db_subnet_group_name
  security_group_ids      = [module.database_security_group[each.key].security_group_id]
  kms_key_arn             = module.database_kms.key_arn
  backup_retention_period = each.value.backup_retention_period
  multi_az                = each.value.multi_az
  deletion_protection     = each.value.deletion_protection
  parameter_group_name    = module.postgres_parameter_group[each.key].name
  tags                    = merge(local.tags, { Application = each.key })
}

module "application_sqlserver" {
  for_each                = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "sqlserver" }
  source                  = "../../modules/rds-sqlserver"
  identifier              = "${each.key}-${var.aws_region}"
  engine                  = each.value.sqlserver_engine
  engine_version          = each.value.engine_version
  instance_class          = each.value.instance_class
  license_model           = each.value.license_model
  allocated_storage       = each.value.allocated_storage
  max_allocated_storage   = each.value.max_allocated_storage
  username                = each.value.username
  subnet_group_name       = module.networking.db_subnet_group_name
  security_group_ids      = [module.database_security_group[each.key].security_group_id]
  kms_key_arn             = module.database_kms.key_arn
  backup_retention_period = each.value.backup_retention_period
  multi_az                = each.value.multi_az
  deletion_protection     = each.value.deletion_protection
  parameter_group_name    = module.sqlserver_parameter_group[each.key].name
  option_group_name       = module.sqlserver_option_group[each.key].name
  tags                    = merge(local.tags, { Application = each.key })
}

module "application_aurora_postgresql" {
  for_each                       = { for app, cfg in var.database_catalog : app => cfg if cfg.engine == "aurora-postgresql" }
  source                         = "../../modules/aurora-postgresql"
  cluster_identifier             = "${each.key}-${var.aws_region}"
  engine_version                 = each.value.engine_version
  database_name                  = each.value.db_name
  master_username                = each.value.username
  instance_class                 = each.value.instance_class
  instance_count                 = each.value.instance_count
  subnet_group_name              = module.networking.db_subnet_group_name
  security_group_ids             = [module.database_security_group[each.key].security_group_id]
  kms_key_arn                    = module.database_kms.key_arn
  backup_retention_period        = each.value.backup_retention_period
  deletion_protection            = each.value.deletion_protection
  cluster_parameter_group_family = each.value.aurora_cluster_parameter_group_family
  cluster_parameters             = each.value.aurora_cluster_parameters
  tags                           = merge(local.tags, { Application = each.key })
}

output "application_postgresql_endpoints" {
  value = { for app, db in module.application_postgresql : app => db.endpoint }
}
output "application_sqlserver_endpoints" {
  value = { for app, db in module.application_sqlserver : app => db.endpoint }
}
output "application_aurora_endpoints" {
  value = { for app, db in module.application_aurora_postgresql : app => db.writer_endpoint }
}


module "notifications" {
  source = "../../modules/notifications"
  name   = "smp-test-db-alerts"
  tags   = local.tags
}

module "backup" {
  source      = "../../modules/backup"
  name        = "smp-test-backup"
  kms_key_arn = module.database_kms.key_arn
  selection_tags = {
    Project     = "aws-database-platform"
    Environment = "test"
  }
  delete_after_days = 120
  enable_vault_lock = false
  tags              = local.tags
}

module "monitoring" {
  source = "../../modules/monitoring"
  name   = "smp-test-database"
  db_instance_identifiers = toset(concat(
    [for app, db in module.application_postgresql : db.identifier],
    [for app, db in module.application_sqlserver : db.identifier],
    flatten([for app, db in module.application_aurora_postgresql : db.instance_identifiers])
  ))
  aurora_cluster_identifiers = toset([])
  sns_topic_arn              = module.notifications.topic_arn
  tags                       = local.tags
}

output "application_master_secret_arns" {
  value = merge(
    { for app, db in module.application_postgresql : app => db.master_secret_arn },
    { for app, db in module.application_sqlserver : app => db.master_secret_arn },
    { for app, db in module.application_aurora_postgresql : app => db.master_secret_arn }
  )
  description = "RDS-managed master secret ARNs; no secret values are exposed."
}

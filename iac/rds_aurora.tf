resource "aws_rds_cluster" "main" {
  cluster_identifier        = replace(local.environment_name, "_", "-")
  db_subnet_group_name      = aws_db_subnet_group.intra.name
  vpc_security_group_ids    = [aws_security_group.rds.id]
  engine_mode               = "provisioned"
  enable_http_endpoint      = true
  database_name             = local.domain_name
  master_username           = "root"
  master_password           = random_password.database_root_password.result
  skip_final_snapshot       = false
  final_snapshot_identifier = "${replace(local.environment_name, "_", "-")}-${formatdate("YYYYMMDDhhmmss", timestamp())}"
  deletion_protection       = false
  engine                    = "aurora-postgresql"
  engine_version            = "14.12"
  snapshot_identifier       = data.aws_db_cluster_snapshot.latest.id

  serverlessv2_scaling_configuration {
    max_capacity = 1
    min_capacity = 0.0
  }

  lifecycle {
    ignore_changes = [
      master_password,
      snapshot_identifier,
      final_snapshot_identifier,
      enable_http_endpoint
    ]
  }

  tags = {
    Name = local.environment_name
  }
}

resource "aws_rds_cluster_instance" "main" {
  identifier         = replace(local.environment_name, "_", "-")
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version
}

resource "aws_db_subnet_group" "intra" {
  name       = local.environment_name
  subnet_ids = data.aws_subnets.intra.ids
}

resource "random_password" "database_root_password" {
  length  = 16
  special = false

  keepers = {
    cluster_identifier = replace(local.environment_name, "_", "-")
  }
}

resource "aws_ssm_parameter" "database_root_password" {
  name        = "${local.environment_name}_database_root_password"
  description = "Password of the aurora root database"
  type        = "SecureString"
  value       = random_password.database_root_password.result
}

resource "time_sleep" "wait_for_rds_init" {
  create_duration = "120s"

  depends_on = [aws_rds_cluster_instance.main]
}

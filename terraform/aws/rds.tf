resource "aws_db_instance" "public_postgres" {
  identifier                          = "public-postgres"
  engine                              = "postgres"
  engine_version                      = "13.4"
  instance_class                      = "db.t3.micro"
  allocated_storage                   = 20
  username                            = "admin"
  password                            = "hunter2hunter2"
  publicly_accessible                 = true
  skip_final_snapshot                 = true
  storage_encrypted                   = false
  backup_retention_period             = 0
  iam_database_authentication_enabled = false
  deletion_protection                 = false
  enabled_cloudwatch_logs_exports     = []
  performance_insights_enabled        = false
  multi_az                            = false
  copy_tags_to_snapshot               = false
  monitoring_interval                 = 0
}

resource "aws_db_instance" "no_encryption_mysql" {
  identifier          = "no-enc-mysql"
  engine              = "mysql"
  instance_class      = "db.t3.small"
  allocated_storage   = 10
  username            = "root"
  password            = "root"
  storage_encrypted   = false
  skip_final_snapshot = true
}

resource "random_password" "db_cred" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?" #Avoids unsupported AWS chars
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_secretsmanager_secret" "db_credentials" {
  name                    = "${local.commom_tags.Project}-db-password-${random_id.suffix.hex}"
  description             = "Database password for ${local.commom_tags.Project}"
  recovery_window_in_days = var.recovery_window_in_days

  lifecycle {
    prevent_destroy = false
  }

  tags = {
    Name        = "${local.commom_tags.Project}-db-password"
    Environment = "${local.commom_tags.Environment}"
  }
}



resource "aws_secretsmanager_secret_version" "db_credentials" {
  secret_id = aws_secretsmanager_secret.db_credentials.id

  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_cred.result
    engine   = "postgres"
    host     = var.db_host
    port     = var.db_port
    dbname   = var.db_name
  })
}

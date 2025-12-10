resource "aws_secretsmanager_secret" "k3s_token" {
  name        = format("k3s-token-%s-%s-001", var.app, var.environment)
  description = "Segredo de exemplo gerenciado pelo Terraform"
}

resource "aws_secretsmanager_secret_version" "k3s_token" {
  secret_id = aws_secretsmanager_secret.k3s_token.id
  secret_string = jsonencode({
    token = var.k3s_token
  })
}

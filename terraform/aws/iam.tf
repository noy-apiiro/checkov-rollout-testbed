resource "aws_iam_policy" "admin_star" {
  name = "admin-star-policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_user" "no_mfa" {
  name = "no-mfa-user"
}

resource "aws_iam_access_key" "static_key" {
  user = aws_iam_user.no_mfa.name
}

resource "aws_iam_user_policy_attachment" "wide" {
  user       = aws_iam_user.no_mfa.name
  policy_arn = aws_iam_policy.admin_star.arn
}

resource "aws_iam_account_password_policy" "weak" {
  minimum_password_length        = 6
  require_uppercase_characters   = false
  require_lowercase_characters   = false
  require_numbers                = false
  require_symbols                = false
  allow_users_to_change_password = false
  max_password_age               = 0
  password_reuse_prevention      = 0
}

resource "aws_iam_role" "assume_anything" {
  name = "trust-everyone"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "*"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

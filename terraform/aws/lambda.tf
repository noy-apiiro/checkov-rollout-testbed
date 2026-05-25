resource "aws_lambda_function" "leaky" {
  function_name = "leaky-lambda"
  role          = aws_iam_role.assume_anything.arn
  handler       = "index.handler"
  runtime       = "nodejs12.x"
  filename      = "lambda.zip"

  environment {
    variables = {
      DB_PASSWORD = "supersecret"
      API_KEY     = "sk_live_abcd1234"
    }
  }

  tracing_config {
    mode = "PassThrough"
  }

  reserved_concurrent_executions = -1
}

resource "aws_lambda_permission" "public_invoke" {
  statement_id  = "AllowPublic"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.leaky.function_name
  principal     = "*"
}

resource "aws_sns_topic" "unencrypted_topic" {
  name = "unencrypted-topic"
}

resource "aws_sqs_queue" "unencrypted_queue" {
  name                      = "unencrypted-queue"
  kms_master_key_id         = null
  message_retention_seconds = 60
}

resource "aws_cloudtrail" "single_region_no_logfile_validation" {
  name                          = "single-region"
  s3_bucket_name                = "cloudtrail-bucket"
  is_multi_region_trail         = false
  enable_log_file_validation    = false
  include_global_service_events = false
  kms_key_id                    = ""
}

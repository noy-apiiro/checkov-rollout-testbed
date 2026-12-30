resource "aws_s3_bucket" "alpha" {
  bucket = "qa-sample-alpha"
  logging {
    target_bucket = "qa-sample-audit"
    target_prefix = "alpha/"
  }
}

resource "aws_s3_bucket" "beta" {
  bucket = "qa-sample-beta"
  logging {
    target_bucket = "qa-sample-audit"
    target_prefix = "beta/"
  }
}

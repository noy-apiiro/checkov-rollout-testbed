resource "aws_s3_bucket" "public_data" {
  bucket = "public-data-bucket-misconfigured"
  acl    = "public-read"

  tags = {
    Name = "Misconfigured public bucket"
  }
}

resource "aws_s3_bucket" "no_encryption" {
  bucket = "no-encryption-bucket"
}

resource "aws_s3_bucket" "no_versioning" {
  bucket = "no-versioning-bucket"
}

resource "aws_s3_bucket_public_access_block" "permissive" {
  bucket                  = aws_s3_bucket.public_data.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_logging" "none" {
  bucket        = aws_s3_bucket.no_encryption.id
  target_bucket = ""
  target_prefix = ""
}

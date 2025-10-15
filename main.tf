provider "aws" {
  region = "us-east-1"  # Adjust to your preferred region
}

# S3 Bucket for translation requests
resource "aws_s3_bucket" "request_bucket" {
  bucket = "request-bucket-iac-15102025"  # Unique name
}

resource "aws_s3_bucket_policy" "request_bucket_policy" {
  bucket = aws_s3_bucket.request_bucket.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [
          aws_s3_bucket.request_bucket.arn,
          "${aws_s3_bucket.request_bucket.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
      {
        Effect    = "Allow"
        Principal = { AWS = aws_iam_role.lambda_exec_role.arn }
        Action    = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"]
        Resource  = [
          aws_s3_bucket.request_bucket.arn,
          "${aws_s3_bucket.request_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_s3_bucket_lifecycle_configuration" "request_bucket_lifecycle" {
  bucket = aws_s3_bucket.request_bucket.id

  rule {
    id     = "expire_old_files"
    status = "Enabled"

    expiration {
      days = 90
    }
  }
}

# S3 Bucket for translated responses
resource "aws_s3_bucket" "response_bucket" {
  bucket = "response-bucket-iac-15102025"  # Unique name
}

resource "aws_s3_bucket_policy" "response_bucket_policy" {
  bucket = aws_s3_bucket.response_bucket.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [
          aws_s3_bucket.response_bucket.arn,
          "${aws_s3_bucket.response_bucket.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
      {
        Effect    = "Allow"
        Principal = { AWS = aws_iam_role.lambda_exec_role.arn }
        Action    = ["s3:PutObject", "s3:GetObject", "s3:ListBucket"]
        Resource  = [
          aws_s3_bucket.response_bucket.arn,
          "${aws_s3_bucket.response_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_s3_bucket_lifecycle_configuration" "response_bucket_lifecycle" {
  bucket = aws_s3_bucket.response_bucket.id

  rule {
    id     = "expire_old_files"
    status = "Enabled"

    expiration {
      days = 90
    }
  }
}

# IAM Policy for Translate and S3 access
resource "aws_iam_policy" "translate_s3_policy" {
  name   = "TranslateS3AccessPolicy-IAC"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.request_bucket.arn,
          "${aws_s3_bucket.request_bucket.arn}/*",
          aws_s3_bucket.response_bucket.arn,
          "${aws_s3_bucket.response_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = "translate:TranslateText"
        Resource = "*"
      }
    ]
  })
}

# IAM Role for the policy
resource "aws_iam_role" "lambda_exec_role" {
  name = "LambdaTranslateRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.translate_s3_policy.arn
}
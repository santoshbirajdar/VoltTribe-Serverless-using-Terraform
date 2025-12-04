provider "aws" {
  region = "us-east-1"
}

# 1. Create the Bucket

resource "aws_s3_bucket" "volttribe_bucket" {
  bucket = "santosh-volttribe-project-2025"  # This must be unique globally
}

# 2. Unblock Public Access (Unlock the doors)

resource "aws_s3_bucket_public_access_block" "volttribe_public" {
  bucket = aws_s3_bucket.volttribe_bucket.id
  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# 3. Enable Website Hosting (Turn it into a server)
resource "aws_s3_bucket_website_configuration" "volttribe_website" {
  bucket = aws_s3_bucket.volttribe_bucket.id
  index_document {
    suffix = "index.html"
  }
}

# 4. Add the Bucket Policy (The JSON Permission)

resource "aws_s3_bucket_policy" "volttribe_policy" {
  bucket = aws_s3_bucket.volttribe_bucket.id

  # This waits for the doors to unlock before adding the policy

  depends_on = [aws_s3_bucket_public_access_block.volttribe_public]
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.volttribe_bucket.arn}/*"
      },
    ]
  })
}

# 5. Output the Website Link (So we don't have to search for it)

output "website_url" {
  value = aws_s3_bucket_website_configuration.volttribe_website.website_endpoint
}

# 6. CloudFront Distribution (The CDN / HTTPS Layer)

resource "aws_cloudfront_distribution" "volttribe_cdn" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"

  # Origin: Pointing to the S3 Website Endpoint

  origin {
    domain_name = aws_s3_bucket_website_configuration.volttribe_website.website_endpoint
    origin_id   = "volttribe-s3-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"  # Important: Talks to S3 via HTTP
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # Cache Behavior

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "volttribe-s3-origin"
    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https" # Forces the Secure Lock
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  # Viewer Certificate (The Free HTTPS Lock)

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  # Restrictions (Required block)

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}

# 7. Output the CloudFront Link

output "cloudfront_url" {
  value = aws_cloudfront_distribution.volttribe_cdn.domain_name
}

# --- BACKEND INFRASTRUCTURE ---

# 8. The Database (DynamoDB)

resource "aws_dynamodb_table" "volttribe_db" {
  name         = "VoltTribeVisitors"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# 9. Security: Create a Role for Lambda

resource "aws_iam_role" "lambda_role" {
  name = "volttribe_lambda_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 10. Security: Give the Role permission to access DynamoDB & Logs

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess"
}

# 11. Zip the Python Code (Corrected Path)
data "archive_file" "zip_the_python_code" {
  type        = "zip"
  # Go up one level (..), then into backend folder
  source_file = "${path.module}/../backend/lambda_function.py"
  output_path = "${path.module}/../backend/lambda_function.zip"
}

# 12. The Lambda Function
resource "aws_lambda_function" "volttribe_lambda" {
  filename      = "${path.module}/../backend/lambda_function.zip"
  function_name = "VoltTribeCounter"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.12"

  source_code_hash = data.archive_file.zip_the_python_code.output_base64sha256
}
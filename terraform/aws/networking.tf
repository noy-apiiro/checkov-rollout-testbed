resource "aws_vpc" "no_flow_logs" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
}

resource "aws_default_security_group" "default_open" {
  vpc_id = aws_vpc.no_flow_logs.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_lb" "no_logs" {
  name               = "no-logs-lb"
  internal           = false
  load_balancer_type = "application"
  enable_deletion_protection = false
  drop_invalid_header_fields = false

  subnets = ["subnet-12345", "subnet-67890"]
}

resource "aws_lb_listener" "plain_http" {
  load_balancer_arn = aws_lb.no_logs.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "ok"
      status_code  = "200"
    }
  }
}

resource "aws_api_gateway_method" "no_auth" {
  rest_api_id   = "abc123"
  resource_id   = "res123"
  http_method   = "GET"
  authorization = "NONE"
  api_key_required = false
}

resource "aws_cloudfront_distribution" "weak_tls" {
  origin {
    domain_name = "example.com"
    origin_id   = "origin"
  }
  enabled         = true
  is_ipv6_enabled = true
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "origin"
    viewer_protocol_policy = "allow-all"
    forwarded_values {
      query_string = true
      cookies { forward = "all" }
    }
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
    minimum_protocol_version       = "TLSv1"
  }
}

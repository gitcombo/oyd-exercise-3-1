# IAM Role
resource "aws_iam_role" "app" {
  name = "${var.name}-${var.environment}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Inline Policy — solo s3:GetObject sobre server.rb
resource "aws_iam_role_policy" "s3_read" {
  name = "${var.name}-${var.environment}-s3-policy"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "arn:aws:s3:::${var.app_s3_bucket}/server.rb"
      }
    ]
  })
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "app" {
  name = "${var.name}-${var.environment}-profile"
  role = aws_iam_role.app.name
}

# Security Group
resource "aws_security_group" "app" {
  name        = "${var.name}-${var.environment}-sg"
  description = "Allow inbound TCP 8080 from allowed CIDRs only"

  ingress {
    description = "App port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.name}-${var.environment}-sg"
    Environment = var.environment
  }
}

# EC2 Instance
resource "aws_instance" "app" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  iam_instance_profile   = aws_iam_instance_profile.app.name
  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = <<-USERDATA
    #!/bin/bash
    dnf install -y ruby
    aws s3 cp s3://${var.app_s3_bucket}/server.rb /opt/server.rb
    COMPUTE_TYPE=ec2 nohup ruby /opt/server.rb &
  USERDATA

  tags = {
    Name        = "${var.name}-${var.environment}"
    Environment = var.environment
  }
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach port 8080"
  type        = list(string)
}

variable "app_s3_bucket" {
  description = "S3 bucket name where server.rb is stored"
  type        = string
}

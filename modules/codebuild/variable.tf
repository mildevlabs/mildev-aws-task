variable "environment" { type = string }
variable "app_name" { type = string }
variable "aws_region" { type = string }
variable "ecr_repository_url" { type = string }
variable "tags" { type = map(string) }
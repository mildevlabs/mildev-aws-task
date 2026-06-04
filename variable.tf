variable "aws_region" { default = "ap-southeast-1" }
variable "environment" { default = "dev" }
variable "cluster_name" { default = "microservices-cluster" }
variable "app_name" { default = "web-app" }
variable "container_port" { default = 80 }
variable "github_owner" { type = string }
variable "github_repo" { type = string }
variable "github_branch" { default = "main" }
variable "github_token" { type = string; sensitive = true }
variable "tags" {
  type    = map(string)
  default = { ManagedBy = "Terraform", Project = "DevSecOps-Assignment" }
}
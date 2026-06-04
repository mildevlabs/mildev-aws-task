variable "environment" { type = string }
variable "app_name" { type = string }
variable "github_owner" { type = string }
variable "github_repo" { type = string }
variable "github_branch" { type = string }
variable "github_token" { type = string; sensitive = true }
variable "codebuild_project_name" { type = string }
variable "ecs_cluster_name" { type = string }
variable "ecs_service_name" { type = string }
variable "tags" { type = map(string) }
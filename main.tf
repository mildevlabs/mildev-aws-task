terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}


data "aws_vpc" "default" { default = true }
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_ecr_repository" "app" {
  name                 = "${var.environment}-${var.app_name}"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
}

module "alb" {
  source         = "./modules/alb"
  environment    = var.environment
  vpc_id         = data.aws_vpc.default.id
  public_subnets = data.aws_subnets.default.ids
  container_port = var.container_port
  tags           = var.tags
}

module "ecs" {
  source                = "./modules/ecs"
  environment           = var.environment
  cluster_name          = var.cluster_name
  app_name              = var.app_name
  vpc_id                = data.aws_vpc.default.id
  private_subnets       = data.aws_subnets.default.ids 
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn
  container_image       = aws_ecr_repository.app.repository_url
  container_port        = var.container_port
  cpu                   = "256"
  memory                = "512"
  desired_count         = 1
  tags                  = var.tags
}

module "codebuild" {
  source             = "./modules/codebuild"
  environment        = var.environment
  app_name           = var.app_name
  aws_region         = var.aws_region
  ecr_repository_url = aws_ecr_repository.app.repository_url
  tags               = var.tags
}

module "codepipeline" {
  source                 = "./modules/codepipeline"
  environment            = var.environment
  app_name               = var.app_name
  github_owner           = var.github_owner
  github_repo            = var.github_repo
  github_branch          = var.github_branch
  github_token           = var.github_token
  codebuild_project_name = module.codebuild.project_name
  ecs_cluster_name       = module.ecs.cluster_name
  ecs_service_name       = module.ecs.service_name
  tags                   = var.tags
}
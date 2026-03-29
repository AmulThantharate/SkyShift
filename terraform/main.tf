terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "skyshift-cicd-tfstate"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project   = "SkyShift"
      ManagedBy = "Terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_ecr_repository" "app" {
  name         = var.repository_name
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecs_cluster" "main" {
  name = "skyshift-cluster"
}

resource "aws_ecs_task_definition" "initial" {
  family                   = "skyshift-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  container_definitions = jsonencode([{
    name  = "demo-app"
    image = "nginx:latest"
    portMappings = [{
      containerPort = 80,
      hostPort      = 80
    }]
  }])
}

module "dev" {
  source              = "./modules/env"
  env_name            = "dev"
  vpc_cidr            = "10.0.0.0/16"
  public_cidrs        = ["10.0.1.0/24", "10.0.2.0/24"]
  private_cidrs       = ["10.0.10.0/24", "10.0.11.0/24"]
  cluster_id          = aws_ecs_cluster.main.id
  cluster_name        = aws_ecs_cluster.main.name
  task_definition_arn = aws_ecs_task_definition.initial.arn
  codedeploy_role_arn = aws_iam_role.codedeploy_role.arn
}

module "qa" {
  source              = "./modules/env"
  env_name            = "qa"
  vpc_cidr            = "10.1.0.0/16"
  public_cidrs        = ["10.1.1.0/24", "10.1.2.0/24"]
  private_cidrs       = ["10.1.10.0/24", "10.1.11.0/24"]
  cluster_id          = aws_ecs_cluster.main.id
  cluster_name        = aws_ecs_cluster.main.name
  task_definition_arn = aws_ecs_task_definition.initial.arn
  codedeploy_role_arn = aws_iam_role.codedeploy_role.arn
}

module "production" {
  source              = "./modules/env"
  env_name            = "production"
  vpc_cidr            = "10.2.0.0/16"
  public_cidrs        = ["10.2.1.0/24", "10.2.2.0/24"]
  private_cidrs       = ["10.2.10.0/24", "10.2.11.0/24"]
  cluster_id          = aws_ecs_cluster.main.id
  cluster_name        = aws_ecs_cluster.main.name
  task_definition_arn = aws_ecs_task_definition.initial.arn
  codedeploy_role_arn = aws_iam_role.codedeploy_role.arn
}

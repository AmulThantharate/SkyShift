variable "env_name" {}
variable "vpc_cidr" {}
variable "public_cidrs" { type = list(string) }
variable "private_cidrs" { type = list(string) }
variable "cluster_id" {}
variable "cluster_name" {}
variable "task_definition_arn" {}
variable "codedeploy_role_arn" {}

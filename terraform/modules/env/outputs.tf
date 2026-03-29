output "app_name" { value = aws_codedeploy_app.main.name }
output "dg_name" { value = aws_codedeploy_deployment_group.main.deployment_group_name }
output "vpc_id" { value = aws_vpc.main.id }
output "public_subnet_ids" { value = aws_subnet.public[*].id }

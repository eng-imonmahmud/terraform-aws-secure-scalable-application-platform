output "alb_dns_name" {
  description = "The DNS name of the ALB"
  value       = aws_lb.main.dns_name
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "autoscaling_group_name" {
  description = "The name of the ASG"
  value       = aws_autoscaling_group.app.name
}

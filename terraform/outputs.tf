output "alb_dns_name" {
  description = "ALB DNS name- use this to access OpenProject"
  value       = aws_lb.main.dns_name

}

output "openproject_url" {
  description = "OpenProject URL"
  value       = "http://${aws_lb.main.dns_name}"

}

output "ec2_instance_id" {
  description = "EC2 instance IP"
  value       = aws_instance.openproject.id

}

output "ec2_public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.openproject.public_ip

}
output "public_ip" {
  description = "Point your domain's A record here, and use it as the EC2_HOST GitHub secret"
  value       = aws_eip.web.public_ip
}

output "ssh_command" {
  value = "ssh -i ~/.ssh/portfolio-deploy ubuntu@${aws_eip.web.public_ip}"
}

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1" # Mumbai
}

variable "project_name" {
  description = "Name used for tagging and naming resources"
  type        = string
  default     = "portfolio-app"
}

variable "instance_type" {
  description = "EC2 size (t3.micro is Free Tier eligible in most regions)"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Path to your SSH public key"
  type        = string
  default     = "~/.ssh/portfolio-deploy.pub"
}

variable "ssh_allowed_cidrs" {
  description = "IP ranges allowed to SSH in. Use your own IP, e.g. [\"203.0.113.5/32\"]"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

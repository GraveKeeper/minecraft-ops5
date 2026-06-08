variable "aws_region" {
  type        = string
  description = "AWS region for all resources"
}

variable "ami_id" {
  type        = string
  description = "Ubuntu AMI ID"
}

variable "instance_type" {
  type        = string
  description = "EC2 size"
  default     = "t3.small"
}

variable "key_name" {
  type        = string
  description = "Existing EC2 SSH key pair name"
}

variable "admin_cidr" {
  type        = string
  description = "Your public IP in CIDR form, e.g. 1.2.3.4/32"
}

variable "root_volume_size" {
  type        = number
  description = "Root disk size in GB"
  default     = 20
}

variable "world_backup_bucket" {
  type        = string
  description = "S3 bucket for Minecraft world backups"
}

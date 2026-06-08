provider "aws" {
  region = var.aws_region
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_iam_instance_profile" "lab" {
  name = "LabInstanceProfile"
}

resource "aws_security_group" "minecraft_sg" {
  name        = "minecraft-ops3-sg"
  description = "Allow SSH and Minecraft"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from admin"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Minecraft"
    from_port   = 25565
    to_port     = 25565
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "minecraft" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnets.default.ids[0]
  vpc_security_group_ids      = [aws_security_group.minecraft_sg.id]
  associate_public_ip_address = true
  key_name                    = var.key_name
  iam_instance_profile        = data.aws_iam_instance_profile.lab.name

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
  }

  tags = {
    Name = "minecraft-ops5-k3s"
  }

  user_data_replace_on_change = true

  user_data = <<-EOF
  #!/bin/bash
  set -e

  yum update -y
  yum install -y curl unzip

  curl -sfL https://get.k3s.io | sh -

  chmod 644 /etc/rancher/k3s/k3s.yaml

  systemctl enable k3s
  systemctl start k3s
  EOF
}

resource "aws_ecr_repository" "minecraft" {
  name = "minecraft-server"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket" "world_backups" {
  bucket = var.world_backup_bucket

  lifecycle {
    prevent_destroy = true
  }
}

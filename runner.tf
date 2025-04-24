resource "aws_security_group" "runner_sg" {
  name_prefix = "gitlab-runner-sg-v3-${terraform.workspace}-"
  vpc_id      = var.vpc_id

  # Bloco de egress
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Bloco de ingress para SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Bloco de ingress para HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "runner_role" {
  name               = "gitlab-runner-role-v3-${terraform.workspace}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_instance_profile" "runner_instance_profile" {
  name = "gitlab-runner-profile-v3-${terraform.workspace}"
  role = aws_iam_role.runner_role.name
}

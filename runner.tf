###############################################################################
# runner.tf – SG, IAM, AMI, EC2 for GitLab Runner (shell executor)
###############################################################################

# Gera um ID curto e aleatório para sufixar nos recursos IAM
resource "random_id" "run_id" {
  byte_length = 4
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

resource "aws_security_group" "runner_sg" {
  name_prefix = "gitlab-runner-sg-${terraform.workspace}-"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "runner_role" {
  name = "gitlab-runner-role-${terraform.workspace}-${random_id.run_id.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "runner_policy" {
  name   = "gitlab-runner-policy-${terraform.workspace}-${random_id.run_id.hex}"
  role   = aws_iam_role.runner_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["eks:DescribeCluster"]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "runner_profile" {
  name = "gitlab-runner-profile-${terraform.workspace}-${random_id.run_id.hex}"
  role = aws_iam_role.runner_role.name
}

resource "aws_instance" "runner" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = var.subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.runner_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.runner_profile.name
  associate_public_ip_address = true

  tags = {
    Name = "gitlab-runner-${terraform.workspace}"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e

    apt-get update
    apt-get install -y docker.io curl
    systemctl enable docker
    systemctl start docker

    curl -L --output /usr/local/bin/gitlab-runner \
      https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
    chmod +x /usr/local/bin/gitlab-runner

    useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash || true
    gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
    gitlab-runner start

    gitlab-runner register --non-interactive \\
      --url https://gitlab.com/ \\
      --registration-token ${var.runner_registration_token} \\
      --executor shell \\
      --description "Runner Microserviço" \\
      --tag-list "aws-vpc-runner" \\
      --run-untagged=false \\
      --locked=false
  EOF
}

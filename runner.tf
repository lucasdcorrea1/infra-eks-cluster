###############################################################################
# runner.tf – provisiona uma EC2 Ubuntu e registra o GitLab Runner (shell)
###############################################################################

# Puxa a AMI Ubuntu 20.04 mais recente
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Ubuntu official

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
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

    # Instala Docker e curl
    apt-get update
    apt-get install -y docker.io curl

    systemctl enable docker
    systemctl start docker

    # Baixa e instala o binário do GitLab Runner
    curl -L --output /usr/local/bin/gitlab-runner \
      https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
    chmod +x /usr/local/bin/gitlab-runner

    # Cria usuário e inicia o serviço
    useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash || true
    gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
    gitlab-runner start

    # Registra o runner usando o token passado como variável
    gitlab-runner register --non-interactive \\
      --url "https://gitlab.com/" \\
      --registration-token "${var.runner_registration_token}" \\
      --executor "shell" \\
      --description "Runner Microserviço" \\
      --tag-list "aws-vpc-runner" \\
      --run-untagged="false" \\
      --locked="false"
  EOF
}

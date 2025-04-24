resource "aws_security_group" "runner_sg" {
  name   = "gitlab-runner-sg-v3-${terraform.workspace}"
  vpc_id = var.vpc_id
  ...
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

resource "aws_instance" "runner_instance" {
  ami                    = "ami-04902260ca3d33422"
  instance_type          = "t3.micro"
  subnet_id              = element(var.subnet_ids, 0)
  vpc_security_group_ids = [aws_security_group.runner_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.runner_instance_profile.name
  ...
}

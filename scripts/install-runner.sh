#!/bin/bash
apt update && apt install -y docker.io curl
systemctl enable docker
systemctl start docker

curl -L --output /usr/local/bin/gitlab-runner https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
chmod +x /usr/local/bin/gitlab-runner
useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash
gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
gitlab-runner start

gitlab-runner register --non-interactive \
  --url "https://gitlab.com/" \
  --registration-token "${registration_token}" \
  --executor "shell" \
  --description "Runner Microserviço" \
  --tag-list "aws-vpc-runner" \
  --run-untagged="false" \
  --locked="false"

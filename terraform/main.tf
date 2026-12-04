terraform {
  backend "s3" {
    bucket       = "kovalvadym-tf-state"
    key          = "lab/terraform.tfstate"
    region       = "eu-north-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_security_group" "web" {
  name = "launch-wizard-1"

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami                    = "ami-05253e540604dbbae"
  instance_type          = "t3.micro"
  key_name               = "labakey"
  vpc_security_group_ids = [aws_security_group.web.id]

  user_data = <<-EOF
    #!/bin/bash
    curl -fsSL https://get.docker.com | sh
    docker run -d --name web -p 80:80 --restart unless-stopped kovalvadymit61f/lab-app:latest
    docker run -d --name watchtower --restart unless-stopped \
      -e DOCKER_API_VERSION=1.44 \
      -v /var/run/docker.sock:/var/run/docker.sock \
      containrrr/watchtower --interval 30 --cleanup web
  EOF

  tags = {
    Name = "Web App"
  }
}

output "public_ip" {
  value = aws_instance.web.public_ip
}
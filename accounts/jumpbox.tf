resource "aws_security_group" "jumpbox" {
  depends_on = [module.vpc]

  name        = "JumpboxAccessSecurityGroup"
  description = "Allow inbound traffic from Trusted networks"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.trusted_subnets
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Jumpbox Access"
  }
}

resource "tls_private_key" "jumpbox_ssh_private_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "jumpbox_ssh_key" {
  key_name   = "jumpbox-ssh-key"
  public_key = tls_private_key.jumpbox_ssh_private_key.public_key_openssh
}

resource "aws_iam_role" "jumpbox_role" {
  name               = "JumpboxRole"
  assume_role_policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
      {
        "Action": "sts:AssumeRole",
        "Principal": {
          "Service": "ec2.amazonaws.com"
        },
        "Effect": "Allow",
        "Sid": ""
      }
    ]
  })

  inline_policy {
    name = "JumpboxRoleInlinePolicy"
    policy = jsonencode({
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": [
            "ssmmessages:CreateControlChannel",
            "ssmmessages:CreateDataChannel",
            "ssmmessages:OpenControlChannel",
            "ssmmessages:OpenDataChannel"
          ],
          "Resource": "*"
        },
        {
          "Effect": "Allow",
          "Action": [
            "ssm:UpdateInstanceInformation",
            "ssm:ListInstanceAssociations"
          ],
          "Resource": "*"
        }
      ]
    })
  }
}

resource "aws_iam_instance_profile" "jumpbox_profile" {
  name = "JumpboxProfile"
  role = aws_iam_role.jumpbox_role.name
}

resource "aws_instance" "jumpbox" {
#  disable_api_termination     = true #enable later
  ami                         = "ami-0c618421e207909d0"
  associate_public_ip_address = true
  subnet_id                   = module.vpc.public_subnets[0]
  instance_type               = "t3.micro"
  vpc_security_group_ids      = [aws_security_group.jumpbox.id]
  key_name                    = aws_key_pair.jumpbox_ssh_key.key_name
  iam_instance_profile        = aws_iam_instance_profile.jumpbox_profile.name

  tags = {
    Name                      = "Jumpbox"
  }
}

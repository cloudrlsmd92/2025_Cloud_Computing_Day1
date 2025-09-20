resource "tls_private_key" "rsa" {
  algorithm = "RSA"
  rsa_bits = 4096
}

resource "aws_key_pair" "keypair" {
  key_name = "ws25"
  public_key = tls_private_key.rsa.public_key_openssh
}

resource "local_file" "keypair" {
  content = tls_private_key.rsa.private_key_pem
  filename = "./ws25.pem"
}

resource "aws_instance" "bastion" {
  ami = data.aws_ssm_parameter.latest_ami.value
  subnet_id = var.hub_public_c_id
  instance_type = "t3.small"
  key_name = aws_key_pair.keypair.key_name
  vpc_security_group_ids = [aws_security_group.bastion.id]
  associate_public_ip_address = true
  # disable_api_termination = true
  iam_instance_profile = aws_iam_instance_profile.bastion.name

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install --allowerasing -y jq curl wget unzip zip dos2unix
    dnf install -y mariadb105
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    sudo ./aws/install
    echo "Port 10100" >> /etc/ssh/sshd_config
    systemctl restart sshd
    yum install -y docker
    systemctl enable --now docker
    usermod -aG docker ec2-user
    usermod -aG docker root
    chmod 666 /var/run/docker.sock
    aws configure set default.region ap-northeast-2
    aws configure set default.output json
    su - ec2-user -c 'aws configure set default.region ap-northeast-2'
    su - ec2-user -c 'aws configure set default.output json'
    su - ec2-user -c 'aws s3 cp s3://${var.image_s3_bucket_id}/ /home/ec2-user/ --recursive'
    aws s3 rm s3://${var.image_s3_bucket_id} --recursive
    aws s3 rb s3://${var.image_s3_bucket_id} --force
    chown -R ec2-user:ec2-user /home/ec2-user/
    chmod +x /home/ec2-user/scripts/*
    dos2unix /home/ec2-user/scripts/*
    /home/ec2-user/scripts/db.sh
    /home/ec2-user/scripts/push.sh
    mkdir -p /home/ec2-user/pipeline/artifact/green
    mkdir -p /home/ec2-user/pipeline/artifact/red
    cp /home/ec2-user/ecs/green/* /home/ec2-user/pipeline/artifact/green/
    cp /home/ec2-user/ecs/red/* /home/ec2-user/pipeline/artifact/red/
    cp /home/ec2-user/scripts/green.sh /home/ec2-user/pipeline/
    cp /home/ec2-user/scripts/red.sh /home/ec2-user/pipeline/
    rm -rf /home/ec2-user/ecs/taskdef/
    chown -R ec2-user:ec2-user /home/ec2-user/
  EOF
  tags = {
    Name = "ws25-ec2-bastion"
  }
}

resource "aws_security_group" "bastion" {
  name = "ws25-EC2-SG"
  vpc_id = var.hub_vpc_id

  ingress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "10100"
    to_port = "10100"
  }

  egress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "22"
    to_port = "22"
  }

  egress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "80"
    to_port = "80"
  }
 
  egress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "443"
    to_port = "443"
  }

  egress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "10101"
    to_port = "10101"
  }

    tags = {
    Name = "ws25-EC2-SG"
  }
}

resource "aws_iam_role" "bastion" {
  name = "ws25-bastion-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}

resource "aws_iam_instance_profile" "bastion" {
  name = "ws25-bastion-role"
  role = aws_iam_role.bastion.name
}

resource "aws_eip" "bastion" {
  instance = aws_instance.bastion.id
  associate_with_private_ip = aws_instance.bastion.private_ip
}
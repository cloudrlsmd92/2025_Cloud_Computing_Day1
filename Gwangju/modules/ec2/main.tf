resource "tls_private_key" "rsa" {
  algorithm = "RSA"
  rsa_bits = 4096
}

resource "aws_key_pair" "keypair" {
  key_name = "gj2025"
  public_key = tls_private_key.rsa.public_key_openssh
}

resource "local_file" "keypair" {
  content = tls_private_key.rsa.private_key_pem
  filename = "./gj2025.pem"
}

resource "aws_instance" "bastion" {
  ami = data.aws_ssm_parameter.latest_ami.value
  subnet_id = var.hub_public_a_id
  instance_type = "t3.medium"
  key_name = aws_key_pair.keypair.key_name
  vpc_security_group_ids = [aws_security_group.bastion.id]
  associate_public_ip_address = true
  iam_instance_profile = aws_iam_instance_profile.bastion.name

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install --allowerasing -y jq curl wget unzip zip git dos2unix
    dnf install -y mariadb105
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    sudo ./aws/install
    echo "Port 2222" >> /etc/ssh/sshd_config
    systemctl restart sshd
    curl --silent --location "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_$(uname -s)_amd64.tar.gz" | tar xz -C /tmp
    sudo mv /tmp/eksctl /usr/local/bin
    curl -O https://s3.us-west-2.amazonaws.com/amazon-eks/1.32.3/2025-04-17/bin/linux/amd64/kubectl
    chmod +x kubectl
    mv kubectl /usr/local/bin
    curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
    chmod 700 get_helm.sh
    ./get_helm.sh
    rm -rf get_helm.sh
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
    rm -rf /home/ec2-user/network-firewall/
    chown -R ec2-user:ec2-user /home/ec2-user/
    chmod +x /home/ec2-user/scripts/*
    dos2unix /home/ec2-user/scripts/*
    /home/ec2-user/scripts/tag.sh
    /home/ec2-user/scripts/push.sh
    /home/ec2-user/scripts/db.sh
    /home/ec2-user/scripts/image.sh
    /home/ec2-user/scripts/k9s.sh
    /home/ec2-user/scripts/git-setup.sh
    /home/ec2-user/scripts/kube-setup.sh
    /home/ec2-user/scripts/deploy.sh
    chown -R ec2-user:ec2-user /home/ec2-user/
  EOF
  tags = {
    Name = "gj2025-bastion"
  }
}

resource "aws_security_group" "bastion" {
  name = "gj2025-EC2-SG"
  vpc_id = var.hub_vpc_id

  ingress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "2222"
    to_port = "2222"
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
    from_port = "3306"
    to_port = "3306"
  }

    tags = {
    Name = "gj2025-EC2-SG"
  }
}

resource "aws_iam_role" "bastion" {
  name = "gj2025-bastion-role"
  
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
  name = "gj2025-profile-bastion"
  role = aws_iam_role.bastion.name
}

resource "aws_eip" "bastion" {
  instance = aws_instance.bastion.id
  associate_with_private_ip = aws_instance.bastion.private_ip
}
resource "aws_security_group" "eks-control-plane" {
  name = "skills-EKS-Control-Plane-SG"
  vpc_id = var.app_vpc_id

  ingress {
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "443"
    to_port = "443"
  }
 
  egress {
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    from_port = "0"
    to_port = "0"
  }

    tags = {
    Name = "skills-EKS-Control-Plane-SG"
  }
}

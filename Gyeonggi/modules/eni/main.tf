data "aws_network_interface" "app_nlb_eni_a" {
  filter {
    name   = "description"
    values = ["ELB net/ws25-app-nlb/*"]
  }

  filter {
    name   = "subnet-id"
    values = [var.app_private_a_id]
  }
}

data "aws_network_interface" "app_nlb_eni_b" {
  filter {
    name   = "description"
    values = ["ELB net/ws25-app-nlb/*"]
  }

  filter {
    name   = "subnet-id"
    values = [var.app_private_b_id]
  }
}

data "aws_network_interface" "app_nlb_eni_c" {
  filter {
    name   = "description"
    values = ["ELB net/ws25-app-nlb/*"]
  }

  filter {
    name   = "subnet-id"
    values = [var.app_private_c_id]
  }
}

resource "aws_lb_target_group_attachment" "app_nlb_eni_a" {
  target_group_arn  = var.hub_nlb_tg_arn
  target_id         = data.aws_network_interface.app_nlb_eni_a.private_ip
  port              = 80
  availability_zone = "ap-northeast-2a"
}

resource "aws_lb_target_group_attachment" "app_nlb_eni_b" {
  target_group_arn  = var.hub_nlb_tg_arn
  target_id         = data.aws_network_interface.app_nlb_eni_b.private_ip
  port              = 80
  availability_zone = "ap-northeast-2b"
}

resource "aws_lb_target_group_attachment" "app_nlb_eni_c" {
  target_group_arn  = var.hub_nlb_tg_arn
  target_id         = data.aws_network_interface.app_nlb_eni_c.private_ip
  port              = 80
  availability_zone = "ap-northeast-2c" 
}
output "app_nlb_arn" {
  value = aws_lb.app_nlb.arn
}

output "app_alb_dns" {
  value = aws_lb.app_alb.dns_name
}

output "app_alb_arn" {
  value = aws_lb.app_alb.arn
}

output "app_alb_arn_suffix" {
  value = aws_lb.app_alb.arn_suffix
}

output "app_alb_default_listener_arn" {
  value = aws_lb_listener.app_alb_default.arn
}

output "app_alb_green_listener_arn" {
  value = aws_lb_listener.app_alb_green.arn
}

output "app_alb_red_listener_arn" {
  value = aws_lb_listener.app_alb_red.arn
}

output "app_alb_green_tg1_arn" {
  value = aws_alb_target_group.app_alb_green_tg1.arn
}

output "app_alb_green_tg2_arn" {
  value = aws_alb_target_group.app_alb_green_tg2.arn
}

output "app_alb_red_tg1_arn" {
  value = aws_alb_target_group.app_alb_red_tg1.arn
}

output "app_alb_red_tg2_arn" {
  value = aws_alb_target_group.app_alb_red_tg2.arn
}

output "app_alb_green_tg1_name" {
  value = aws_alb_target_group.app_alb_green_tg1.name
}

output "app_alb_green_tg2_name" {
  value = aws_alb_target_group.app_alb_green_tg2.name
}

output "app_alb_red_tg1_name" {
  value = aws_alb_target_group.app_alb_red_tg1.name
}

output "app_alb_red_tg2_name" {
  value = aws_alb_target_group.app_alb_red_tg2.name
}

output "hub_nlb_tg_arn" {
  value = aws_lb_target_group.hub_nlb.arn
}
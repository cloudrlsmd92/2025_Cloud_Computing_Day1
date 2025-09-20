variable "ecs_cluster_name" {
  type = string
}

variable "green_ecs_service_name" {
  type = string
}

variable "red_ecs_service_name" {
  type = string
}

variable "green_ecs_service_id" {
  type = string
}

variable "red_ecs_service_id" {
  type = string
}

variable "app_alb_default_listener_arn" {
  type = string
}

variable "app_alb_green_listener_arn" {
  type = string
}

variable "app_alb_red_listener_arn" {
  type = string
}

variable "app_alb_green_tg1_name" {
  type = string
}

variable "app_alb_green_tg2_name" {
  type = string
}

variable "app_alb_red_tg1_name" {
  type = string
}

variable "app_alb_red_tg2_name" {
  type = string
}
variable "hub_vpc_id" {
  type = string
}

variable "app_vpc_id" {
  type = string
}

variable "app_alb_arn_suffix" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "green_ecs_service_name" {
  type = string
}

variable "red_ecs_service_name" {
  type = string
}

variable "green_ecs_taskdef_name" {
  type = string
}

variable "red_ecs_taskdef_name" {
  type = string
}
variable "app_vpc_id" {
  type = string
}

variable "app_private_a_id" {
  type = string
}

variable "app_private_b_id" {
  type = string
}

variable "app_private_c_id" {
  type = string
}

variable "green_ecr_url" {
  type = string
}

variable "red_ecr_url" {
  type = string
}

variable "firelens_ecr_url" {
  type = string
}

variable "db_secrets_manager_arn" {
  type = string
}

variable "app_alb_green_tg1_arn" {
  type = string
}

variable "app_alb_green_tg2_arn" {
  type = string
}

variable "app_alb_red_tg1_arn" {
  type = string
}

variable "app_alb_red_tg2_arn" {
  type = string
}

variable "kms_arn" {
  type = string
}
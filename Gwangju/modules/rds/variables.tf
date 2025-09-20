variable "app_vpc_id" {
  type = string
}

variable "app_protected_a_id" {
  type = string
}

variable "app_protected_b_id" {
  type = string
}

variable "rds_kms_arn" {
  type = string
}

variable "db_secrets_manager_id" {
  type = string
}

variable "db_proxy_secrets_manager_id" {
  type = string
}

variable "db_proxy_secrets_manager_arn" {
  type = string
}
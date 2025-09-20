variable "hub_vpc_id" {
  type = string
}

variable "app_vpc_id" {
  type = string
}

variable "hub_public_a_id" {
  type = string
}

variable "hub_public_b_id" {
  type = string
}

variable "app_private_a_id" {
  type = string
}

variable "app_private_b_id" {
  type = string
}

variable "vpce_eni_ids" {
  type = list(string)
}
locals {
  eni_map = {
    "eni-0" = var.vpce_eni_ids[0]
    "eni-1" = var.vpce_eni_ids[1]
  }
}
module "hub_vpc" {
  source = "./modules/vpc/hub"
}

module "app_vpc" {
  source = "./modules/vpc/app"
}

module "peering" {
  source = "./modules/vpc/peering"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_vpc_cidr = module.hub_vpc.hub_vpc_cidr
  app_vpc_cidr = module.app_vpc.app_vpc_cidr
  hub_public_rt_id = module.hub_vpc.hub_public_rt_id
  app_public_rt_id = module.app_vpc.app_public_rt_id
  app_private_a_rt_id = module.app_vpc.app_private_a_rt_id
  app_private_b_rt_id = module.app_vpc.app_private_b_rt_id
  app_private_c_rt_id = module.app_vpc.app_private_c_rt_id
  app_protected_a_rt_id = module.app_vpc.app_protected_a_rt_id
  app_protected_c_rt_id = module.app_vpc.app_protected_c_rt_id
}

module "endpoint" {
  source = "./modules/vpc/endpoint"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  app_private_c_id = module.app_vpc.app_private_c_id
  app_private_a_rt_id = module.app_vpc.app_private_a_rt_id
  app_private_b_rt_id = module.app_vpc.app_private_b_rt_id
  app_private_c_rt_id = module.app_vpc.app_private_c_rt_id
}

module "flow-log" {
  source = "./modules/vpc/flow-log"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_log_group_arn = module.cloudwatch.hub_log_group_arn
  app_log_group_arn = module.cloudwatch.app_log_group_arn

  depends_on = [ 
    module.cloudwatch
  ]
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  app_alb_arn_suffix = module.elb.app_alb_arn_suffix
  ecs_cluster_name = module.ecs.ecs_cluster_name
  green_ecs_service_name = module.ecs.green_ecs_service_name
  red_ecs_service_name = module.ecs.red_ecs_service_name
  green_ecs_taskdef_name = module.ecs.green_ecs_taskdef_name
  red_ecs_taskdef_name = module.ecs.red_ecs_taskdef_name

}

module "ec2" {
  source = "./modules/ec2"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  hub_public_c_id = module.hub_vpc.hub_public_c_id
  image_s3_bucket_id = module.file.image_s3_bucket_id

  depends_on = [ 
    module.ecr,
    module.rds,
    module.secrets-manager
  ]
}

module "kms" {
  source = "./modules/kms"
}

module "rds" {
  source = "./modules/rds"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_protected_a_id = module.app_vpc.app_protected_a_id
  app_protected_c_id = module.app_vpc.app_protected_c_id
  kms_arn = module.kms.kms_arn
}

module "secrets-manager" {
  source = "./modules/secrets-manager"

  kms_id = module.kms.kms_id
  kms_arn = module.kms.kms_arn
  rds_username = module.rds.rds_username
  rds_password = module.rds.rds_password
  rds_endpoint = module.rds.rds_endpoint
  rds_port = module.rds.rds_port
}

module "ecr" {
  source = "./modules/ecr"

  kms_id = module.kms.kms_id
}

module "s3" {
  source = "./modules/s3"

  player_number = local.player_number
}

module "elb" {
  source = "./modules/elb"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_public_a_id = module.hub_vpc.hub_public_a_id
  hub_public_c_id = module.hub_vpc.hub_public_c_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  app_private_c_id = module.app_vpc.app_private_c_id
}

module "eni" {
  source = "./modules/eni"

  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  app_private_c_id = module.app_vpc.app_private_c_id
  hub_nlb_tg_arn = module.elb.hub_nlb_tg_arn

  depends_on = [ 
    module.elb
   ]
}
module "ecs" {
  source = "./modules/ecs"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  app_private_c_id = module.app_vpc.app_private_c_id
  green_ecr_url = module.ecr.green_ecr_url
  red_ecr_url = module.ecr.red_ecr_url
  firelens_ecr_url = module.ecr.firelens_ecr_url
  db_secrets_manager_arn = module.secrets-manager.db_secrets_manager_arn
  app_alb_green_tg1_arn = module.elb.app_alb_green_tg1_arn
  app_alb_green_tg2_arn = module.elb.app_alb_green_tg2_arn
  app_alb_red_tg1_arn = module.elb.app_alb_red_tg1_arn
  app_alb_red_tg2_arn = module.elb.app_alb_red_tg2_arn
  kms_arn = module.kms.kms_arn

  depends_on = [
    module.ec2,
    module.ecr
   ]
}

module "codedeploy" {
  source = "./modules/codedeploy"

  ecs_cluster_name = module.ecs.ecs_cluster_name
  green_ecs_service_name = module.ecs.green_ecs_service_name
  red_ecs_service_name = module.ecs.red_ecs_service_name
  green_ecs_service_id = module.ecs.green_ecs_service_id
  red_ecs_service_id = module.ecs.red_ecs_service_id
  app_alb_default_listener_arn = module.elb.app_alb_default_listener_arn
  app_alb_green_listener_arn = module.elb.app_alb_green_listener_arn
  app_alb_red_listener_arn = module.elb.app_alb_red_listener_arn
  app_alb_green_tg1_name = module.elb.app_alb_green_tg1_name
  app_alb_green_tg2_name = module.elb.app_alb_green_tg2_name
  app_alb_red_tg1_name = module.elb.app_alb_red_tg1_name
  app_alb_red_tg2_name = module.elb.app_alb_red_tg2_name
}

module "codepipeline" {
  source = "./modules/codepipeline"

  green_s3_bucket = module.s3.green_s3_bucket
  red_s3_bucket = module.s3.red_s3_bucket
  green_codedeploy_app_name = module.codedeploy.green_codedeploy_app_name
  green_codedeploy_group_name = module.codedeploy.green_codedeploy_group_name
  red_codeploy_app_name = module.codedeploy.red_codeploy_app_name
  red_codeploy_group_name = module.codedeploy.red_codeploy_group_name
}

module "file" {
  source = "./modules/file"
}
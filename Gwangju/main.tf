module "hub_vpc" {
  source = "./modules/vpc/hub"
}

module "app_vpc" {
  source = "./modules/vpc/app"
}

module "transit-gateway" {
  source = "./modules/vpc/transit-gateway"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_private_a_id = module.hub_vpc.hub_private_a_id
  hub_private_b_id = module.hub_vpc.hub_private_b_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  hub_public_rt_id = module.hub_vpc.hub_public_rt_id
  hub_private_a_rt_id = module.hub_vpc.hub_private_a_rt_id
  hub_private_b_rt_id = module.hub_vpc.hub_private_b_rt_id
  hub_firewall_rt_id = module.hub_vpc.hub_firewall_rt_id
  app_private_a_rt_id = module.app_vpc.app_private_a_rt_id
  app_private_b_rt_id = module.app_vpc.app_private_b_rt_id
  app_protected_a_rt_id = module.app_vpc.app_protected_a_rt_id
  app_protected_b_rt_id = module.app_vpc.app_protected_b_rt_id
}

module "network-firewall" {
  source = "./modules/network-firewall"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  hub_firewall_id = module.hub_vpc.hub_firewall_id
  hub_public_rt_id  = module.hub_vpc.hub_public_rt_id
  hub_private_a_rt_id = module.hub_vpc.hub_private_a_rt_id
  hub_private_b_rt_id = module.hub_vpc.hub_private_b_rt_id
  firewall_log_group_name = module.cloudwatch.firewall_log_group_name
}

module "cloudwatch" {
  source = "./modules/cloudwatch"
}

module "kms" {
  source = "./modules/kms"
}

module "rds" {
  source = "./modules/rds"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_protected_a_id = module.app_vpc.app_protected_a_id
  app_protected_b_id = module.app_vpc.app_protected_b_id
  rds_kms_arn = module.kms.rds_kms_arn
  db_secrets_manager_id = module.secrets-manager.db_secrets_manager_id
  db_proxy_secrets_manager_id = module.secrets-manager.db_proxy_secrets_manager_id
  db_proxy_secrets_manager_arn = module.secrets-manager.db_proxy_secrets_manager_arn
}

module "secrets-manager" {
  source = "./modules/secrets-manager"

  github_user = local.github_user
  github_access_token = local.github_access_token
}

module "ec2" {
  source = "./modules/ec2"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  hub_public_a_id = module.hub_vpc.hub_public_a_id
  image_s3_bucket_id = module.file.image_s3_bucket_id

  depends_on = [ 
    module.rds,
    module.secrets-manager,
    module.ecr,
    module.elb,
    module.eks
   ]
}

module "ecr" {
  source = "./modules/ecr"

  ecr_kms_id = module.kms.ecr_kms_id
}

module "eks" {
  source = "./modules/eks"

  app_vpc_id = module.app_vpc.app_vpc_id
}

module "elb" {
  source = "./modules/elb"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_public_a_id = module.hub_vpc.hub_public_a_id
  hub_public_b_id = module.hub_vpc.hub_public_b_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  vpce_eni_ids = module.vpce.vpce_eni_ids
}

module "vpce" {
  source = "./modules/vpce"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  hub_public_a_id = module.hub_vpc.hub_public_a_id
  hub_public_b_id = module.hub_vpc.hub_public_b_id
  app_nlb_arn = module.elb.app_nlb_arn
}

module "codebuild" {
  source = "./modules/codebuild"

  github_user = local.github_user
  github_access_token = local.github_access_token
  github_secrets_manager_id = module.secrets-manager.github_secrets_manager_id
}

module "codepipeline" {
  source = "./modules/codepipeline"

  green_codebuild_name = module.codebuild.green_codebuild_name
  red_codebuild_name = module.codebuild.red_codebuild_name
  github_user = local.github_user
  github_access_token = local.github_access_token
}

module "file" {
  source = "./modules/file"
}
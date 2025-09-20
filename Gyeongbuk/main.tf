module "hub_vpc" {
  source = "./modules/vpc/hub"
}

module "app_vpc" {
  source = "./modules/vpc/app"
}

module "endpoint" {
  source = "./modules/vpc/endpoint"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_private_a_id = module.app_vpc.app_private_a_id
  app_private_b_id = module.app_vpc.app_private_b_id
  app_private_a_rt_id = module.app_vpc.app_private_a_rt_id
  app_private_b_rt_id = module.app_vpc.app_private_b_rt_id
}

module "peering" {
  source = "./modules/vpc/peering"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  app_vpc_id = module.app_vpc.app_vpc_id
  hub_vpc_cidr = module.hub_vpc.hub_vpc_cidr
  app_vpc_cidr = module.app_vpc.app_vpc_cidr
  hub_inspect_rt_id = module.hub_vpc.hub_inspect_rt_id
  app_public_rt_id = module.app_vpc.app_public_rt_id
  app_private_a_rt_id = module.app_vpc.app_private_a_rt_id
  app_private_b_rt_id = module.app_vpc.app_private_b_rt_id
  app_protected_rt_id = module.app_vpc.app_protected_rt_id
}

module "network-firewall" {
  source = "./modules/network-firewall"

  hub_vpc_id = module.hub_vpc.hub_vpc_id
  hub_inspect_a_id = module.hub_vpc.hub_inspect_a_id
  hub_inspect_b_id = module.hub_vpc.hub_inspect_b_id
  hub_public_rt_id = module.hub_vpc.hub_public_rt_id
  hub_igw_rt_id = module.hub_vpc.hub_igw_rt_id
  hub_public_a_az = module.hub_vpc.hub_public_a_az
  hub_public_b_az = module.hub_vpc.hub_public_b_az
}

module "kms" {
  source = "./modules/kms"
}

module "rds" {
  source = "./modules/rds"

  app_vpc_id = module.app_vpc.app_vpc_id
  app_protected_a_id = module.app_vpc.app_protected_a_id
  app_protected_b_id = module.app_vpc.app_private_b_id
}

module "secrets-manager" {
  source = "./modules/secrets-manager"

  secrets_kms_arn = module.kms.secrets_kms_arn
  rds_username = module.rds.rds_username
  rds_password = module.rds.rds_password
  rds_address = module.rds.rds_address
  rds_port = module.rds.rds_port
  github_user = local.github_user
  github_access_token = local.github_access_token
}

module "opensearch" {
  source = "./modules/opensearch"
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
    module.eks,
    module.opensearch
   ]
}

module "ecr" {
  source = "./modules/ecr"

  ecr_kms_arn = module.kms.ecr_kms_arn
}

module "s3" {
  source = "./modules/s3"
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

module "file" {
  source = "./modules/file"
}
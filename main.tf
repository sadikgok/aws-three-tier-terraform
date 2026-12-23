
module "deployment" {
  source = "./modules/deployment"

  project_name = var.project_name
  aws_region   = var.aws_region
}


module "network" {
  source = "./modules/network"

  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
}

module "security" {
  source = "./modules/security"

  project_name = var.project_name
  vpc_id       = module.network.vpc_id
}


module "iam" {
  source = "./modules/iam"

  project_name          = var.project_name
  deployment_bucket_arn = module.deployment.bucket_arn
  db_resource_id        = module.database.db_resource_id
  master_secret_arn     = "arn:aws:secretsmanager:eu-north-1:152844031671:secret:rds!db-b226bd0c-13dd-4c7f-b490-002d125dee75-6aVChk"
}



module "compute" {
  source = "./modules/compute"

  project_name          = var.project_name
  instance_type         = "t3.micro"
  subnet_id             = module.network.app_subnet_ids[0]
  security_group_id     = module.security.ec2_security_group_id
  instance_profile_name = module.iam.ec2_instance_profile_name
}


module "database" {
  source = "./modules/database"

  project_name      = var.project_name
  subnet_ids        = module.network.database_subnet_ids
  security_group_id = module.security.rds_security_group_id
  engine_version    = "8.0.46-rds.20260908"
}

module "endpoints" {
  source = "./modules/endpoints"

  project_name = var.project_name
  aws_region   = var.aws_region

  vpc_id         = module.network.vpc_id
  subnet_ids     = module.network.app_subnet_ids
  route_table_id = module.network.app_route_table_id

  security_group_id = module.security.vpc_endpoints_security_group_id
}

module "load_balancer" {
  source = "./modules/load-balancer"

  project_name = var.project_name

  vpc_id = module.network.vpc_id

  public_subnet_ids = module.network.public_subnet_ids

  security_group_id = module.security.alb_security_group_id

  instance_id = module.compute.instance_id
}
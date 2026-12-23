data "aws_ssm_parameter" "amazon_linux" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

module "deployment" {
  source = "./modules/deployment"

  project_name    = var.project_name
  aws_region      = var.aws_region
  application_dir = "${path.root}/application"
  ca_bundle_path  = "${path.root}/global-bundle.pem"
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

module "endpoints" {
  source = "./modules/endpoints"

  project_name      = var.project_name
  aws_region        = var.aws_region
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.app_subnet_ids
  route_table_id    = module.network.app_route_table_id
  security_group_id = module.security.vpc_endpoints_security_group_id
}

module "database" {
  source = "./modules/database"

  project_name      = var.project_name
  subnet_ids        = module.network.database_subnet_ids
  security_group_id = module.security.rds_security_group_id
  engine_version    = var.db_engine_version
  multi_az          = var.db_multi_az
}

module "iam" {
  source = "./modules/iam"

  project_name          = var.project_name
  aws_region            = var.aws_region
  deployment_bucket_arn = module.deployment.bucket_arn
  db_resource_id        = module.database.db_resource_id
  db_username           = var.db_app_username
}

module "compute" {
  source = "./modules/compute"

  project_name          = var.project_name
  aws_region            = var.aws_region
  ami_id                = nonsensitive(data.aws_ssm_parameter.amazon_linux.value)
  instance_type         = "t3.micro"
  subnet_id             = module.network.app_subnet_ids[0]
  security_group_id     = module.security.ec2_security_group_id
  instance_profile_name = module.iam.ec2_instance_profile_name

  release_s3_uri = module.deployment.release_s3_uri
  db_host        = module.database.db_address
  db_name        = module.database.db_name
  db_username    = var.db_app_username

  # The server downloads its release on boot, so the S3 route, the permissions
  # and the security group rules must exist first.
  depends_on = [module.endpoints, module.iam, module.security]
}

module "load_balancer" {
  source = "./modules/load-balancer"

  project_name      = var.project_name
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  security_group_id = module.security.alb_security_group_id
  instance_id       = module.compute.instance_id
}

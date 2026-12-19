data "aws_caller_identity" "current" {}

locals {
  name = "${var.project_name}-${var.environment}"

  bucket_name = "${local.name}-${data.aws_caller_identity.current.account_id}-${var.aws_region}"
}

module "network" {
  source     = "./modules/network"
  name       = local.name
  admin_cidr = var.admin_cidr
}

module "backup_bucket" {
  source      = "./modules/backup_bucket"
  bucket_name = local.bucket_name
}

module "compute" {
  source            = "./modules/compute"
  name              = local.name
  instance_type     = var.instance_type
  subnet_id         = module.network.subnet_id
  security_group_id = module.network.security_group_id
  public_key_path   = var.public_key_path
  bucket_arn        = module.backup_bucket.bucket_arn
}

output "instance_id" {
  value = module.compute.instance_id
}

output "public_ip" {
  value = module.compute.public_ip
}

output "public_url" {
  value = module.compute.public_url
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "security_group_id" {
  value = module.network.security_group_id
}

output "backup_bucket" {
  value = module.backup_bucket.bucket_name
}

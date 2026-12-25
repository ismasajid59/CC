variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the subnet"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI"
  type        = string
}

variable "vpc_cidr_block" {
  description = "IPv4 CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "Enter a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "IPv4 CIDR block for the public subnet"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr_block))
    error_message = "Enter a valid subnet CIDR block."
  }
}

variable "env_prefix" {
  description = "Unique environment name prefix"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_key" {
  description = "Path to the SSH public key"
  type        = string
}

variable "backend_servers" {
  description = "Primary and backup Apache servers"

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))

  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      toset([for s in var.backend_servers : s.name]) ==
      toset(["web-1", "web-2", "web-3"])
    )
    error_message = "Use exactly web-1, web-2 and web-3."
  }
}

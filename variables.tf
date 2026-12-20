variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix used for resource names and tags."
  type        = string
  default     = "efs-practical"
}

variable "availability_zones" {
  description = "AZs to place one web server and one EFS mount target in."
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "instance_type" {
  description = "EC2 instance type for the web servers."
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Existing EC2 key pair name for SSH. Leave null to rely on SSM Session Manager only."
  type        = string
  default     = null
}

variable "ssh_cidr" {
  description = "CIDR allowed to SSH (22). The diagram uses 0.0.0.0/0; narrow this to your IP in practice."
  type        = string
  default     = "0.0.0.0/0"
}

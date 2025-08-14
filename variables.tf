variable "region" {
  type        = string
  description = "aws region"
}
variable "project_name" {
  type        = string
  description = "name of the project"
}
variable "project_env" {
  type        = string
  description = "environment of the project"
}
variable "project_owner" {
  type        = string
  description = "environment of the project"
}

variable "vpc_cidr" {
  type        = string
  description = "cider of the vpc"
}

variable "subnet_count" {
  type        = number
  description = "number of subnets"
}


provider "aws" {
  region = "ap-south-1"
  default_tags {
    tags = {
      project_name  = "${var.project_name}"
      project_env   = "${var.project_env}"
      project_owner = "${var.project_owner}"
    }
  }
}

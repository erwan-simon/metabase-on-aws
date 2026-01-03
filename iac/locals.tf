locals {
  stage_name                = terraform.workspace
  domain_name               = "metabase"
  environment_name          = "${var.project_name}_${local.domain_name}_${local.stage_name}"
  metabase_docker_image_tag = "v0.54.x"
  cidr_to_whitelist         = split(",", var.cidr_list_to_whitelist)
}

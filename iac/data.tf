data "aws_region" "current" {}

data "aws_caller_identity" "current" {}

data "aws_vpc" "main" {
  filter {
    name   = "tag:Name"
    values = toset(["${var.project_name}_network_platform_prod"])
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }
  tags = {
    Tier = "Public"
  }
}

data "aws_subnet" "publics" {
  for_each = toset(data.aws_subnets.public.ids)
  id       = each.value
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }
  tags = {
    Tier = "Private"
  }
}

data "aws_subnet" "privates" {
  for_each = toset(data.aws_subnets.private.ids)
  id       = each.value
}

data "aws_subnets" "intra" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main.id]
  }
  tags = {
    Tier = "Intra"
  }
}

data "aws_network_interfaces" "load_balancer" {
  filter {
    name   = "group-id"
    values = [aws_security_group.load_balancer.id]
  }
  depends_on = [aws_lb.main]
}

data "aws_network_interface" "load_balancer" {
  id = data.aws_network_interfaces.load_balancer.ids[0]
}

# usefull to make apply fail if NAT gateway is not deployed
data "aws_nat_gateways" "main" {
  vpc_id = data.aws_vpc.main.id

  filter {
    name   = "state"
    values = ["available"]
  }
}

data "aws_db_cluster_snapshot" "latest" {
  most_recent           = true
  db_cluster_identifier = replace(local.environment_name, "_", "-")

}

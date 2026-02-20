data "aws_vpc" "internal" {
  id = var.id_vpc_internal
}

data "aws_route_tables" "internal_private" {
    vpc_id = data.aws_vpc.internal.id
}

locals {
  private_rt_internal = [for rt in data.aws_route_tables.internal_private.ids : rt ]
}


data "aws_vpc" "nonprd" {
  id = var.id_vpc_nonprd
}

data "aws_route_tables" "nonprd_private" {
    vpc_id = data.aws_vpc.nonprd.id
}

locals {
  private_rt_nonprd = [for rt in data.aws_route_tables.nonprd_private.ids : rt ]
}





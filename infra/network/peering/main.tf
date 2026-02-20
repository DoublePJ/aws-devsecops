provider "aws" {
  region     = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

resource "aws_vpc_peering_connection" "internal_nonprd" {
  vpc_id = data.aws_vpc.internal.id
  peer_vpc_id = data.aws_vpc.nonprd.id
  auto_accept = true

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  accepter {
    allow_remote_vpc_dns_resolution = true
  }


  tags = {
    Name = "internal-nonprd-peering"
  }
}

resource "aws_route" "internal_to_nonprd" {
  count = length(local.private_rt_internal)
  route_table_id = local.private_rt_internal[count.index]
  destination_cidr_block = data.aws_vpc.nonprd.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.internal_nonprd.id
}

resource "aws_route" "nonprd_to_internal" {
  count = length(local.private_rt_nonprd)
  route_table_id = local.private_rt_nonprd[count.index]
  destination_cidr_block = data.aws_vpc.internal.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.internal_nonprd.id
}
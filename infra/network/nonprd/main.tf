provider "aws" {
  region     = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

resource "aws_vpc" "nonprd" {
  cidr_block           = "10.30.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support  = true

  tags = {
    Name = "vpc-nonprd"
  }
}

data "aws_availability_zones" "available" {}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.nonprd.id
  cidr_block              = "10.30.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "subnet-nonprd-public"
  }
}

locals {
  private_subnet_cidr = [
    "10.30.101.0/24",
    "10.30.102.0/24",
    "10.30.103.0/24"
  ]
}

resource "aws_subnet" "private_subnet" {
  count             = 3
  vpc_id            = aws_vpc.nonprd.id
  cidr_block        = local.private_subnet_cidr[count.index]
  availability_zone = data.aws_availability_zones.available.names[count.index]

  
  tags = {
    Name = "subnet-nonprd-private-${count.index}"

    "kubernetes.io/cluster/eks-nonprd" = "shared"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.nonprd.id

  tags = {
    Name = "nonprd-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.nonprd.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "nonprd-public-rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_eip" "nat_eip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id

  tags = {
    Name = "nonprd-nat"
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.nonprd.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat.id
  }

  tags = {
    Name = "nonprd-private-rt"
  }
}

resource "aws_route_table_association" "private_assoc" {
  count          = 3
  subnet_id      = aws_subnet.private_subnet[count.index].id
  route_table_id = aws_route_table.private_rt.id
}


# helm install nginx-ingress-private ingress-nginx/ingress-nginx \
#   --namespace kube-system \
#   --set controller.ingressClass=nginx-internal \
#   --set controller.ingressClassResource.name=nginx-internal \
#   --set controller.ingressClassResource.controllerValue="k8s.io/ingress-nginx-internal" \
#   --set controller.service.type=LoadBalancer \
#   --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-internal"="true" \
#   --set controller.service.annotations."service\.beta\.kubernetes\.io/aws-load-balancer-type"="nlb" \
#   --set controller.metrics.enabled=true 
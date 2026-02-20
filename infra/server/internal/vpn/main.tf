provider "aws" {
  region     = var.region
  access_key = var.access_key
  secret_key = var.secret_key
}

resource "aws_security_group" "ec2_sg" {
  name = "${var.name}-sg"
  vpc_id = var.id_vpc

  ingress {
    description = "SSH"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "http"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "https"
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "udp"
    from_port = 1194
    to_port = 1198
    protocol = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "udp"
    from_port = 53
    to_port = 53
    protocol = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "udp"
    from_port = 4500
    to_port = 4500
    protocol = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}

resource "aws_eip" "eip_public" {
  domain = "vpc"
  tags = {
    Name = "eip_${var.name}"
  }
}

resource "aws_network_interface" "ec2_ip_private" {
  subnet_id = var.subnet_id
  private_ips = ["10.20.1.10"]
  security_groups = [aws_security_group.ec2_sg.id]

  tags = {
    Name = "private_network_${var.name}"
  }
}


resource "aws_eip_association" "ec2_eip_assoc" {
  allocation_id = aws_eip.eip_public.id
  network_interface_id = aws_network_interface.ec2_ip_private.id
}


resource "aws_instance" "ec2" {
  ami = var.ami
  instance_type = var.instance_type
  key_name = var.key_name

  primary_network_interface {
    network_interface_id = aws_network_interface.ec2_ip_private.id
  }

  tags = {
    Name = "${var.name}"
  }

  
}
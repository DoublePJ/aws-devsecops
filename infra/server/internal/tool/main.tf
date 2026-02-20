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
    description = "ui"
    from_port = 3000
    to_port = 3000
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "tempo"
    from_port = 4318
    to_port = 4318
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_network_interface" "ec2_ip_private" {
  subnet_id = var.subnet_id
  private_ips = ["10.20.101.11"]
  security_groups = [aws_security_group.ec2_sg.id]

  tags = {
    Name = "private_network_${var.name}"
  }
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
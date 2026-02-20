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
    description = "http"
    from_port = 8080
    to_port = 8080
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

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}


resource "aws_network_interface" "ec2_ip_private" {
  subnet_id = var.subnet_id
  private_ips = ["10.30.101.12"]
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

  root_block_device {
    volume_type = "gp3"   
    volume_size = 30      
    delete_on_termination = true
    encrypted = true
  }

  tags = {
    Name = "${var.name}"
  }
}

# resource "aws_ebs_volume" "extra_ssd" {
#   availability_zone = aws_instance.ec2.availability_zone
#   size              = 50       
#   type              = "gp3"     
#   encrypted         = true

#   tags = {
#     Name = "${var.name}-data"
#   }
# }

# resource "aws_volume_attachment" "extra_ssd_attach" {
#   device_name = "/dev/xvdf"
#   volume_id   = aws_ebs_volume.extra_ssd.id
#   instance_id = aws_instance.ec2.id
# }
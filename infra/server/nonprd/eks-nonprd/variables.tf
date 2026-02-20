variable "region" {
  default = "ap-southeast-7"
}

variable "access_key" {
  default =  ""
}

variable "secret_key" {
  default = ""
}

variable "cluster_name" {
  default = "eks-nonprd"
}

variable "subnet_ids" {
  default = [
    "subnet-0b792c12a75211ddb" , 
    "subnet-0b2a923e2cd7cda97" , 
    "subnet-0160d9bbd1fa0a357"]
}


variable "vpc_id" {
  default = "vpc-0c7a1076786b5d9b5"
}
variable "aws_region" {
  type    = string
  default = "eu-west-2"
}

variable "db_identifier" {
  type    = string
  default = "moj-justice-redact-db"
}

variable "db_name" {
  type    = string
  default = "justicesredact"
}

variable "db_username" {
  type      = string
  sensitive = true
  default   = "dbadmin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "subnet_ids" {
  type    = list(string)
  default = []
}

variable "vpc_id" {
  type    = string
  default = ""
}

variable "allowed_security_groups" {
  type    = list(string)
  default = []
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "aws_access_key" {
  description = "AWS Access Key ID"
  type = string
}

variable "aws_secret_key" {
  description = "AWS Secret Access Key"
  type = string
  sensitive = true
}

variable "aws_region" {
  description = "AWS Region"
  type = string
  default = "eu-west-3"
}
variable "aws_region" {
  type = string
  default = "ap-southeast-1"
}

variable "azs" {
  type = list(string)
  default = ["ap-southeast-1a", "ap-southeast-1b"]
}
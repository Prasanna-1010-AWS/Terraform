terraform {
  backend "s3" {
    key     = "astronomy-shop/staging/terraform.tfstate"
    region  = "ap-south-1"
    encrypt = true
  }
}

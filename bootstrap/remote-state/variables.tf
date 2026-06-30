variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "state_bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for Terraform state."
}

variable "lock_table_name" {
  type        = string
  description = "DynamoDB table name for Terraform state locking."
  default     = "terraform-locks"
}

variable "force_destroy_state_bucket" {
  type        = bool
  description = "Allow deleting the state bucket even when objects exist. Keep false for real environments."
  default     = false
}

variable "tags" {
  type = map(string)
  default = {
    Project       = "astronomy-shop"
    Application   = "astronomy-shop"
    Service       = "astronomy-shop"
    Component     = "remote-state"
    Environment   = "bootstrap"
    ManagedBy     = "Terraform"
    TerraformRoot = "bootstrap/remote-state"
    Repository    = "astronomy-shop-gitops"
    Owner         = "Prasanna-1010-AWS"
    Region        = "ap-south-1"
    Purpose       = "remote-state"
  }
}

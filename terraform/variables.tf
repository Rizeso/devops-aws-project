variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

###############
# Nazwy tagow #
###############
variable "project" {
  description = "Name of the project"
  type        = string
  default     = "devops"
}

variable "environment" {
  description = "Name of the environment"
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: lab, dev, staging, prod."
  }
}

variable "owner" {
  description = "Person responsible for the infrastructure"
  type        = string
  default     = "KGruszczynski"
}
variable "ssh_public_key" {
  description = "Public SSH key for ec2"
  type        = string
}
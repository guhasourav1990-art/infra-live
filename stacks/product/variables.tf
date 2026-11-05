variable "name" {
  description = "Product name. Used in every resource name and as the product tag."
  type        = string
}

variable "environment" {
  description = "dev, stage or prod."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage or prod."
  }
}

variable "name_suffix" {
  description = "Short unique suffix for globally named resources (the bucket)."
  type        = string
}

variable "vpc_id" {
  description = "Network id, from the platform stack output network_id."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets, from the platform stack."
  type        = list(string)
}

variable "app_security_group_ids" {
  description = "Security groups of the application that may reach the database."
  type        = list(string)
  default     = []
}

variable "image_names" {
  description = "Container images this product publishes."
  type        = list(string)
}

variable "db_instance_class" {
  description = "Database size."
  type        = string
  default     = "db.t4g.micro"
}

variable "tags" {
  description = "Cost and ownership tags (team, cost-center)."
  type        = map(string)
  default     = {}
}

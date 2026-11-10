variable "name" {
  description = "Platform name prefix."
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

variable "private_subnet_ids" {
  description = "Private subnets of this environment's shared VPC. Output of the landing-zone platform stack."
  type        = list(string)
}

variable "kubernetes_version" {
  description = "Kubernetes minor version."
  type        = string
}

variable "node_min" {
  type    = number
  default = 2
}

variable "node_max" {
  type    = number
  default = 4
}

variable "node_desired" {
  type    = number
  default = 2
}

variable "image_repositories" {
  description = "Product => services. Each service gets an image repository <product>/<service> in this environment's registry. Products request theirs by pull request."
  type        = map(list(string))
  default     = {}
}

variable "secret_names" {
  description = "Secret containers to create. Values are written out of band."
  type        = list(string)
  default     = []
}

variable "pipeline_subjects" {
  description = "Exact CI identities allowed to assume the pipeline role."
  type        = list(string)
}

variable "tags" {
  description = "Cost and ownership tags."
  type        = map(string)
  default     = {}
}

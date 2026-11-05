variable "name" {
  description = "Platform name prefix."
  type        = string
}

variable "environment" {
  description = "dev, stage or prod."
  type        = string
}

variable "cidr" {
  description = "Address space for the environment network."
  type        = string
}

variable "zone_count" {
  description = "Zones to spread across."
  type        = number
  default     = 2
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

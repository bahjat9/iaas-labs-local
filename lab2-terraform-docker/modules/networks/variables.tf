variable "project" {
  description = "Prefix of the network names."
  type        = string
}

variable "frontend_subnet" {
  description = "CIDR of the frontend network."
  type        = string
}

variable "backend_subnet" {
  description = "CIDR of the backend (internal) network."
  type        = string
}

variable "labels" {
  description = "Labels applied to both networks (cloud tags)."
  type        = map(string)
  default     = {}
}

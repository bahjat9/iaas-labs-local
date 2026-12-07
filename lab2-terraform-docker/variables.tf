variable "project" {
  description = "Project name: prefix of every object and value of the label project=..."
  type        = string
  default     = "notes"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.project))
    error_message = "project must be 2-20 characters: lowercase letters, digits and '-', starting with a letter."
  }
}

variable "proxy_port" {
  description = "Port published on the docker host for the Nginx proxy."
  type        = number
  default     = 8080

  validation {
    condition     = var.proxy_port >= 1024 && var.proxy_port <= 65535
    error_message = "Use an unprivileged port (1024-65535)."
  }
}

variable "frontend_subnet" {
  description = "Subnet of the frontend (public-like) Docker network."
  type        = string
  default     = "172.30.1.0/24"

  validation {
    condition     = can(cidrhost(var.frontend_subnet, 0)) && startswith(var.frontend_subnet, "172.30.")
    error_message = "frontend_subnet must be a valid CIDR inside 172.30.0.0/16 (away from 172.17.0.0/16, 10.0.2.0/24 and 192.168.56.0/24)."
  }
}

variable "backend_subnet" {
  description = "Subnet of the backend (internal, no Internet) Docker network."
  type        = string
  default     = "172.30.2.0/24"

  validation {
    condition     = can(cidrhost(var.backend_subnet, 0)) && startswith(var.backend_subnet, "172.30.")
    error_message = "backend_subnet must be a valid CIDR inside 172.30.0.0/16."
  }
}

variable "docker_host" {
  description = "Docker endpoint used by the provider (unix socket on the VM, or ssh://user@host from the laptop)."
  type        = string
  default     = "unix:///var/run/docker.sock"

  validation {
    condition     = can(regex("^(unix|ssh|tcp)://", var.docker_host))
    error_message = "docker_host must start with unix://, ssh:// or tcp://."
  }
}

variable "host_ip" {
  description = "Host-only IP of dockerhost, only used to print the URL reachable from the laptop."
  type        = string
  default     = "192.168.56.20"

  validation {
    condition     = can(cidrhost("${var.host_ip}/32", 0))
    error_message = "host_ip must be an IPv4 address."
  }
}

variable "postgres_image" {
  description = "PostgreSQL image, with a pinned tag (never latest)."
  type        = string
  default     = "postgres:16-alpine"

  validation {
    condition     = strcontains(var.postgres_image, ":") && !endswith(var.postgres_image, ":latest")
    error_message = "Pin the image tag (for example postgres:16-alpine), never :latest."
  }
}

variable "nginx_image" {
  description = "Nginx image, with a pinned tag (never latest)."
  type        = string
  default     = "nginx:1.27-alpine"

  validation {
    condition     = strcontains(var.nginx_image, ":") && !endswith(var.nginx_image, ":latest")
    error_message = "Pin the image tag (for example nginx:1.27-alpine), never :latest."
  }
}

variable "db_name" {
  description = "PostgreSQL database name."
  type        = string
  default     = "notes"
}

variable "db_user" {
  description = "PostgreSQL user of the application."
  type        = string
  default     = "notes"
}

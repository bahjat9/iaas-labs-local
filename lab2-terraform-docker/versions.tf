terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  # unix:///var/run/docker.sock when Terraform runs on dockerhost,
  # ssh://ubuntu@192.168.56.20 when it runs on the laptop.
  host = var.docker_host
}

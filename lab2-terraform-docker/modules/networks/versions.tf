terraform {
  # A module must declare non-hashicorp providers, otherwise Terraform looks for hashicorp/docker.
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

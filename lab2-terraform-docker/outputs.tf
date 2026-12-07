output "url" {
  description = "URL of the application from the laptop (host-only network)."
  value       = "http://${var.host_ip}:${var.proxy_port}/"
}

output "url_local" {
  description = "URL of the application from dockerhost itself."
  value       = "http://localhost:${var.proxy_port}/"
}

output "networks" {
  description = "Docker networks created by the module."
  value = {
    frontend         = module.networks.frontend_name
    backend          = module.networks.backend_name
    backend_internal = module.networks.backend_internal
  }
}

output "containers" {
  description = "Names of the three containers."
  value       = [docker_container.proxy.name, docker_container.app.name, docker_container.db.name]
}

output "volume" {
  description = "Named volume holding the PostgreSQL data."
  value       = docker_volume.pgdata.name
}

output "db_password" {
  description = "Generated DB password. Hidden in the CLI only: it is still in clear text in terraform.tfstate."
  value       = random_password.db.result
  sensitive   = true
}

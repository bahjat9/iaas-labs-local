# Frontend: like a public subnet (the proxy publishes a port, containers can go out).
resource "docker_network" "frontend" {
  name   = "${var.project}-frontend"
  driver = "bridge"

  ipam_config {
    subnet = var.frontend_subnet
  }

  dynamic "labels" {
    for_each = merge(var.labels, { tier = "frontend" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# Backend: like a private subnet without NAT gateway (internal = true: no route outside).
resource "docker_network" "backend" {
  name     = "${var.project}-backend"
  driver   = "bridge"
  internal = true

  ipam_config {
    subnet = var.backend_subnet
  }

  dynamic "labels" {
    for_each = merge(var.labels, { tier = "backend" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

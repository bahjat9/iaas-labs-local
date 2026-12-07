locals {
  # Labels play the role of cloud tags: docker ps -a --filter label=project=notes
  labels = {
    project    = var.project
    managed_by = "terraform"
  }

  app_context = "${path.module}/../lab-ch4-docker/app"
  app_port    = 5000
}

# ---------------------------------------------------------------- networks
module "networks" {
  source = "./modules/networks"

  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
  labels          = local.labels
}

# ---------------------------------------------------------------- secret
resource "random_password" "db" {
  length  = 24
  special = false
}

# ---------------------------------------------------------------- storage
resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

# ---------------------------------------------------------------- images
resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_image" "app" {
  name         = "${var.project}-app:local"
  keep_locally = true

  build {
    context = local.app_context
    label   = local.labels
  }

  # Rebuild only when a file of the build context changes.
  triggers = {
    src_sha1 = sha1(join("", [for f in sort(fileset(local.app_context, "**")) : filesha1("${local.app_context}/${f}")]))
  }
}

# ---------------------------------------------------------------- containers
resource "docker_container" "db" {
  name    = "${var.project}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  # Backend only: internal network, no Internet, not reachable from the proxy.
  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }

  # memory_swap = memory: no extra swap. Without it Docker sets 2 x memory and Terraform sees drift.
  memory      = 512
  memory_swap = 512

  # Quick win: log rotation, so container logs cannot fill the VM disk.
  log_driver = "json-file"
  log_opts = {
    max-size = "10m"
    max-file = "3"
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "db" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "app" {
  name    = "${var.project}-app"
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "DB_HOST=db",
    "DB_NAME=${var.db_name}",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${random_password.db.result}",
    "PORT=${local.app_port}",
  ]

  # Frontend: reached by the proxy under the name "app". Backend: reaches "db".
  networks_advanced {
    name    = module.networks.frontend_name
    aliases = ["app"]
  }

  networks_advanced {
    name = module.networks.backend_name
  }

  # Quick win: Docker marks the app unhealthy if /healthz fails (no curl in python:slim).
  healthcheck {
    test     = ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:${local.app_port}/healthz', timeout=3)"]
    interval = "15s"
    timeout  = "5s"
    retries  = 3
  }

  # memory_swap = memory: no extra swap. Without it Docker sets 2 x memory and Terraform sees drift.
  memory      = 256
  memory_swap = 256

  # Quick win: log rotation, so container logs cannot fill the VM disk.
  log_driver = "json-file"
  log_opts = {
    max-size = "10m"
    max-file = "3"
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "app" })
    content {
      label = labels.key
      value = labels.value
    }
  }

  # Hidden dependency: the app needs the database to be started first.
  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${var.project}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  # The only published port (like a public IP + a security group rule).
  ports {
    internal = 80
    external = var.proxy_port
  }

  networks_advanced {
    name = module.networks.frontend_name
  }

  # Quick win: checks the whole chain proxy -> app -> db.
  healthcheck {
    test     = ["CMD-SHELL", "wget -q -O /dev/null http://127.0.0.1/healthz || exit 1"]
    interval = "15s"
    timeout  = "5s"
    retries  = 3
  }

  # Nginx configuration rendered by Terraform and copied into the container.
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_name = "app"
      app_port = local.app_port
    })
  }

  # memory_swap = memory: no extra swap. Without it Docker sets 2 x memory and Terraform sees drift.
  memory      = 128
  memory_swap = 128

  # Quick win: log rotation, so container logs cannot fill the VM disk.
  log_driver = "json-file"
  log_opts = {
    max-size = "10m"
    max-file = "3"
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "proxy" })
    content {
      label = labels.key
      value = labels.value
    }
  }

  # Nginx resolves "app" at start: the app container must exist first.
  depends_on = [docker_container.app]
}

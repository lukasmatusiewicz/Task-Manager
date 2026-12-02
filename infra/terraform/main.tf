locals {
  repo_root = replace(abspath("${path.module}/../.."), "\\", "/")
}

resource "docker_network" "taskmanager" {
  name = "taskmanager-tf-net"
}

resource "docker_volume" "postgres_data" {
  name = "taskmanager-tf-postgres-data"
}

resource "docker_volume" "grafana_data" {
  name = "taskmanager-tf-grafana-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "prometheus" {
  name         = "prom/prometheus:v2.55.1"
  keep_locally = true
}

resource "docker_image" "grafana" {
  name         = "grafana/grafana:11.3.0"
  keep_locally = true
}

resource "docker_image" "app" {
  name = "taskmanager-app:terraform"

  build {
    context    = local.repo_root
    dockerfile = "${local.repo_root}/Dockerfile"
    builder    = "default"
  }

  triggers = {
    dockerfile_sha1 = filesha1("${local.repo_root}/Dockerfile")
  }
}

resource "docker_container" "db" {
  name         = "taskmanager-db"
  image        = docker_image.postgres.image_id
  wait         = true
  wait_timeout = 60

  env = [
    "POSTGRES_DB=taskmanager",
    "POSTGRES_USER=postgres",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  ports {
    internal = 5432
    external = var.db_external_port
  }

  volumes {
    volume_name    = docker_volume.postgres_data.name
    container_path = "/var/lib/postgresql/data"
  }

  networks_advanced {
    name    = docker_network.taskmanager.name
    aliases = ["db"]
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U postgres"]
    interval = "5s"
    timeout  = "5s"
    retries  = 5
  }
}

resource "docker_container" "app" {
  name         = "taskmanager-app"
  image        = docker_image.app.image_id
  wait         = true
  wait_timeout = 90
  depends_on   = [docker_container.db]

  env = [
    "SPRING_DATASOURCE_URL=jdbc:postgresql://db:5432/taskmanager",
    "SPRING_DATASOURCE_USERNAME=postgres",
    "SPRING_DATASOURCE_PASSWORD=${var.db_password}",
    "SPRING_PROFILES_ACTIVE=docker",
  ]

  ports {
    internal = 8080
    external = 8080
  }

  networks_advanced {
    name    = docker_network.taskmanager.name
    aliases = ["app"]
  }

  healthcheck {
    test         = ["CMD-SHELL", "wget -q --spider http://localhost:8080/actuator/health || exit 1"]
    interval     = "10s"
    timeout      = "5s"
    start_period = "10s"
    retries      = 6
  }
}

resource "docker_container" "prometheus" {
  name       = "taskmanager-prometheus"
  image      = docker_image.prometheus.image_id
  depends_on = [docker_container.app]

  ports {
    internal = 9090
    external = 9090
  }

  volumes {
    host_path      = "${local.repo_root}/monitoring/prometheus.yml"
    container_path = "/etc/prometheus/prometheus.yml"
    read_only      = true
  }

  networks_advanced {
    name    = docker_network.taskmanager.name
    aliases = ["prometheus"]
  }
}

resource "docker_container" "grafana" {
  name       = "taskmanager-grafana"
  image      = docker_image.grafana.image_id
  depends_on = [docker_container.prometheus]

  env = [
    "GF_SECURITY_ADMIN_USER=${var.grafana_admin_user}",
    "GF_SECURITY_ADMIN_PASSWORD=${var.grafana_admin_password}",
  ]

  ports {
    internal = 3000
    external = 3000
  }

  volumes {
    host_path      = "${local.repo_root}/monitoring/grafana/provisioning"
    container_path = "/etc/grafana/provisioning"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.grafana_data.name
    container_path = "/var/lib/grafana"
  }

  networks_advanced {
    name    = docker_network.taskmanager.name
    aliases = ["grafana"]
  }
}

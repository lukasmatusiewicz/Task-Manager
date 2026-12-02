mock_provider "docker" {}

run "verify_default_docker_stack_plan" {
  command = plan

  assert {
    condition = anytrue([
      for p in docker_container.db.ports : p.internal == 5432 && p.external == 5433
    ])
    error_message = "db container must expose internal port 5432 on default external port 5433."
  }

  assert {
    condition     = contains(nonsensitive(docker_container.db.env), "POSTGRES_DB=taskmanager")
    error_message = "db container must configure POSTGRES_DB=taskmanager."
  }

  assert {
    condition = anytrue([
      for p in docker_container.app.ports : p.internal == 8080 && p.external == 8080
    ])
    error_message = "app container must expose port 8080."
  }

  assert {
    condition     = contains(nonsensitive(docker_container.app.env), "SPRING_PROFILES_ACTIVE=docker")
    error_message = "app container must set SPRING_PROFILES_ACTIVE=docker."
  }

  assert {
    condition = anytrue([
      for hc in docker_container.app.healthcheck : anytrue([
        for cmd in hc.test : strcontains(cmd, "wget") && strcontains(cmd, "/actuator/health")
      ])
    ])
    error_message = "app container healthcheck must probe /actuator/health via wget."
  }

  assert {
    condition = anytrue([
      for v in docker_container.prometheus.volumes :
      endswith(coalesce(v.host_path, ""), "/monitoring/prometheus.yml") && v.read_only == true
    ])
    error_message = "prometheus container must mount monitoring/prometheus.yml read-only."
  }

  assert {
    condition = anytrue([
      for v in docker_container.grafana.volumes :
      endswith(coalesce(v.host_path, ""), "/monitoring/grafana/provisioning") && v.read_only == true
    ])
    error_message = "grafana container must mount monitoring/grafana/provisioning read-only."
  }
}

run "verify_db_external_port_override" {
  command = plan

  variables {
    db_external_port = 5434
  }

  assert {
    condition = anytrue([
      for p in docker_container.db.ports : p.internal == 5432 && p.external == 5434
    ])
    error_message = "Overriding db_external_port to 5434 must update db container external port to 5434."
  }
}

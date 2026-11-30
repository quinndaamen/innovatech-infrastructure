# Logging, monitoring and alerting for the platform and the portal.
#
# Flow:  pod stdout -> GKE logging agent -> Cloud Logging (aggregation)
#        -> log-based metrics (parsing of the JSON log lines) -> dashboard + alert policies

variable "alert_email" {
  type        = string
  description = "Email address that receives monitoring alerts"
}

resource "google_monitoring_notification_channel" "email" {
  display_name = "Innovatech alerts"
  type         = "email"
  labels       = { email_address = var.alert_email }
}

# ---------------------------------------------------------------- log-based metrics (log parsing)

# Every JSON event of the portal API and the worker, counted per event name.
resource "google_logging_metric" "portal_events" {
  name   = "portal_events"
  filter = <<-EOT
    resource.type="k8s_container"
    resource.labels.namespace_name="portal"
    jsonPayload.event:*
  EOT
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    labels {
      key         = "event"
      value_type  = "STRING"
      description = "event name from the JSON log line"
    }
  }
  label_extractors = { "event" = "EXTRACT(jsonPayload.event)" }
}

# Failed onboarding / offboarding jobs.
resource "google_logging_metric" "worker_errors" {
  name   = "worker_errors"
  filter = <<-EOT
    resource.type="k8s_container"
    resource.labels.namespace_name="portal"
    resource.labels.container_name="worker"
    jsonPayload.event=("job_failed" OR "loop_error")
  EOT
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

# Time it takes to hand out a desktop (the worker logs the number of seconds).
resource "google_logging_metric" "provisioning_seconds" {
  name   = "desktop_provisioning_seconds"
  filter = <<-EOT
    resource.type="k8s_container"
    resource.labels.namespace_name="portal"
    jsonPayload.event="employee_provisioned"
  EOT
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "DISTRIBUTION"
    unit        = "s"
  }
  value_extractor = "EXTRACT(jsonPayload.seconds)"
  bucket_options {
    exponential_buckets {
      num_finite_buckets = 16
      growth_factor      = 1.5
      scale              = 10
    }
  }
}

# Failed logins in Keycloak (text log lines, parsed with a regex).
resource "google_logging_metric" "keycloak_login_errors" {
  name   = "keycloak_login_errors"
  filter = <<-EOT
    resource.type="k8s_container"
    resource.labels.namespace_name="keycloak"
    textPayload=~"LOGIN_ERROR"
  EOT
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

# Requests refused by the oauth2-proxy sidecars (wrong group, wrong owner).
resource "google_logging_metric" "auth_denied" {
  name   = "auth_denied"
  filter = <<-EOT
    resource.type="k8s_container"
    resource.labels.namespace_name=("desktops" OR "portal")
    resource.labels.container_name="oauth2-proxy"
    textPayload=~"(?i)unauthorized|permission denied|not authorized"
  EOT
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

# ---------------------------------------------------------------- dashboard

locals {
  sd = { plot = "LINE", legend = null, period = "300s", reducer = "REDUCE_NONE", group = [] }

  charts = [
    {
      title = "CPU used (cores) per namespace"
      series = [merge(local.sd, {
        filter = "metric.type=\"kubernetes.io/container/cpu/core_usage_time\" resource.type=\"k8s_container\""
        aligner = "ALIGN_RATE", reducer = "REDUCE_SUM", group = ["resource.label.namespace_name"]
      })]
    },
    {
      title = "Memory used per namespace"
      series = [merge(local.sd, {
        filter = "metric.type=\"kubernetes.io/container/memory/used_bytes\" resource.type=\"k8s_container\""
        aligner = "ALIGN_MEAN", reducer = "REDUCE_SUM", group = ["resource.label.namespace_name"]
      })]
    },
    {
      title = "Node CPU utilization (portal and desktop pool)"
      series = [merge(local.sd, {
        filter = "metric.type=\"kubernetes.io/node/cpu/allocatable_utilization\" resource.type=\"k8s_node\""
        aligner = "ALIGN_MEAN"
      })]
    },
    {
      title = "Container restarts per namespace"
      series = [merge(local.sd, {
        filter = "metric.type=\"kubernetes.io/container/restart_count\" resource.type=\"k8s_container\""
        aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM", group = ["resource.label.namespace_name"]
      })]
    },
    {
      title = "Portal events per hour (created, provisioned, offboarded, denied)"
      series = [merge(local.sd, {
        filter = "metric.type=\"logging.googleapis.com/user/portal_events\""
        aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM", group = ["metric.label.event"], period = "3600s", plot = "STACKED_BAR"
      })]
    },
    {
      title = "Desktop provisioning time (seconds, p50 and p95)"
      series = [
        merge(local.sd, {
          filter = "metric.type=\"logging.googleapis.com/user/desktop_provisioning_seconds\""
          aligner = "ALIGN_PERCENTILE_50", period = "900s", legend = "p50"
        }),
        merge(local.sd, {
          filter = "metric.type=\"logging.googleapis.com/user/desktop_provisioning_seconds\""
          aligner = "ALIGN_PERCENTILE_95", period = "900s", legend = "p95"
        }),
      ]
    },
    {
      title = "Problems: worker failures, failed logins, refused requests"
      series = [
        merge(local.sd, { filter = "metric.type=\"logging.googleapis.com/user/worker_errors\"", aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM", legend = "worker failures", plot = "STACKED_BAR" }),
        merge(local.sd, { filter = "metric.type=\"logging.googleapis.com/user/keycloak_login_errors\"", aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM", legend = "failed logins", plot = "STACKED_BAR" }),
        merge(local.sd, { filter = "metric.type=\"logging.googleapis.com/user/auth_denied\"", aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM", legend = "refused by proxy", plot = "STACKED_BAR" }),
      ]
    },
    {
      title = "Load balancer requests per second by response class"
      series = [merge(local.sd, {
        filter = "metric.type=\"loadbalancing.googleapis.com/https/request_count\" resource.type=\"https_lb_rule\""
        aligner = "ALIGN_RATE", reducer = "REDUCE_SUM", group = ["metric.label.response_code_class"]
      })]
    },
    {
      title = "Cloud SQL CPU utilization"
      series = [merge(local.sd, {
        filter = "metric.type=\"cloudsql.googleapis.com/database/cpu/utilization\" resource.type=\"cloudsql_database\""
        aligner = "ALIGN_MEAN"
      })]
    },
    {
      title = "Cloud SQL connections"
      series = [merge(local.sd, {
        filter = "metric.type=\"cloudsql.googleapis.com/database/postgresql/num_backends\" resource.type=\"cloudsql_database\""
        aligner = "ALIGN_MEAN", reducer = "REDUCE_SUM"
      })]
    },
  ]
}

resource "google_monitoring_dashboard" "innovatech" {
  dashboard_json = jsonencode({
    displayName = "Innovatech platform and portal"
    mosaicLayout = {
      columns = 48
      tiles = [for i, c in local.charts : {
        xPos   = (i % 2) * 24
        yPos   = floor(i / 2) * 16
        width  = 24
        height = 16
        widget = {
          title = c.title
          xyChart = {
            dataSets = [for s in c.series : {
              plotType       = s.plot
              legendTemplate = s.legend
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = s.filter
                  aggregation = {
                    alignmentPeriod    = s.period
                    perSeriesAligner   = s.aligner
                    crossSeriesReducer = s.reducer
                    groupByFields      = s.group
                  }
                }
              }
            }]
            yAxis = { scale = "LINEAR" }
          }
        }
      }]
    }
  })
}

output "dashboard_url" {
  value = "https://console.cloud.google.com/monitoring/dashboards/builder/${element(split("/", google_monitoring_dashboard.innovatech.id), 3)}?project=${var.project_id}"
}

# ---------------------------------------------------------------- alerts

locals {
  ad = { duration = "0s", period = "300s", reducer = "REDUCE_NONE", group = [] }

  alerts = {
    pod_restarts = merge(local.ad, {
      name = "container restarting", threshold = 3, aligner = "ALIGN_DELTA", period = "600s", reducer = "REDUCE_SUM"
      group  = ["resource.label.namespace_name"]
      filter = "metric.type=\"kubernetes.io/container/restart_count\" resource.type=\"k8s_container\""
      doc    = "A container restarted more than 3 times in 10 minutes. Run `kubectl get pods -A` and `kubectl logs <pod> --previous`."
    })
    node_cpu = merge(local.ad, {
      name = "node CPU above 85%", threshold = 0.85, aligner = "ALIGN_MEAN", duration = "600s"
      filter = "metric.type=\"kubernetes.io/node/cpu/allocatable_utilization\" resource.type=\"k8s_node\""
      doc    = "A node is nearly full. The desktop pool scales up to 3 nodes; check `kubectl get nodes` and pending pods."
    })
    node_memory = merge(local.ad, {
      name = "node memory above 85%", threshold = 0.85, aligner = "ALIGN_MEAN", duration = "600s"
      filter = "metric.type=\"kubernetes.io/node/memory/allocatable_utilization\" resource.type=\"k8s_node\" metric.label.memory_type=\"non-evictable\""
      doc    = "A node is running out of memory. Check which desktops use the most: `kubectl top pods -n desktops`."
    })
    worker_failures = merge(local.ad, {
      name = "onboarding or offboarding job failed", threshold = 0, aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM"
      filter = "resource.type=\"k8s_container\" metric.type=\"logging.googleapis.com/user/worker_errors\""
      doc    = "The worker marked an employee as failed. See the audit_log table and `kubectl -n portal logs deploy/worker`."
    })
    login_errors = merge(local.ad, {
      name = "many failed logins", threshold = 10, aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM"
      filter = "resource.type=\"k8s_container\" metric.type=\"logging.googleapis.com/user/keycloak_login_errors\""
      doc    = "More than 10 failed Keycloak logins in 5 minutes: wrong passwords or a brute-force attempt. Check Keycloak events."
    })
    lb_errors = merge(local.ad, {
      name = "load balancer 5xx errors", threshold = 10, aligner = "ALIGN_DELTA", reducer = "REDUCE_SUM"
      filter = "metric.type=\"loadbalancing.googleapis.com/https/request_count\" resource.type=\"https_lb_rule\" metric.label.response_code_class=\"500\""
      doc    = "Users get server errors. Check backend health: `gcloud compute backend-services get-health`."
    })
    sql_cpu = merge(local.ad, {
      name = "Cloud SQL CPU above 80%", threshold = 0.8, aligner = "ALIGN_MEAN", duration = "600s"
      filter = "metric.type=\"cloudsql.googleapis.com/database/cpu/utilization\" resource.type=\"cloudsql_database\""
      doc    = "The database is under load (db-f1-micro is small). Consider a bigger tier."
    })
  }
}

resource "google_monitoring_alert_policy" "alerts" {
  for_each     = local.alerts
  display_name = "Innovatech: ${each.value.name}"
  combiner     = "OR"

  notification_channels = [google_monitoring_notification_channel.email.id]

  documentation {
    content   = each.value.doc
    mime_type = "text/markdown"
  }

  conditions {
    display_name = each.value.name
    condition_threshold {
      filter          = each.value.filter
      comparison      = "COMPARISON_GT"
      threshold_value = each.value.threshold
      duration        = each.value.duration
      aggregations {
        alignment_period     = each.value.period
        per_series_aligner   = each.value.aligner
        cross_series_reducer = each.value.reducer
        group_by_fields      = each.value.group
      }
    }
  }

  alert_strategy {
    auto_close = "1800s"
  }

  # alerts on log-based metrics need those metrics to exist first
  depends_on = [
    google_logging_metric.worker_errors,
    google_logging_metric.keycloak_login_errors,
  ]
}
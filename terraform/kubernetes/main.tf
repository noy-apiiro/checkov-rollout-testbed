resource "kubernetes_pod" "privileged" {
  metadata {
    name = "privileged-pod"
  }

  spec {
    container {
      name  = "app"
      image = "nginx:latest"

      security_context {
        privileged                 = true
        allow_privilege_escalation = true
        run_as_user                = 0
        run_as_non_root            = false
        read_only_root_filesystem  = false
      }

      port {
        container_port = 80
      }
    }

    host_network = true
    host_pid     = true
    host_ipc     = true

    automount_service_account_token = true
  }
}

resource "kubernetes_deployment" "no_limits" {
  metadata {
    name = "no-limits-app"
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "no-limits"
      }
    }
    template {
      metadata {
        labels = {
          app = "no-limits"
        }
      }
      spec {
        container {
          name  = "app"
          image = "redis:latest"
        }
      }
    }
  }
}

resource "kubernetes_cluster_role_binding" "cluster_admin" {
  metadata {
    name = "default-cluster-admin"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "default"
    namespace = "default"
  }
}

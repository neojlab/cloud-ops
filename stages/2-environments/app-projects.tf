# Per-app projects. Stage 2 only creates the project, enables its APIs and grants project-scoped
# roles to the app's deployer GROUP. Everything inside the project is owned by the app's own repo.
# App names, groups and project IDs come from tfvars (git-ignored), never from committed code.
# IAM is ADDITIVE ONLY (google_project_iam_member), to groups only; no service accounts are created.

locals {
  # Project ID = <prefix>-<app>-<env><suffix>. Key: app name.
  app_project_ids = {
    for app, cfg in var.app_projects : app => "${var.prefix}-${app}-${cfg.env}${var.project_id_suffix}"
  }

  # logging/monitoring are always enabled, plus the app's own list. Key: "<app>/<service>"
  app_services = merge([
    for app, cfg in var.app_projects : {
      for service in toset(concat(["logging.googleapis.com", "monitoring.googleapis.com"], cfg.services)) :
      "${app}/${service}" => { app = app, service = service }
    }
  ]...)

  # deployer group roles on its own project. Key: "<app>/<role>"
  app_deployer_roles = merge([
    for app, cfg in var.app_projects : {
      for role in toset(cfg.deployer_roles) : "${app}/${role}" => { app = app, role = role }
    }
  ]...)
}

resource "google_project" "app" {
  for_each            = var.app_projects
  name                = local.app_project_ids[each.key]
  project_id          = local.app_project_ids[each.key]
  folder_id           = google_folder.env[each.value.env].folder_id
  billing_account     = var.billing_account
  auto_create_network = false
  deletion_policy     = "PREVENT"

  lifecycle {
    precondition {
      condition     = length(local.app_project_ids[each.key]) <= 30
      error_message = "Project ID \"${local.app_project_ids[each.key]}\" is longer than 30 characters; shorten the app name, prefix or project_id_suffix."
    }
  }
}

resource "google_project_service" "app" {
  for_each                   = local.app_services
  project                    = google_project.app[each.value.app].project_id
  service                    = each.value.service
  disable_on_destroy         = false
  disable_dependent_services = false
}

# The app's deployer group changes non-prod infrastructure inside its own project directly (no PR).
resource "google_project_iam_member" "app_deployer" {
  for_each = local.app_deployer_roles
  project  = google_project.app[each.value.app].project_id
  role     = each.value.role
  member   = "group:${var.app_projects[each.value.app].deployer_group}"
}

# Same cleanup as owner-cleanup.tf: drop the creator's automatic roles/owner (iac-org-apply).
resource "google_project_iam_member_remove" "app_iac_org_apply_owner" {
  for_each = var.app_projects

  project = google_project.app[each.key].project_id
  role    = "roles/owner"
  member  = "serviceAccount:${var.iac_org_apply_sa}"
}

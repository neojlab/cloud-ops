output "folder_ids" {
  description = "Numeric folder IDs keyed by env (prod, nonprod)."
  value       = { for env, f in google_folder.env : env => f.folder_id }
}

output "project_ids" {
  description = "Project IDs keyed by env (prod, nonprod)."
  value       = { for env, p in google_project.env : env => p.project_id }
}

output "app_project_ids" {
  description = "App project IDs keyed by app name."
  value       = { for app, p in google_project.app : app => p.project_id }
}

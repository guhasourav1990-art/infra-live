output "cluster_name" {
  description = "The hub cluster. Install the hub ArgoCD here (see the argocd-platform repository)."
  value       = module.cluster.cluster_name
}

output "cluster_endpoint" {
  value = module.cluster.cluster_endpoint
}

output "repository_urls" {
  description = "Product => service => repository url in this environment's registry."
  value       = { for product, m in module.registry : product => m.repository_urls }
}

output "secret_ids" {
  value = module.secrets.secret_ids
}

output "pipeline_role" {
  value = module.pipeline_identity.role_id
}

output "network_id" {
  value = module.network.network_id
}

output "cluster_name" {
  value = module.cluster.cluster_name
}

output "secret_ids" {
  value = module.secrets.secret_ids
}

output "pipeline_role" {
  value = module.pipeline_identity.role_id
}

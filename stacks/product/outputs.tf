output "image_repository_urls" {
  value = module.registry.repository_urls
}

output "bucket_name" {
  value = module.storage.bucket_name
}

output "queue_url" {
  value = module.queue.queue_url
}

output "dead_letter_queue_arn" {
  value = module.queue.dead_letter_queue_arn
}

output "database_endpoint" {
  value = module.database.endpoint
}

output "database_secret_arn" {
  value = module.database.master_secret_arn
}

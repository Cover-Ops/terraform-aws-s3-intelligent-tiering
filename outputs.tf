output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "lifecycle_preview" {
  description = "The lifecycle rules the kit writes with replace_lifecycle_rules = true. Compare with the buckets' current rules first."
  value       = local.preview
}

output "managed_buckets" {
  description = "Buckets whose lifecycle rules the kit manages (empty while replace_lifecycle_rules = false)."
  value       = keys(aws_s3_bucket_lifecycle_configuration.this)
}

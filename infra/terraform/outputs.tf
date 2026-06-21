# ------------------------------------------------------------------------------
# Outputs
# ------------------------------------------------------------------------------

output "site_bucket" {
  description = "S3 bucket holding the static frontend. Upload your built site here."
  value       = aws_s3_bucket.site.bucket
}

output "cloudfront_domain" {
  description = "Public URL of the site (until smosint.com is wired up)."
  value       = aws_cloudfront_distribution.site.domain_name
}

output "api_alb_dns" {
  description = "DNS name of the API load balancer."
  value       = aws_lb.api.dns_name
}

output "artifacts_bucket" {
  description = "S3 bucket where ZIP archives are stored."
  value       = aws_s3_bucket.artifacts.bucket
}

output "jobs_queue_url" {
  description = "SQS queue URL the API writes to and workers read from."
  value       = aws_sqs_queue.jobs.url
}

output "jobs_table" {
  description = "DynamoDB table for job state."
  value       = aws_dynamodb_table.jobs.name
}

output "ecr_api_repo" {
  description = "Push the API image here."
  value       = aws_ecr_repository.api.repository_url
}

output "ecr_worker_repo" {
  description = "Push the worker image here."
  value       = aws_ecr_repository.worker.repository_url
}

output "arn" {
  value       = module.acm.arn
  description = "ARN of the issued ACM certificate."
}

output "validation_record_fqdns" {
  value       = module.acm.validation_record_fqdns
  description = "FQDNs of the DNS validation records created in Route 53."
}

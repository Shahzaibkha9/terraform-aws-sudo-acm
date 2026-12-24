variable "domain_name" {
  type        = string
  description = "Primary domain name for the ACM certificate. A public Route 53 hosted zone for this domain must already exist in the account the aws.route53 provider targets."
}

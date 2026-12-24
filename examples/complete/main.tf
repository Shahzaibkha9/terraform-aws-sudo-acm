module "acm" {
  source = "../../"

  providers = {
    aws.route53 = aws.dns
  }

  domain_name = var.domain_name

  subject_alternative_names = [
    "api.${var.domain_name}",
    "admin.${var.domain_name}",
  ]

  # Validation runs in a different account that hosts the Route 53 zone.
  zone_name = var.zone_name

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}

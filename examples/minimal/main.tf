module "acm" {
  source = "../../"

  providers = {
    aws.route53 = aws
  }

  domain_name = var.domain_name
}

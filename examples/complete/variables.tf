variable "domain_name" {
  type        = string
  description = "Primary domain name for the certificate."
}

variable "zone_name" {
  type        = string
  description = "Route 53 hosted zone name for DNS validation. Set when the hosted zone lives under a parent domain, for example domain_name = \"app.example.com\" and zone_name = \"example.com\"."
}

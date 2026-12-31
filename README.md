# terraform-aws-sudo-acm

[![CI](https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/actions/workflows/main.yml/badge.svg)](https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/actions/workflows/main.yml)
[![Terraform](https://img.shields.io/badge/terraform-%3E%3D%201.3.0-blue)](https://developer.hashicorp.com/terraform/downloads)
[![AWS Provider](https://img.shields.io/badge/aws-%3E%3D%206.0.0-orange)](https://registry.terraform.io/providers/hashicorp/aws/latest)
[![License](https://img.shields.io/badge/license-Apache%202.0-green)](./LICENSE)

<img width="600" alt="SUDO x AWS" src="https://github.com/user-attachments/assets/f7044ff9-afce-4811-91c6-2f3c95635abb" />

A Terraform module for AWS Certificate Manager (ACM) public certificates with DNS validation via Route 53. Issues one certificate per module call, creates the CNAME validation records in the target hosted zone, and waits for issuance before returning so downstream resources can safely reference the certificate ARN.

## Default behaviour

- `validation_method = "DNS"` - hard-coded. Email validation is not supported.
- `lifecycle { create_before_destroy = true }` on the certificate so renewals do not break in-flight listeners or distributions.
- The module waits for `aws_acm_certificate_validation` to complete before returning. The `arn` output is ready to attach to an ALB listener, CloudFront distribution, or API Gateway custom domain.
- `subject_alternative_names` are optional. Each SAN gets its own validation record.
- `zone_name` defaults to `domain_name`. Set it when the certificate domain is a subdomain of the hosted zone (e.g. `api.example.com` validated against the `example.com` zone).

## Prerequisites

### Required provider aliases

This module needs **two provider configurations**: `aws` (for the certificate) and `aws.route53` (for the validation records). They may point at the same account or at different accounts if the hosted zone lives elsewhere.

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "route53"
  region = "us-east-1"
  # Optionally: assume_role { role_arn = "arn:aws:iam::<zone-account>:role/..." }
}

module "cert" {
  source = "sudo-terraform-aws-modules/sudo-acm/aws"

  providers = {
    aws         = aws
    aws.route53 = aws.route53
  }

  domain_name = "api.example.com"
  zone_name   = "example.com"
}
```

### Caller IAM permissions

- `acm:RequestCertificate`, `acm:DescribeCertificate`, `acm:AddTagsToCertificate`, `acm:DeleteCertificate` on the ACM-provider account.
- `route53:GetHostedZone`, `route53:ChangeResourceRecordSets`, `route53:ListResourceRecordSets` on the `aws.route53` provider for the hosted zone.

### Immutable settings

Changing any of these after the first apply forces the certificate to be replaced:

- `domain_name`
- `subject_alternative_names`

`create_before_destroy` avoids downtime during replacement, but a replaced certificate gets a new ARN - update downstream resources accordingly.

### Costs

Public ACM certificates are free. Route 53 charges per hosted zone and per DNS query, which are not incurred by this module beyond the small set of validation records. See [ACM pricing](https://aws.amazon.com/certificate-manager/pricing/).

### Region

If the certificate is for CloudFront, it **must** be issued in `us-east-1`. Target the `aws` provider at `us-east-1` in that case. The `aws.route53` provider can be any region.

## Usage

### Minimal - certificate and hosted zone in the same account

```hcl
module "cert" {
  source = "sudo-terraform-aws-modules/sudo-acm/aws"

  providers = {
    aws         = aws
    aws.route53 = aws.route53
  }

  domain_name = "example.com"
}
```

### Complete - certificate for a subdomain with SANs and a cross-account Route 53 zone

See [`examples/complete`](./examples/complete) for a runnable version.

```hcl
module "cert" {
  source = "sudo-terraform-aws-modules/sudo-acm/aws"

  providers = {
    aws         = aws              # us-east-1 for CloudFront
    aws.route53 = aws.route53_prod # points at the account that owns example.com
  }

  domain_name = "api.example.com"
  zone_name   = "example.com"

  subject_alternative_names = [
    "admin.example.com",
    "*.api.example.com",
  ]

  tags = {
    Environment = "prod"
    Team        = "platform"
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0 |
| <a name="provider_aws.route53"></a> [aws.route53](#provider\_aws.route53) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_acm_certificate.acm_cert](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.acm_cert_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_route53_record.route53_acm_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.route53_acm_validation_zone](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | Primary domain name for the ACM certificate. | `string` | n/a | yes |
| <a name="input_subject_alternative_names"></a> [subject\_alternative\_names](#input\_subject\_alternative\_names) | (Optional) Additional domain names to include in the certificate. | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) Map of tags to apply to all resources. | `map(string)` | `{}` | no |
| <a name="input_zone_name"></a> [zone\_name](#input\_zone\_name) | (Optional) Route53 hosted zone name for DNS validation. Defaults to domain\_name. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the ACM certificate. |
| <a name="output_domain_name"></a> [domain\_name](#output\_domain\_name) | Primary domain name of the ACM certificate. |
| <a name="output_status"></a> [status](#output\_status) | Status of the ACM certificate (PENDING\_VALIDATION, ISSUED, etc.). |
| <a name="output_validation_record_fqdns"></a> [validation\_record\_fqdns](#output\_validation\_record\_fqdns) | FQDNs of the DNS validation records created in Route53. |
<!-- END_TF_DOCS -->

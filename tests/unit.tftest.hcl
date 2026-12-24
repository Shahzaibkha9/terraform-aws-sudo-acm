# Unit tests run against mock providers, so they need no AWS credentials.
# The module uses a computed domain_validation_options attribute as for_each keys,
# which is unknown at plan time. The override_resource block below seeds the value so
# the plan can expand the Route 53 validation records statically.

mock_provider "aws" {
  alias = "route53"

  override_data {
    target = data.aws_route53_zone.route53_acm_validation_zone
    values = {
      zone_id = "Z1D633PJN98FT9"
      name    = "example.com"
    }
  }
}

mock_provider "aws" {
  override_resource {
    target          = aws_acm_certificate.acm_cert
    override_during = plan
    values = {
      arn    = "arn:aws:acm:eu-west-1:123456789012:certificate/test"
      status = "ISSUED"
      domain_validation_options = [
        {
          domain_name           = "example.com"
          resource_record_name  = "_validation.example.com."
          resource_record_type  = "CNAME"
          resource_record_value = "_validation.acm-validations.aws."
        }
      ]
    }
  }
}

run "defaults" {
  command = plan

  variables {
    domain_name = "example.com"
  }

  assert {
    condition     = aws_acm_certificate.acm_cert.validation_method == "DNS"
    error_message = "Validation method must default to DNS."
  }

  assert {
    condition     = aws_acm_certificate.acm_cert.domain_name == "example.com"
    error_message = "Primary domain name must match the input."
  }
}

run "with_subject_alternative_names" {
  command = plan

  variables {
    domain_name               = "example.com"
    subject_alternative_names = ["api.example.com", "admin.example.com"]
  }

  assert {
    condition     = length(aws_acm_certificate.acm_cert.subject_alternative_names) == 2
    error_message = "subject_alternative_names must flow through to the certificate."
  }
}

run "zone_name_overrides_default" {
  command = plan

  variables {
    domain_name = "app.example.com"
    zone_name   = "example.com"
  }

  assert {
    condition     = local.zone_name == "example.com"
    error_message = "zone_name must drive the hosted zone lookup when set."
  }
}

run "zone_name_defaults_to_domain_name" {
  command = plan

  variables {
    domain_name = "example.com"
  }

  assert {
    condition     = local.zone_name == "example.com"
    error_message = "zone_name must default to domain_name when unset."
  }
}

run "tags_propagate" {
  command = plan

  variables {
    domain_name = "example.com"
    tags = {
      Environment = "test"
    }
  }

  assert {
    condition     = aws_acm_certificate.acm_cert.tags["Environment"] == "test"
    error_message = "Tags must propagate to the ACM certificate."
  }
}

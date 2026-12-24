# Changelog

All notable changes to this module are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the module uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [2.0.0] - 2026-12-24

### Added

- `tags` variable propagated to all resources
- `zone_name` variable so DNS validation can target a Route 53 hosted zone with a different name than the certificate domain
- `subject_alternative_names` variable (replaces the previous `alternate_names` input)
- `arn`, `domain_name`, `status` and `validation_record_fqdns` outputs
- Examples, unit tests and CI from the SUDO module template

### Changed

- **Breaking:** requires Terraform >= 1.3.0 and AWS provider >= 6.0.0
- **Breaking:** the Route 53 provider alias is now mandatory (`configuration_aliases = [aws.route53]`); the caller must supply it

### Fixed

- Broken `aws_route53_record` reference that prevented `terraform apply` on first create
- Resource naming aligned with the SUDO module template

### Removed

- Committed `.terraform.lock.hcl` (reusable modules must not pin provider builds)

[Unreleased]: https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/compare/v2.0.0...HEAD
[2.0.0]: https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/releases/tag/v2.0.0

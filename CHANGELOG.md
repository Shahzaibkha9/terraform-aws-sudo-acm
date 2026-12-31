# Changelog

All notable changes to this module are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the module uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-31

### Added

- `tags` variable propagated to the ACM certificate
- `domain_name`, `status` and `validation_record_fqdns` outputs
- Examples, unit tests and CI from the SUDO module template

### Changed

- **Breaking:** requires Terraform `>= 1.3.0` and AWS provider `>= 6.0.0`

### Fixed

- Broken `aws_acm_certificate.acm_cert_cloudfront` reference in `aws_route53_record` and `aws_acm_certificate_validation`. The resource is named `acm_cert`, so no v0.1.x release could plan or apply on a first create. Both references now point at `acm_cert`.

### Removed

- Committed `.terraform.lock.hcl` (reusable modules must not pin provider builds)

[Unreleased]: https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/sudo-terraform-aws-modules/terraform-aws-sudo-acm/releases/tag/v1.0.0

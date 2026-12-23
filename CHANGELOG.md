## [Unreleased]

## [0.4.1] - 2026-12-23

- Security: invalid TLS certificates (self-signed, untrusted root, etc.) are now refused. Previously every certificate was accepted, so a Bukku token could be exposed to anyone able to intercept the connection. Only the missing-CRL error is still ignored. All users should upgrade.

## [0.4.0] - 2026-10-01

- Add Tags: `get_tags`, `get_tag(id)`, `create_tag(body:)`
- Add Tag Groups: `get_tag_groups`, `create_tag_group(body:)`

## [0.1.0] - 2025-12-02

- Initial release

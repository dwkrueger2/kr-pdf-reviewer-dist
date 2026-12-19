# Release Catalog

Document version: 1.0
Updated: Dec 19, 2026 4:22am America/Chicago

## Purpose

This directory contains release notes and a synchronized repository mirror of the newest approved KR PDF Reviewer distribution.

## Layout

- [`downloads/`](downloads/) contains the exact hash-verified MSI, portable executable and companion files for the current release.
- `v<version>-patch<patch>.md` contains the feature implementation list, verification summary and limitations for that release.

The [GitHub Release page](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/latest) remains the authoritative versioned distribution page. The `downloads/` directory is an auditable mirror for users who prefer to browse or clone the repository. It must never be rebuilt independently or contain a different byte sequence from the corresponding GitHub Release assets.

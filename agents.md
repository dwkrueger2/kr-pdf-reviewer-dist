# KR PDF Reviewer Distribution Repository Guide

Document version: 1.1
Updated: Dec 19, 2026 5:32pm America/Chicago

## Purpose

This repository is a release catalog for KR PDF Reviewer. It contains a concise README, user-facing documentation and GitHub Release assets. It is not a source repository. Do not add application source, `node_modules`, build caches, test fixtures, private documents, credentials or signing keys.

## Intended architecture and distribution boundary

```text
kr-pdf-reviewer\
  Development source and build output
  dist\<version>-patch-<patch>\*.msi and dist\<version>-patch-<patch>\*-portable.exe
        │
        │ review, approve, verify SHA-256
        ▼
kr-pdf-reviewer-dist\
  Public catalog repository
  README, release metadata, checksums, documentation
  docs/releases/downloads/ — synchronized hash-verified download mirror
        │
        ▼
GitHub Release: v<version>-patch<patch>
  Approved MSI
  Approved portable EXE
  Hashes and notices
```

Never build binaries in this repository. It receives only the exact hash-verified artifacts and user-facing documentation from the source build checkout. The root README is the download landing page; the GitHub Release is the binary distribution location.

## Layout

- Root `README.md` is the download landing page. Keep the latest release link near the top; users should not need to browse folders to find binaries.
- `docs/` contains stable user guides, licensing information and release notes.
- `docs/releases/downloads/` contains the exact approved MSI, portable executable and companion files for the newest release. It is a visible repository mirror, not a separately built payload.
- Each release mirror is versioned as `docs/releases/downloads/<version>-patch-<patch>/`. A reviewer without OCR, reviewer with OCR, portable reviewer, and standalone OCR runtime MSI are separate artifacts with independent hashes.
- GitHub Releases contain the MSI, portable executable, checksums, license notices and release-specific verification report.
- Root `LICENSE` is the project MIT license. Release assets also carry `LICENSE-KR.txt` and `THIRD-PARTY-NOTICES.txt`.

## Creating a release

1. Obtain the verified release only from the built `kr-pdf-reviewer` project's `dist/` folder.
2. Confirm the version, patch number, MSI version and SHA-256 values in `release.json` and `SHA256SUMS.txt`.
3. Create a tag matching the release, such as `v2.0.1-patch3`, from the approved repository commit.
4. Create a GitHub Release from that tag and mark it as the latest approved release. Use a draft until every asset is uploaded and verified.
5. Attach the MSI, portable executable, `SHA256SUMS.txt`, `release.json`, `distribution-verification.json`, `LICENSE-KR.txt`, `THIRD-PARTY-NOTICES.txt` and the relevant user guides.
6. Copy the exact approved binaries and companion files into `docs/releases/downloads/`; do not rebuild or rename them. Keep the mirror synchronized with the release assets.
7. Track the MSI and portable executable with Git LFS and verify the mirror hashes against `release.json` and `SHA256SUMS.txt`.
8. Link the release page from the root README. The GitHub Release remains authoritative; the repository mirror exists for browsing, auditing and offline catalog review.
9. Review the release page and download each binary or verify its displayed asset before publishing.

Use `tools/sync-kr-pdf-release.ps1` to copy the exact versioned folder from `C:\Repos2\kr-pdf-reviewer\dist` into the catalog mirror. The script validates every artifact SHA-256 and never rebuilds the application or publishes externally. Review the copied folder before attaching its files to GitHub.

## Release artifact variants

- `KR-PDF-Reviewer-<version>-patch<patch>-x64-without-ocr.msi` installs the lean viewer.
- `KR-PDF-Reviewer-<version>-patch<patch>-x64-with-ocr.msi` installs the viewer and bundled OCR runtime.
- `KR-PDF-Reviewer-<version>-patch<patch>-x64-portable.exe` is the no-install viewer and can use a separately installed OCR runtime.
- `KR-PDF-Reviewer-OCR-Runtime-<runtime-version>.msi` installs the reusable OCRmyPDF, Tesseract and Ghostscript runtime.

The standalone runtime MSI is cached and rebuilt only when its deterministic source hash changes. A normal reviewer release reuses the cached runtime MSI and records its hash in `release.json`.

## Release-note format

Each release must include a release note with the version and patch, a feature implementation list using permanent IDs and the catalog format (for example `F037 — Non-destructive OCR for search and selection`), separate implemented/acceptance-limited/partial/pending sections, exact artifact names and hashes, license/notice assets and known limitations. Describe KR PDF Reviewer behavior and product decisions directly. Do not use other-product names or imitation language, and do not imply that the application copies another product.

## Release safety

- Preserve the exact bytes that were tested and published. Do not rebuild binaries in this repository.
- Keep unsigned-build warnings and verification limitations visible in the README.
- Do not publish, delete or overwrite an existing release without explicit owner authorization.
- Do not claim that a file is signed, installed, clean-machine tested or Explorer-accepted unless the supplied verification report says so.
- Do not add automatic update scripts, installers, registry commands or default PDF association changes here; those belong in the application source and installer documentation.

## Commit and upload checklist

Before committing, run `git status --short`, `git diff --check`, and inspect `git diff --cached --name-status`. Use an explicit path list; never use `git add .` or `git add -A`. The commit message should identify the documentation or release-catalog change. Push only after confirming the remote repository and branch.

The release page—not a `current/` folder or branch—is the stable user-facing distribution location. The canonical latest URL is `https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/latest`.

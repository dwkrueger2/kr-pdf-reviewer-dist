# KR PDF Reviewer Distribution Repository Guide

Document version: 1.0  
Updated: Dec 19, 2026 11:24am America/Chicago

## Purpose

This repository contains distributable KR PDF Reviewer packages and the user-facing documentation required to install, verify and operate them. It is not a source repository. Do not add application source, `node_modules`, build caches, test fixtures, private documents, credentials or signing keys.

## Layout

- `current/` is the download-ready release pointer. It contains the newest approved MSI, portable executable, hashes, release metadata, license files and user documentation.
- `releases/<version>-patch<patch>/` is reserved for immutable archived releases when the owner asks for archival copies. Do not silently replace an archived release.
- Root `README.md` is the short index that points users to `current/`.
- Root `LICENSE` is the project MIT license. Each release also carries `current/LICENSE-KR.txt`.

## Updating `current/`

1. Obtain the release only from the built `kr-pdf-reviewer` project `dist/` folder.
2. Copy only the MSI, portable executable, `release.json`, `SHA256SUMS.txt`, `distribution-verification.json`, `LICENSE-KR.txt`, `THIRD-PARTY-NOTICES.txt`, and the user-facing Markdown guides.
3. Confirm the version and patch number in `release.json` match both filenames.
4. Verify SHA-256 values against `SHA256SUMS.txt` after copying. Do not recalculate the manifest to conceal a mismatch.
5. Keep the MSI and portable executable in Git LFS. Never commit a raw executable through normal Git if LFS is unavailable.
6. Update `current/README.md` only from the release project's generated README, unless the owner explicitly requests a distribution-only clarification.
7. Review the staged path list. The upload must contain only distribution files and repository maintenance documentation.

## Release safety

- Preserve the exact bytes that were tested and published. Do not rebuild binaries in this repository.
- Keep unsigned-build warnings and verification limitations visible in the README.
- Do not publish, delete or overwrite an existing release without explicit owner authorization.
- Do not claim that a file is signed, installed, clean-machine tested or Explorer-accepted unless the supplied verification report says so.
- Do not add automatic update scripts, installers, registry commands or default PDF association changes here; those belong in the application source and installer documentation.

## Commit and upload checklist

Before committing, run `git status --short`, `git diff --check`, `git lfs ls-files`, and inspect `git diff --cached --name-status`. Use an explicit path list; never use `git add .` or `git add -A`. The commit message should identify the application version and patch. Push only after confirming the remote repository and branch.

The `current/` folder is the stable URL for the newest approved distribution. A future release should update `current/` and, when requested, add an immutable copy under `releases/`.

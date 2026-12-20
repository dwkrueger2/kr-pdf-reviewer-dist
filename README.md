# KR PDF Reviewer for Windows

## Download

**[Download the lean MSI](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/download/v2.0.1-patch3/KR-PDF-Reviewer-2.0.1-patch3-x64-without-ocr.msi)**

**[Download the OCR-enabled MSI](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/download/v2.0.1-patch3/KR-PDF-Reviewer-2.0.1-patch3-x64-with-ocr.msi)** · **[Download the portable version](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/download/v2.0.1-patch3/KR-PDF-Reviewer-2.0.1-patch3-x64-portable.exe)**

The optional **[OCR runtime MSI](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/download/v2.0.1-patch3/KR-PDF-Reviewer-OCR-Runtime-1.0.0.msi)** can be installed once for devices that use the lean reviewer package.

The [latest release page](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/latest) contains the MSI, portable executable, SHA-256 checksums, license notices and installation documentation. Open **Releases** to select an older version.

## Repository download mirror

The same hash-verified files are also mirrored in [`docs/releases/downloads/`](docs/releases/downloads/) for repository browsing and offline catalog review. The GitHub Release remains the authoritative versioned distribution page.

- [Lean MSI mirror](docs/releases/downloads/2.0.1-patch-3/KR-PDF-Reviewer-2.0.1-patch3-x64-without-ocr.msi)
- [OCR-enabled MSI mirror](docs/releases/downloads/2.0.1-patch-3/KR-PDF-Reviewer-2.0.1-patch3-x64-with-ocr.msi)
- [OCR runtime MSI mirror](docs/releases/downloads/2.0.1-patch-3/KR-PDF-Reviewer-OCR-Runtime-1.0.0.msi)
- [Portable executable mirror](docs/releases/downloads/2.0.1-patch-3/KR-PDF-Reviewer-2.0.1-patch3-x64-portable.exe)
- [SHA-256 checksums](docs/releases/downloads/2.0.1-patch-3/SHA256SUMS.txt)

## Current release

The current approved release is [KR PDF Reviewer 2.0.1 patch3](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/tag/v2.0.1-patch3).

- [Installer guide](docs/Installer-Guide.md)
- [Review guide](docs/Review-Guide.md)
- [Intune deployment](docs/15_Intune_Deployment.md)
- [Licensing and third-party notices](docs/14_Licensing_And_Notices.md)
- [Release notes](docs/releases/v2.0.1-patch3.md)

The lean MSI is the normal organizational installation package when OCR is not required. Use the OCR-enabled MSI for a self-contained OCR install, or deploy the standalone OCR runtime before the lean MSI when several reviewer versions should share one runtime. The portable executable runs without installation and does not bundle OCR. These packages are unsigned local review builds; read the release notes and verification report before deployment.

This repository is a distribution catalog, not the application source repository. Maintenance instructions are in [`agents.md`](agents.md).

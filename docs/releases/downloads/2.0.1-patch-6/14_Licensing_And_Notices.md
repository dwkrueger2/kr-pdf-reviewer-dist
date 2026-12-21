# 14 — Project Licensing and Third-Party Notices

<small>Version 1.5</small><br>
<small>Updated Dec 19, 2026 5:32pm America/Chicago</small>

## Project decision

KR PDF Reviewer contributions are licensed under the **MIT License**. Root [LICENSE](../LICENSE) is authoritative; `package.json` declares `MIT`, and About displays it with a License button. Copyright is attributed to KR PDF Reviewer contributors without inventing a corporate legal owner. This does not relicense dependencies, grant third-party trademark rights or publish the repository. Check contributor ownership before accepting external contributions under this license.

MIT permits use, modification, commercial distribution and sublicensing subject to retaining its copyright/license notice. It includes warranty/liability disclaimers. It does not require distributing derivative source code. See the [Open Source Initiative MIT text](https://opensource.org/license/mit).

## Does the MSI need an agreement?

MIT does not require a separate click-through EULA. The current installer can distribute the app with the MIT text and third-party notices without adding an acceptance screen. An installer license screen is an optional product choice, distinct from including the required notices. Additional organization-specific service, support or proprietary terms would be a separate decision; do not invent them or label third-party code as exclusively ours.

## What ships with a release

`dist/LICENSE-KR.txt` is the project license beside the downloadable MSI and portable executable. `dist/THIRD-PARTY-NOTICES.txt` is the generated runtime license and notice bundle. The installed runtime contains the same notice bytes beside the executable and inside the application archive, plus Electron Builder's separate `LICENSE.electron.txt` and `LICENSES.chromium.html` files. `dist/14_Licensing_And_Notices.md` is this human-readable catalog; it summarizes but does not replace the legal notice files.

About → License shows the project MIT text. About → Open-source notices opens the generated runtime bundle. `pnpm test:dist` compares the release-root, ASAR and installed copies byte-for-byte. Preserve all of these files when distributing a copy. This is an engineering inventory, not a complete legal opinion about every jurisdiction, codec patent or future dependency.

## Runtime and bundled UI

| Component | Pinned version | License / obligations |
| --- | --- | --- |
| Electron | 45.7.0 | MIT for Electron's own code; retain its license. Its bundled Chromium, Node and media libraries have additional notices; Electron's MIT label does not describe every bundled component. |
| PDF.js (`pdfjs-dist`) | 6.5.438 | Apache-2.0; retain license and applicable NOTICE attribution; preserve required modification notices if changing upstream code. |
| React / React DOM | 19.3.1 | MIT; retain copyright/license notices. |
| Lucide React | 1.90.0 | ISC; retain its copyright/permission notice. |
| Tailwind CSS | 4.3.5 | MIT; retain applicable notices for distributed portions. |
| pdf-lib | 1.17.1 | MIT; bundled writer retains upstream license. |
| `@melandlabs/qpdf-wasm` | 0.1.0 (qpdf 12.4.2) | Apache-2.0 for qpdf; bundled zlib and libjpeg-turbo notices are included by the package and copied into the generated third-party notice bundle. Loaded only for explicit password removal or page extraction. |
| @pdf-lib/standard-fonts / @pdf-lib/upng | 1.0.0 / 1.0.1 | MIT; retain upstream licenses for bundled standard-font and image support. |
| pako / tslib | 1.0.11 / 1.14.1 | pako: MIT AND Zlib; tslib: 0BSD. Preserve complete installed license/copyright files in notices. |
| Windows .NET Framework / Windows.Data.Pdf | OS supplied | Microsoft platform components, not relicensed as MIT by this project. Preview calls the installed Windows runtime/renderer; the MSI does not redistribute the Windows SDK. |

Electron's own license is confirmed by its [upstream repository](https://github.com/electron/electron/blob/main/LICENSE). Exact installed-package license files, Electron's bundled Chromium notice collection and generated `THIRD-PARTY-NOTICES.txt` are the distribution evidence. Do not replace the full notice collection with this summary table.

## Development and synthetic-fixture tools

These dependencies are used to build/test rather than shipped as a full development dependency tree. Their license files remain relevant when redistributing those tools or generated assets covered by them.

| Packages | Version(s) | Declared license |
| --- | --- | --- |
| Node.js development toolchain / pnpm | 24.24.0 / 12.29.0 | MIT for their own code; retain their bundled dependency notices when redistributing the tools |
| Vite | 8.4.2 | MIT |
| electron-builder | 26.18.0 | MIT; downloaded WiX/NSIS build tools have their own licenses |
| Impeccable | 4.13.8 | Apache-2.0 |
| Playwright test | 1.66.0 | Apache-2.0 |
| Tailwind Vite plugin | 4.3.5 | MIT |
| pdfkit / pdf-lib fontkit | 0.21.0 / 1.1.1 | Declared MIT; fixture-generation tools only, not distributed runtime |
| signpdf placeholder / signer-p12 / signpdf | 4.1.0 each | MIT |
| node-forge | 1.4.4 | BSD-3-Clause OR GPL-2.0; the permissive BSD option is available, so this declaration alone does not require licensing KR as GPL |
| Noto Sans fixture font (`@fontsource/noto-sans`) | 5.3.1 | OFL-1.1; preserve the font license when redistributing font files/covered assets; do not describe it as MIT |

Build 15 bundles the pinned pdf-lib writer and its standard-font/image/compression helpers, with complete license text copied from installed package files and supplemental copyright/NOTICE files when present. The published fontkit fixture package declares MIT but does not carry the same complete licensing evidence; it is deliberately excluded from runtime packaging. New overlays use standard PDF Helvetica rather than shipping fixture fonts. No dependency versions or lockfile changed for this milestone.

This inventory was read from the pinned local packages, not guessed from package names. It covers direct packages; Electron's full notices and each dependency's transitive licenses still govern their portions. Recheck on dependency upgrades, including new engines, OCR, encryption libraries, fonts and installer tools. Do not bundle an external PDF tool merely because it is installed locally.

## Notice generation and release checklist

`scripts/build-distributables.mjs` reads the pinned runtime package license and common NOTICE files and writes `artifacts/distribution/app/THIRD-PARTY-NOTICES.txt`. Packaging places those exact bytes in the ASAR and beside the installed executable, then copies them to `dist/THIRD-PARTY-NOTICES.txt` for download review. `scripts/verify-distributables.mjs` fails if any copy is missing or differs. Do not hand-edit the generated bundle or replace it with this summary.

Before distributing, run `pnpm dist`, confirm `dist/LICENSE-KR.txt` and `dist/THIRD-PARTY-NOTICES.txt` are present, and run `pnpm test:dist`. Keep the notice files with both the MSI and portable executable. Build caches, fixtures, source maps and development-only packages are not release payload.

## OCR runtime distribution

Patch 3 offers two supported ways to provide OCR: the reviewer-with-OCR MSI bundles the reviewed OCR runtime inside the application, while `KR-PDF-Reviewer-OCR-Runtime-1.0.0.msi` installs the same runtime once for reuse by the lean reviewer. The runtime is intentionally not included in the portable executable. These packages are built from the user-supplied `PDF_OCR_TOOL/tools` tree and are hash-recorded in `dist/release.json`; the source tree is not modified by the build.

Before distributing either OCR package beyond internal review, preserve the license and notice files shipped by each pinned component in the runtime source tree and confirm redistribution terms for the exact builds. The package includes OCRmyPDF, Tesseract and Ghostscript plus their Python/native dependencies; their licenses are not replaced by KR's MIT license. `THIRD-PARTY-NOTICES.txt` covers the application/runtime dependencies generated by the project, but it is not a substitute for the OCR vendors' complete notices. If the supplied OCR tree lacks complete notices, publish only the lean reviewer MSI until the missing notices are supplied and reviewed.

The release README identifies the OCR-enabled and standalone-runtime artifacts separately. Keep their hashes, source-runtime hash and notice bundle with the release record. Do not silently download OCR executables during installation, and do not claim that the lean MSI has OCR merely because OCR is available on a developer machine's PATH.

Toolchain references: [Node.js license](https://github.com/nodejs/node/blob/main/LICENSE), [pnpm license](https://github.com/pnpm/pnpm/blob/main/LICENSE). These developer tools are not installed by the application MSI.

# KR PDF Reviewer — Windows Distribution

<small>Version 1.4</small><br>
<small>Updated Dec 20, 2026 11:20pm</small>

Application 2.0.1, build 6, Windows Installer version 2.0.1007, preview component 2.0.1.6. Windows 10/11 x64 only. The release folder is `2.0.1-patch-6`. The viewer packages include the application and Electron runtime; Node, pnpm and the source checkout are unnecessary on the destination computer. Installed Explorer preview uses Windows' .NET Framework and PDF engine; the Windows SDK/compiler is needed only on the build machine.

## Run without installing

Double-click **KR-PDF-Reviewer-2.0.1-patch6-x64-portable.exe**. This is a self-extracting, no-install executable: it temporarily unpacks its runtime, runs as the current user and cleans up after exit. Initial startup can take longer while unpacking. It does not register an application, PDF default or Explorer preview handler. Preferences/cache use the user's normal application-data folder; “portable” means no installation, not zero filesystem writes or settings carried beside the executable.

To open documents, use File → Open PDF, select multiple PDFs, drag one or more PDFs into the app, or pass quoted paths to the executable. Each PDF opens in its own tab; Explorer multi-selection and repeated warm launches are handled in order. Portable and installed copies share the normal single-instance application identity. Close the running app before intentionally testing a different copy/version. The development source launcher can use its own application profile.

Documents start in **View** state. Use the pencil beside the filename, Ctrl+E or **Edit → Edit PDF** to enter Edit state. The compact marker under the product icon shows the build, for example `v2.0.1p6`. Signed documents display **Locked - Digitally signed** and remain readable but cannot be edited. Encrypted documents are similarly locked for authoring. Dropping PDFs onto the reading surface opens tabs and prompts once before discarding unsaved review work; dropping PDFs into the right page pane in Edit state shows **Insert Pages Here** and opens the range dialog at that position. Thumbnail reordering shows **Move Pages Here** and auto-scrolls near the pane edges. Each tab remembers its last page.

## Review and assemble PDFs

This build includes highlights/underline/strike-through, drawings, text/callouts, sticky notes and a local Comments panel. Use Review tool and Add annotation; Ctrl+Z/Ctrl+Y undo/redo PDF operations outside text fields. Save edits creates a separate edited copy; it never overwrites source PDFs. The right Pages tab supports select/reorder/delete/extract, with Insert pages and Combine PDFs for multi-document assembly.

Read [Review-Guide.md](Review-Guide.md) for controls, recovery, text glyph limits and structure-preservation warnings. Signed/encrypted sources are view-only for authoring; forms/portfolios block partial assembly. Derived assemblies warn about document-level bookmarks, labels, tags and links before saving. Deleting pages or drawing a rectangle is not secure redaction.

## OCR choices

The release contains three OCR-related choices:

- **KR-PDF-Reviewer-2.0.1-patch6-x64-without-ocr.msi** — normal reviewer MSI without native OCR tools.
- **KR-PDF-Reviewer-2.0.1-patch6-x64-with-ocr.msi** — reviewer MSI with OCRmyPDF, Tesseract and Ghostscript bundled under the installed application resources.
- **KR-PDF-Reviewer-OCR-Runtime-1.0.0.msi** — separate per-machine OCR runtime MSI. Install this once when several KR PDF Reviewer builds should share the same OCR tools; the reviewer detects it under `C:\Program Files\KR PDF Reviewer OCR Runtime\ocr-tools`.

The portable executable is **KR-PDF-Reviewer-2.0.1-patch6-x64-portable.exe** and does not include the OCR runtime. It can use the separately installed OCR runtime or an explicitly configured `KR_REVIEWER_OCR_TOOL_ROOT`.

The OCR runtime is versioned and hash-verified independently. The normal viewer build does not rebuild it when its source hash and cached runtime MSI are unchanged.

## Install for the organization

Use **KR-PDF-Reviewer-2.0.1-patch6-x64-without-ocr.msi** for the lean viewer or **KR-PDF-Reviewer-2.0.1-patch6-x64-with-ocr.msi** when OCR must work immediately after installation. Both per-machine MSIs require administrator rights and create a Start menu entry and an available PDF application. Their enabled-by-default Explorer preview feature selects KR for PDF previews on a fresh install and saves the previous machine provider for removal. Uncheck the preview option or pass `KR_ENABLE_PREVIEW=0` to install the application without activating/registering preview. Full interactive setup offers to open Windows Settings to choose the default PDF app; Windows/user confirmation is required. Quiet/basic setup never opens Settings, and no PDF application window is launched at completion.

The second enabled-by-default option sets the default local GPO's user attachment policy to stop Internet-origin marking for **new downloads**, including for Intune/SYSTEM deployment. It affects attachment types beyond PDF and does not unblock existing files. Pass `KR_DISABLE_DOWNLOAD_MARKING=0` to opt out; this is required on Windows Home/Core editions. Domain/MDM policy precedence remains in effect. Uninstall restores the backed-up prior local value only while KR still owns the current value. Read [Intune deployment](15_Intune_Deployment.md) for SYSTEM behavior, policy refresh, uninstall commands, default-app management and pilot limitations.

From an elevated PowerShell window, after changing the distribution folder below to its actual location:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer\dist\2.0.1-patch-6
msiexec.exe /i '.\KR-PDF-Reviewer-2.0.1-patch6-x64-without-ocr.msi' /qn /norestart KR_DISABLE_DOWNLOAD_MARKING=1 KR_OFFER_DEFAULT=0 /L*v "$env:TEMP\kr-pdf-reviewer-install.log"
```

Repair with Windows Installed apps or `msiexec /famus` using the same package. Uninstall through Installed apps or `msiexec /x` using that MSI. The same MSI supports its standard maintenance/remove interface. Uninstall restores the previous preview provider only when KR is still selected, removes the owned COM registrations, application files and shortcuts, and preserves user documents. A provider selected later is left alone. User application data can remain after uninstall.

Upgrades retain a stable product family; Windows compares the derived three-field MSI version, which uses the root operational patch counter. Keep that counter increasing. Upgrades preserve later preview-provider choices. The installer has rollback actions for preview selection; files in use may require Windows Installer's restart handling. `/norestart` prevents an automatic restart, not a restart-required result.

## Package contents and integrity

The versioned release folder contains the two reviewer MSIs, the portable executable, the OCR runtime MSI and their companion metadata. `win-unpacked/` is a supporting intermediate application outside the release folder; do not move its `.exe` alone without its adjacent files. `renderer/` is an intermediate build, not an installer. `release.json` records versions/sizes/hashes; `SHA256SUMS.txt` lists all four MSI/EXE artifacts. `distribution-verification.json`, when present, records the separately executed package checks and their limits.

These review builds are **unsigned**. Organization-wide trusted distribution/signing requires the organization's signing certificate and timestamp policy. Do not treat a successful local build as proof of clean-machine upgrade, hardware printing or enterprise rollout acceptance. See the verification report for what was actually exercised.

## Explorer PDF preview and registration

The MSI includes the dedicated KR preview DLL, hosted through Windows' preview surrogate with a separate process identity. It renders pages read-only with Previous/Next navigation, handles resize and bounded cancellation, and shows a locked/unavailable state for password-protected or unsupported files. Preview input is limited to 64 MiB and rendered dimensions are bounded. It does not edit, upload or OCR the source. Portable launch makes no registration changes; never register an extracted temporary DLL.

Enable Explorer's Preview pane and **Folder Options → View → Show preview handlers in preview pane**. Existing downloaded-file marks, organization policy and per-user preview overrides can still prevent a preview. The native component was exercised through a COM test host, with registration/rollback tests in an isolated registry subtree. See the verification report for installed Explorer/MSI lifecycle acceptance limits.

For supported status/register/unregister commands, install/repair/uninstall examples, and an explanation of MSI tables, read [Installer-Guide.md](Installer-Guide.md). Use the MSI for normal lifecycle management. The installed `preview/KR.PreviewRegistration.exe --status` is read-only; `--register` and `--unregister` require an administrator terminal and manage the provider backup. The component is managed COM: `regsvr32` is not its registration tool.

## Rebuild from source

With the pinned project toolchain installed:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
pnpm dist
pnpm test:dist
```

`pnpm dist` builds the renderer, passes actual-app behavior heuristics, then creates the versioned release folder, the no-OCR MSI, the OCR-enabled MSI, the portable executable and the cached OCR runtime MSI. It does not install them or publish anything. Downloaded packaging tools remain in the project's ignored `.tools/` cache. Rebuilds never require changing system preview registrations, and the OCR runtime MSI is reused while its source hash is unchanged.

## License

KR PDF Reviewer is MIT licensed. About → License displays the project text and About → Open-source notices opens the generated runtime notice bundle. `LICENSE-KR.txt` and `THIRD-PARTY-NOTICES.txt` accompany the installed runtime; the same notice bundle is also beside the release downloads and inside the application archive. Preserve Electron/Chromium licenses and all third-party notices. MIT requires notice preservation, not an extra click-through EULA.

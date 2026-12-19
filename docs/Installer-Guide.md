# 13 — Installing, Removing and Understanding the MSI

<small>Version 1.2</small><br>
<small>Updated Dec 14, 2026 9:24am</small>

## What this release contains

Application **1.1.0, build 12**; Windows Installer version **1.1.12**; application EXE, preview DLL and registration utility file version **1.1.0.12**. These all derive from the root `package.json`; the application About dialog shows its version/build and product icon. The MSI upgrade family and preview COM identity stay stable across builds. Windows compares the first three fields of an MSI ProductVersion, so the global build counter is used in the third field instead of relying on an ignored fourth revision. See [Microsoft ProductVersion](https://learn.microsoft.com/en-us/windows/win32/msi/productversion).

The MSI installs the reviewer and its optional, enabled-by-default Explorer PDF preview feature. The no-install EXE runs the reviewer without registering anything. This is a Windows x64 release. Preview uses Windows' .NET Framework 4.x runtime and built-in PDF rendering engine; it needs neither Electron inside Explorer nor a second bundled PDF engine. The SDK/compiler is a developer prerequisite, not an end-user dependency.

## Install, repair and uninstall

Double-click `dist/KR-PDF-Reviewer-1.1.0-patch12-x64.msi` to use its setup wizard. The preview checkbox controls the Explorer component. Installing requires administrator rights. Your default PDF-opening application is left unchanged; a fresh preview-enabled install selects KR as the machine PDF preview provider and saves the prior provider. Existing per-user overrides remain effective.

From an elevated **64-bit PowerShell** terminal, quiet install with logging and no automatic restart:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
$msi = (Resolve-Path '.\dist\KR-PDF-Reviewer-1.1.0-patch12-x64.msi').Path
$log = Join-Path $env:TEMP 'KR-PDF-Reviewer-install.log'
$result = Start-Process msiexec.exe -WindowStyle Hidden -Wait -PassThru -ArgumentList @('/i', ('"{0}"' -f $msi), '/qn', '/norestart', '/L*v', ('"{0}"' -f $log))
$result.ExitCode
```

To install the application without the preview feature, add `KR_ENABLE_PREVIEW=0` to the arguments. `/qn` means no installer UI; omit it for an interactive wizard. `/L*v` records verbose installer events; `/norestart` prevents an automatic reboot. Exit code 0 is success; 3010 means success with a restart required. A failed install must be investigated using its log. See [Windows Installer switches](https://learn.microsoft.com/en-us/windows/win32/msi/command-line-options) and [error codes](https://learn.microsoft.com/en-us/windows/win32/msi/error-codes).

Repair through Installed apps or run `msiexec.exe /famus "path-to-the-same.msi"`. The flags reinstall files, machine/user registry entries and shortcuts. Repair restores component availability; it does not seize preview selection from a provider chosen later. Use the registration utility below if you explicitly want KR selected again.

**Uninstall is part of this MSI.** Use Windows Settings → Apps → Installed apps → KR PDF Reviewer → Uninstall, rerun the installed version's MSI and choose Remove, or use the same package with `/x`:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
$msi = (Resolve-Path '.\dist\KR-PDF-Reviewer-1.1.0-patch12-x64.msi').Path
$log = Join-Path $env:TEMP 'KR-PDF-Reviewer-uninstall.log'
$result = Start-Process msiexec.exe -WindowStyle Hidden -Wait -PassThru -ArgumentList @('/x', ('"{0}"' -f $msi), '/qn', '/norestart', '/L*v', ('"{0}"' -f $log))
$result.ExitCode
```

The MSI can also uninstall by its ProductCode GUID, shown in the inspection output. ProductCode identifies this installed release; UpgradeCode identifies the stable product family. The original source folder is not needed after installation. Do not manually delete Program Files or registry keys to uninstall.

## What the installer does, in order

1. **Checks and finds related installations.** Windows Installer checks architecture/prerequisites, reads the preview option, detects older/newer products by UpgradeCode and computes the install directory/feature actions. If preview is requested, its Windows .NET Framework component must be available.
2. **Starts a transaction.** It prepares rollback data. Major upgrades remove the older product within the transaction; the preview helper preserves provider state during that upgrade transition.
3. **Copies files and makes shortcuts.** It installs the Electron runtime/application archive, icon/notices, preview DLL and registration utility, plus a Start menu entry. Destination computers need neither Node nor pnpm.
4. **Makes the reviewer available to Windows.** The MSI writes the application's own ProgID, quoted PDF open command, icon, Open With/capabilities registration and installation location. It does not set Windows' `UserChoice` or replace the default `.pdf` opener.
5. **Registers the optional preview component.** The MSI writes the owned COM class, CLR assembly/location, apartment threading, dedicated AppID/`Prevhost.exe` surrogate and preview-handler list entry. It does not disable low-integrity isolation. The DLL remains in the permanent installed directory.
6. **Selects preview transactionally.** On a fresh preview-enabled install, the embedded registration utility saves the previous machine `.pdf` preview association and selects KR. It has rollback actions to undo a failed change. Upgrades preserve another provider selected later. Disabling the feature during upgrade restores the prior provider when KR still owns selection.
7. **Finalizes the installed product.** Windows Installer records files/components/product information so repair and uninstall work. Commit actions clear temporary registration transaction snapshots; the prior provider backup is retained until removal.

During uninstall, the preview helper runs before registration/files are removed. It restores the previous provider **only if KR is still selected**, then Windows Installer removes the owned COM/app registrations, program files, shortcuts and installed-product record. A provider selected later remains untouched. Rollback actions can restore a failed removal. User PDFs are never installer payload and are not deleted; application data/preferences can remain.

Windows Installer may need a restart if Explorer's preview surrogate or the application holds files open. This project does not kill Explorer or silently bypass Windows' restart/security policy.

## Command-line preview registration

Normal deployment should use the MSI. The installed utility is useful for diagnosis or explicitly switching preview back to KR. It operates on the **machine** registration; per-user overrides can still take precedence. Locate the permanent installed directory through the MSI-owned registry value:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
$installed = (Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\KR PDF Reviewer').InstallLocation
$previewTool = Join-Path $installed 'preview\KR.PreviewRegistration.exe'
& $previewTool --status | Out-Host
```

`--status` only reads registration. From an elevated administrator terminal:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
$installed = (Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\KR PDF Reviewer').InstallLocation
$previewTool = Join-Path $installed 'preview\KR.PreviewRegistration.exe'
& $previewTool --register | Out-Host
# To restore the prior provider and unregister the owned KR preview component:
# & $previewTool --unregister | Out-Host
```

Registering saves the previous provider; unregistering restores it only when KR still owns selection. The utility checks its component location and rejects registration from a temporary portable extraction. It does not change the default PDF-opening app. Manual unregister is not an application uninstall; the MSI still owns the installed product, files and repair information.

This is a .NET Framework COM assembly. `regsvr32` expects a native self-registering DLL and is not the correct tool here. `RegAsm.exe /codebase` can register the managed COM class, but alone does not supply our complete preview/surrogate/provider-backup lifecycle. Prefer the utility or MSI. Developers can use **RegAsm with `/regfile`** to export a registration description without installing it, as this task's tests did.

## How to read the MSI

An MSI is a structured Windows Installer database with an embedded file payload and tables describing actions. Opening it in a text editor is not useful. Our read-only inspector exports selected tables as both **JSON** and standard tab-delimited **IDT** files; it does not install anything:

```powershell
Set-Location C:\Repos2\kr-pdf-reviewer
.\scripts\Inspect-Msi.ps1 -MsiPath '.\dist\KR-PDF-Reviewer-1.1.0-patch12-x64.msi'
```

Read the results in `artifacts/msi-inspection/`. You can restrict the export with `-Tables Property,Feature,Registry,CustomAction,InstallExecuteSequence`. Microsoft's [Orca database editor](https://learn.microsoft.com/en-us/windows/win32/msi/orca-exe) is another way to browse MSI tables. Inspecting a package does not execute its custom actions.

| Table | What it tells you |
| --- | --- |
| Property | ProductName, ProductVersion, ProductCode, UpgradeCode, installation scope and preview option/version |
| Feature / FeatureComponents | Which logical features are offered and which components belong to preview |
| Directory / Component | Where files/registry components belong; component identity and repair key paths |
| File | Installed filenames, sizes, versions and component ownership; the payload itself is in embedded cabinets |
| Registry | Declarative app-opener and preview COM registrations |
| CustomAction | Embedded helper and its install/remove/rollback/commit commands |
| InstallExecuteSequence | When actions run and the conditions selecting them |
| Upgrade | Related-version detection and upgrade behavior |
| Shortcut | Start menu shortcut and target |
| Condition / LaunchCondition | Preview opt-out and prerequisite conditions |
| Control / ControlEvent | Setup checkbox, navigation and feature-selection events |

The Registry table alone is insufficient to explain preview selection: the transactional helper changes that association dynamically so it can preserve and restore the previous value. Read CustomAction together with InstallExecuteSequence and `preview/PreviewRegistration.cs`. The helper is embedded in Binary so rollback/removal can run independently of the installed file's presence.

The `...Data` custom actions run immediately to capture the product/upgrade context into action-named command properties. The EXE action's Target references that property, for example `[KRPreviewInstall]`; MSI expands and records its command line while scheduling. DLL custom actions can read `CustomActionData` through a session handle, but an EXE receives command-line arguments and has no such handle. Using `[CustomActionData]` as this EXE's Target was demonstrated to produce empty arguments and has been corrected. See [Microsoft's EXE custom-action description](https://learn.microsoft.com/en-us/windows/win32/msi/custom-action-type-2). The registration helper runs without a console window; piping its manual commands to `Out-Host` waits for completion and displays its output in PowerShell.

Package verification now executes disposable MSI copies with the registration binary replaced by a harmless argument checker. Their restricted sequences perform costing, command preparation and commit/forced rollback only; they contain no file installation, application registry changes, upgrade detection or product publication. This verifies all twelve preview/policy command paths without installing the reviewer. It complements rather than replaces real installed lifecycle acceptance.

For the current installer, look for `ExplorerPreview`, `KR_ENABLE_PREVIEW`, `KRPreviewInstall`, `KRPreviewRemove`, their paired rollback/commit actions, and COM class `{497EC6B0-5866-41B1-9E56-D6D7151AB540}`. The PDF opener remains `KR.PDFReviewer.PDF`; preview and opening are separate registrations.

## Preview behavior and acceptance limits

Enable Explorer's Preview pane and **Folder Options → View → Show preview handlers in preview pane**. The component displays a read-only page with navigation, bounded rendering and prompt unload. It uses stream input, never rewrites/uploads/OCRs the document and does not collect passwords. Password-required/unsupported documents show a locked/unavailable message. Input is limited to 64 MiB, page dimensions to 1400×2000 pixels and rendering requests have cooperative cancellation/time limits.

Windows can still block existing internet-marked files; the optional new-download policy does not remove their marks. See [Microsoft's explanation](https://support.microsoft.com/en-us/servicing/os/windows/docs/2025/10/file-explorer-automatically-disables-the-preview-feature-for-files-downloaded-from-the-internet).

The component's native COM vtable/rendering and file integrity are tested in a private window host. Registration/install/remove/rollback behavior is tested against an isolated registry subtree, without changing the computer's PDF preview selection. MSI database inspection verifies the intended feature, payload and actions. Actual installed Explorer/installer lifecycle acceptance and trusted signing remain distinct from those checks; see the current verification report. Local review packages are unsigned. The portable EXE continues to run without any registration.

## Build 11: branding, license and preview diagnosis

The wizard now uses the supplied KR artwork and palette. About identifies the MIT license and opens its full text; [guide 14](14_Licensing_And_Notices.md) explains runtime/development licenses and why a separate EULA acceptance screen is unnecessary for MIT.

The installed earlier build accepted COM activation but stayed on Loading PDF in a separate-process synthetic test. Build 11 gives the preview a dedicated STA UI thread/message loop; a private COM class factory and separate host now verify actual RPC rendering on every normal build, without changing machine registration. Actual Explorer testing of the updated installed component is still required; source rebuilds do not update Program Files automatically.

## Version 1.1.0 organizational installation

See [guide 15](15_Intune_Deployment.md). The MSI defaults KR_DISABLE_DOWNLOAD_MARKING=1 and KR_OFFER_DEFAULT=1. Download marking is changed through the local GPO user section, so a SYSTEM installation configures a baseline for users rather than SYSTEM’s HKCU. Domain/MDM policy takes precedence. Existing file marks stay intact. Uninstall restores the prior local GPO value only while KR’s applied DWORD 1 remains unchanged; it cannot recreate marks on downloads made while marking was disabled.

Only full-UI Finish can offer Windows Default Apps settings. Quiet/basic UI installs never invoke the offer, and the helper also refuses to launch settings as SYSTEM or in a noninteractive session. There is no protected UserChoice/default-app registry takeover.

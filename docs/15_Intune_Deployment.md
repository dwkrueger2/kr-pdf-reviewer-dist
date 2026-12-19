# 15 — Version 1.1.0 MSI and Intune Deployment

<small>Version 1.1</small><br>
<small>Updated Dec 19, 2026 11:40am America/Chicago</small>

## Release and execution context

Application **1.1.0, build 34**, Windows file version **1.1.0.34**, MSI ProductVersion **1.1.34**. The operational build counter remains increasing across semantic releases; the upgrade family stays unchanged. Use the MSI asset from the [latest GitHub Release](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/latest) for Windows x64 devices. Node/pnpm/SDK are developer tools and are not required on managed devices. Artifacts remain unsigned until organization-approved signing is configured.

The MSI installs per machine and supports Windows Installer's quiet mode. For an Intune Windows line-of-business MSI application, upload the MSI and select the appropriate device installation context/assignments. Intune manages MSI execution. If using a Win32 application instead, package the MSI using your normal Intune content-preparation workflow and configure SYSTEM installation with the command below; generating/uploading an .intunewin package is separate from building the MSI.

Example Win32 install command, relative to the packaged content directory:

```text
msiexec.exe /i "KR-PDF-Reviewer-1.1.0-patch34-x64.msi" /qn /norestart KR_DISABLE_DOWNLOAD_MARKING=1 KR_OFFER_DEFAULT=0
```

Example uninstall command, substituting this MSI's actual ProductCode from the package inspection:

```text
msiexec.exe /x "{PRODUCT-CODE-FROM-THIS-MSI}" /qn /norestart
```

Use the MSI product code/version for detection. The release's `distribution-verification.json` records the package verification results; the MSI itself remains the authoritative source for ProductCode and ProductVersion. ProductCode identifies the package; UpgradeCode identifies the permanent family. Do not use the prior release's ProductCode for new-release detection. Exit 0 is success; 3010 indicates success with a restart required. Configure Intune's normal soft-reboot handling and capture verbose MSI logs when troubleshooting.

## Default-enabled download-marking option

`KR_DISABLE_DOWNLOAD_MARKING=1` is the MSI default. The interactive checkbox can disable it; unattended installation can pass `KR_DISABLE_DOWNLOAD_MARKING=0` to omit/restore KR's managed baseline. An organization that already controls this setting through Intune or domain policy can use that opt-out and manage the setting centrally.

The helper uses **IGroupPolicyObject** to edit the default local GPO's **user section**, specifically the DWORD `SaveZoneInformation` beneath `Software\Microsoft\Windows\CurrentVersion\Policies\Attachments`. This is a local baseline for user policy, including future sign-ins. It does not mistakenly write SYSTEM's HKCU, enumerate/load employee profile hives, change default applications or edit individual PDFs. Supported target editions are Windows Pro/Enterprise/Education and comparable Group Policy-capable editions; Home/Core installations must opt out.

Windows applies the setting during user policy processing. Existing sessions may need policy refresh/sign-out/sign-in. Domain/MDM and more-specific policy take precedence. The default-enabled option affects attachment-origin marking across file types, not just PDF preview; applications that independently write origin metadata may differ. Already marked files remain marked. The installer does not bulk-unblock a user's files.

The helper retains the previous **local GPO value**, including an absent value, across upgrades. Uninstall/opt-out restores it only while the current local value still equals KR's applied DWORD 1. A later administrator change is preserved. Deferred, rollback and commit actions make the setting change transactional. This restores the prior local policy configuration; it is not a backup of every user's independently configured HKCU values or an attempt to override centrally managed policy. Download marks omitted while the policy was enabled cannot be recreated by uninstall.

Read-only diagnosis of the local GPO, using the permanently installed helper:

```powershell
& 'C:\Program Files\KR PDF Reviewer\preview\KR.PreviewRegistration.exe' --policy-status | Out-Host
```

See [Microsoft Attachment Manager policy](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-attachmentmanager#donotpreservezoneinformation), [local GPO API](https://learn.microsoft.com/en-us/windows/win32/api/gpedit/nf-gpedit-igrouppolicyobject-openlocalmachinegpo) and [saving user policy](https://learn.microsoft.com/en-us/windows/win32/api/gpedit/nf-gpedit-igrouppolicyobject-save).

## Default PDF viewer offer

`KR_OFFER_DEFAULT=1` is the interactive default. On successful **full-UI** installation, Finish can open Windows Settings for KR PDF Reviewer's registered application. The user confirms the PDF default there. The checkbox can turn this offer off.

Quiet `/qn`, basic UI and execute-sequence/SYSTEM installs do not run this action. `KR_OFFER_DEFAULT=0` is an explicit unattended preset; silent mode is safe even if that property is omitted. The helper independently refuses to launch Settings as SYSTEM or in a noninteractive session. It neither writes nor hashes the protected UserChoice key. Repair/removal do not offer a new default choice.

For organizational default-PDF assignment without prompting, use the organization's supported default-associations configuration policy separately. Uninstall cannot silently restore a protected previous user default. See [Microsoft default-app handoff](https://learn.microsoft.com/en-us/windows/apps/develop/launch/launch-default-apps-settings) and [managed default associations](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-applicationdefaults).

## Restart and acceptance

No unconditional reboot is authored. `/norestart` prevents automatic reboot; it does not guarantee that locked files or a cached preview host need no restart. Windows Installer Restart Manager and Intune reboot handling apply. A user sign-out/sign-in also refreshes user policy and replaces old preview-host state. The installer does not kill Explorer or forcibly restart unrelated applications.

Before a fleet rollout, pilot interactive and SYSTEM installs, policy opt-out, repair, upgrade, failed-install rollback and uninstall on disposable managed Windows devices. Verify effective user policy after sign-in, organization-policy precedence, absence of Settings/UI in silent mode, default-app handoff only in full UI, and preview-host refresh. Private registry tests and harmless MSI command probes are not substitutes for an actual Intune/SYSTEM policy-save/uninstall pilot. See the attached [verification evidence](distribution-verification.json) for observed results and outstanding checks. Download the MSI and companion assets from the [latest GitHub Release](https://github.com/dwkrueger2/kr-pdf-reviewer-dist/releases/latest); this repository does not contain a source build toolchain.

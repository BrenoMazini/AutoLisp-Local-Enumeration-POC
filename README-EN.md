# Local Audit PoC via AutoLISP

[Versão em português](README.md)

Defensive local audit PoC using AutoLISP in AutoCAD.

The goal of this project is to demonstrate how a `.lsp` file, when loaded by AutoCAD, can query local information using documented AutoLISP functions, within the context of the authenticated user.

This project is intended for educational and defensive purposes only. Use it only in a lab, your own environment, or an authorized audit.

> Note: although GitHub may classify `.lsp` files as Common Lisp, this project uses AutoLISP for AutoCAD.

---

## Overview

AutoCAD is not only a technical drawing tool. It also works as an extensible platform, supporting scripts, automation, AutoLISP routines, and customizations commonly used in corporate workflows.

This capability is legitimate and useful for productivity, standardization, and automation. However, in environments where script loading is not properly controlled, the same surface may be used for local enumeration and interaction with information accessible to the current user.

This PoC demonstrates that scenario in a controlled way.

---

## What this PoC demonstrates

The main file `EnumeracaoAutoLISP.lsp` runs automatically when loaded into AutoCAD and generates a TXT report at:

~~~text
C:\Users\<user>\Desktop\AuditoriaLocal_Relatorio.txt
~~~

The automatic execution exists to demonstrate the common behavior of AutoLISP automations loaded into AutoCAD. The main script remains read-only and only exports a local report.

The script collects local information such as:

- AutoCAD variables related to the environment and security.
- Windows Registry keys and values accessible to the current user.
- Local `RunMRU` and `TypedPaths` history.
- User proxy settings.
- Mapped drives under `HKEY_CURRENT_USER\Network`.
- AutoLISP loading points, such as:
  - `acad.lsp`
  - `acaddoc.lsp`
  - `acadlt.lsp`
  - `acadltdoc.lsp`
  - `acad.rx`
- AutoCAD-loadable files found in evaluated paths, such as:
  - `.lsp`
  - `.fas`
  - `.vlx`
  - `.mnl`
  - `.scr`
  - `.arx`
  - `.dbx`
  - `.crx`
  - `.dll`
  - `.dvb`
- Local risk summary based on settings such as:
  - `SECURELOAD`
  - `TRUSTEDPATHS`
  - `LEGACYCODESEARCH`
  - `ACADLSPASDOC`
  - `SECUREREMOTEACCESS`

---

## Is this an AutoCAD vulnerability?

Not necessarily.

This PoC should not be treated, by itself, as a confirmed AutoCAD vulnerability or as a CVE.

The project demonstrates a risk condition: when an environment allows AutoLISP code to be loaded without proper controls, legitimate AutoCAD functions can be used to enumerate local information within the user's permissions.

The real risk depends on a combination of factors such as:

- LSP loading policies.
- `SECURELOAD` configuration.
- `TRUSTEDPATHS` content.
- Broad, recursive, or network-based trusted paths.
- `LEGACYCODESEARCH` configuration.
- `ACADLSPASDOC` configuration.
- Windows user permissions.
- Local ACLs.
- Controls such as EDR, AppLocker, WDAC, and corporate policies.

---

## Blocking Regedit does not make the Windows Registry inaccessible

An important assumption behind this PoC is that blocking `regedit.exe` does not necessarily prevent other authorized processes from querying the Windows Registry.

Technically, this is not a "Regedit API". AutoCAD/AutoLISP exposes functions such as:

- `vl-registry-read`
- `vl-registry-write`
- `vl-registry-delete`
- `vl-registry-descendents`

These functions interact with the Windows Registry inside the AutoCAD process context and under the current user's permissions.

Therefore, a policy that blocks the `regedit.exe` editor may prevent the user from opening the graphical Registry Editor, but it does not necessarily prevent an authorized application from querying the Windows Registry through other mechanisms.

This PoC demonstrates that difference in the AutoCAD/AutoLISP context.

This does not mean a universal bypass. Access still depends on normal Windows permissions, application policies, security controls, and what AutoCAD is allowed to execute in the environment.

---

## Controlled Registry write lab

The `labs/` folder contains a separate demonstration for creating, reading, modifying, and cleaning up values in the Windows Registry.

This lab only uses the following fictitious key:

~~~text
HKEY_CURRENT_USER\Software\AutoLISP_PoC_Lab
~~~

The lab:

- Does not run automatically when loaded.
- Does not accept a Registry path as an argument.
- Does not use `Run`.
- Does not use `RunOnce`.
- Does not create persistence.
- Does not modify real Windows settings.
- Does not modify real AutoCAD settings.
- Does not modify proxy settings.
- Does not create scheduled tasks.
- Does not perform network calls.
- Does not perform remote exploitation.

The purpose of the lab is to demonstrate, using an inert and controlled key, that the same technical surface can be extended to write operations when the application and user have permission to do so.

---

## Out of scope

The main script `EnumeracaoAutoLISP.lsp` is read-only.

The following items are out of scope for the main script:

- Modifying real Windows keys.
- Modifying real AutoCAD settings.
- Modifying third-party application keys.
- Using `Run` or `RunOnce`.
- Automatic startup.
- Persistence.
- Evasion of security controls.
- Sending data over the network.
- Remote exploitation.
- Payload execution.

Only the lab under `labs/` demonstrates creation, modification, and cleanup of values under a fictitious and inert key.

---

## Validation environment

~~~text
Operating system: Windows 10 or Windows 11
Application: AutoCAD with AutoLISP support
Loading method: APPLOAD or equivalent authorized flow
Permission: authenticated local user
Output: C:\Users\<user>\Desktop\AuditoriaLocal_Relatorio.txt
~~~

Behavior may vary depending on the AutoCAD version, corporate policies, user permissions, EDR, AppLocker, WDAC, and local security settings.

---

## How to use

1. Open AutoCAD in an authorized test environment.
2. Load `EnumeracaoAutoLISP.lsp` through the normal AutoCAD flow, such as `APPLOAD`.
3. Once loaded, the script runs automatically.
4. Check the generated report on the user's Desktop.

It is also possible to call it manually:

~~~lisp
(AuditoriaLocal)
(AuditoriaLocalExportaTxt)
(AuditoriaLocalExportaTxtPara "C:\\Temp\\AuditoriaLocal_Relatorio.txt")
~~~

---

## Console output

The script ends with an empty `(princ)` to avoid echoing data in the AutoCAD console.

The main export is written to a TXT file.

---

## Output example

The repository includes the file `EXEMPLO_RELATORIO.txt`, containing a fictitious and sanitized output.

Short example:

~~~text
========================================
Local Audit via AutoLISP
========================================

## AutoCAD Environment
- LOGINNAME: user
- DWGPREFIX: C:\Projects\
- SECURELOAD: 1
- TRUSTEDPATHS: C:\Program Files\Autodesk\...

## Windows Registry
- RunMRU: values accessible to the current user
- TypedPaths: paths typed in Explorer
- Proxy: user configuration
- Network: mapped drives in HKCU

## AutoLISP Loading Points
- acad.lsp
- acaddoc.lsp
- acad.rx

## Local Risk Summary
- SECURELOAD should be reviewed.
- TRUSTEDPATHS should contain only controlled paths.
- Network paths or user-writable paths should be evaluated.
~~~

---

## Files

### `EnumeracaoAutoLISP.lsp`

Main PoC code. Performs local enumeration and exports the TXT report.

### `EXEMPLO_RELATORIO.txt`

Fictitious and sanitized example of the exported report.

### `labs/LAB_Registro_Controlado.lsp`

Isolated lab for creating, reading, modifying, and cleaning up values in a fictitious Registry key.

### `labs/README.md`

Controlled lab documentation in Portuguese.

### `labs/README_EN.md`

Controlled lab documentation in English.

### `README.md`

Main project documentation in Portuguese.

### `README-EN.md`

Main project documentation in English.

---

## Limitations

- Does not perform remote exploitation.
- Does not send data over the network.
- Does not modify real Windows Registry keys in the main script.
- Does not modify AutoCAD variables.
- Does not configure persistence.
- Does not attempt to evade security controls.
- Does not execute external commands.
- Does not collect credentials.
- Does not perform lateral movement.
- Does not attempt privilege escalation.

---

## Defensive recommendations

- Review `SECURELOAD` and use a restrictive configuration.
- Keep `TRUSTEDPATHS` minimal, specific, and controlled.
- Avoid recursive or network-based trusted paths when not required.
- Review `LEGACYCODESEARCH`.
- Review `ACADLSPASDOC`.
- Control who can load `.lsp`, `.fas`, `.vlx`, `.arx`, and similar files.
- Monitor AutoLISP script loading and execution.
- Use AppLocker, WDAC, EDR, and filesystem permissions when applicable.
- Avoid granting standard users write permission to trusted directories.
- Treat blocking `regedit.exe` as a tool restriction, not as a complete Windows Registry access boundary.

---

## Possible detection points

Some points that defensive teams may evaluate:

- Loading `.lsp` files outside expected corporate directories.
- AutoCAD loading scripts from temporary paths, user profile folders, or network shares.
- Frequent changes to `TRUSTEDPATHS`.
- Trusted paths that are writable by standard users.
- Creation or modification of AutoLISP files in startup directories.
- Unusual interaction between authorized processes and sensitive Registry keys.
- CAD automations being executed outside the user's expected workflow.

---

## Responsible use

This project should only be used for:

- Study.
- Defensive research.
- Hardening.
- Authorized audit.
- Lab demonstration.
- Risk awareness.

Do not use this material on third-party systems without authorization.

---

## References

- Autodesk: `vl-registry-read`
- Autodesk: `vl-registry-write`
- Autodesk: `vl-registry-delete`
- Autodesk: `vl-registry-descendents`
- Autodesk: Windows Registry functions for AutoLISP
- Autodesk: `SECURELOAD`
- Autodesk: `TRUSTEDPATHS`
- Microsoft Learn: Disable Registry Editing Tools
- Microsoft / The Old New Thing: blocking registry editing tools is not a complete Registry access boundary

---

## License

This project is released under the MIT License.

See the `LICENSE` file for more details.

## Disclaimer

This material is provided for security study, hardening, and authorized auditing.

Do not use it on third-party systems without permission.

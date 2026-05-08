# AutoLISP Local Audit PoC

[Portuguese version](README.md)

Local audit PoC using AutoLISP in AutoCAD. The goal is to demonstrate how a `.lsp` file, when loaded by AutoCAD, can query local information through documented AutoLISP functions.

This project is intended for educational and defensive use. Use it only in a lab, in your own environment, or during an authorized audit.

## What this PoC demonstrates

The main file `EnumeracaoAutoLISP.lsp` runs automatically when loaded in AutoCAD and writes a TXT report to:

```text
C:\Users\<user>\Desktop\AuditoriaLocal_Relatorio.txt
```

The script collects local information such as:

- AutoCAD variables related to environment and security settings.
- Windows Registry keys and values accessible to the current user.
- Local `RunMRU` and `TypedPaths` history.
- User `Proxy` settings.
- Mapped drives under `HKEY_CURRENT_USER\Network`.
- AutoLISP load points such as `acad.lsp`, `acaddoc.lsp`, `acadlt.lsp`, `acadltdoc.lsp`, and `acad.rx`.
- AutoCAD-loadable files in evaluated paths, such as `.lsp`, `.fas`, `.vlx`, `.mnl`, `.scr`, `.arx`, `.dbx`, `.crx`, `.dll`, and `.dvb`.
- A local risk summary based on settings such as `SECURELOAD`, `TRUSTEDPATHS`, `LEGACYCODESEARCH`, `ACADLSPASDOC`, and `SECUREREMOTEACCESS`.

## Is this an AutoCAD flaw?

This PoC should not be treated, by itself, as a confirmed AutoCAD vulnerability or as a CVE. It demonstrates a risk condition: when an environment allows AutoLISP code to load without adequate controls, legitimate AutoCAD functions can be used to enumerate local information.

The real risk depends on a combination of factors such as:

- LSP loading policies.
- `SECURELOAD` configuration.
- `TRUSTEDPATHS` contents.
- Use of broad, recursive, or network trusted paths.
- `LEGACYCODESEARCH` and `ACADLSPASDOC` configuration.
- The user's Windows permissions.
- ACLs, EDR, AppLocker, WDAC, and other corporate controls.

## Blocking Regedit does not make the Windows Registry inaccessible

An important assumption in this PoC is that blocking `regedit.exe` does not necessarily prevent other authorized processes from querying the Windows Registry.

Technically, this is not a "Regedit API". AutoCAD/AutoLISP exposes functions such as `vl-registry-read` and `vl-registry-descendents`, which access the Windows Registry directly within the AutoCAD process context and the user's permissions.

Therefore, a policy that blocks the `regedit.exe` editor may prevent a user from opening the graphical Registry editing tool, but it does not necessarily prevent an authorized application from querying the Windows Registry through its own APIs. This PoC demonstrates that distinction in the AutoCAD/AutoLISP context.

This does not mean a universal bypass. Access still depends on normal Windows permissions, application policies, security controls, and what AutoCAD can execute in the environment.

## Out of scope

This project is read-only.

The same conceptual vector could be extended to value changes, value insertion, and Registry key deletion when an authorized application has permission to do so. This repository does not implement, teach, or document that behavior.

Also out of scope: `vl-registry-write`, configuration changes, persistence, control evasion, network exfiltration, and remote exploitation.

## How to use

1. Open AutoCAD in an authorized test environment.
2. Load `EnumeracaoAutoLISP.lsp` through the normal AutoCAD flow, such as `APPLOAD`.
3. The script runs automatically when loaded.
4. Check the report generated on the user's Desktop.

You can also call it manually:

```lisp
(AuditoriaLocal)
(AuditoriaLocalExportaTxt)
(AuditoriaLocalExportaTxtPara "C:\\Temp\\AuditoriaLocal_Relatorio.txt")
```

## Console output

The script ends with an empty `(princ)` to avoid echoing data in the AutoCAD console. The primary export is written to a TXT file.

## Files

- `EnumeracaoAutoLISP.lsp`: main PoC code.
- `EXEMPLO_RELATORIO.txt`: fictional and sanitized example of the exported report.
- `README.md`: Portuguese project documentation.
- `README-EN.md`: English project documentation.

## Limitations

- Does not perform remote exploitation.
- Does not send data over the network.
- Does not modify Windows Registry keys.
- Does not modify AutoCAD variables.
- Does not configure persistence.
- Does not attempt security control evasion.

## Defensive recommendations

- Review `SECURELOAD` and use a restrictive configuration.
- Keep `TRUSTEDPATHS` minimal, specific, and controlled.
- Avoid recursive or network trusted paths when they are not necessary.
- Review `LEGACYCODESEARCH` and `ACADLSPASDOC`.
- Control who can load `.lsp`, `.fas`, `.vlx`, `.arx`, and similar files.
- Use AppLocker, WDAC, EDR, and filesystem permissions where applicable.
- Treat blocking `regedit.exe` as a tool-control measure, not as a complete Windows Registry access boundary.

## References

- Autodesk: [`vl-registry-read`](https://help.autodesk.com/cloudhelp/2017/DEU/AutoCAD-AutoLISP/files/GUID-0B9E26CF-2410-482E-B568-7FE05B9F013C.htm)
- Autodesk: [`vl-registry-descendents`](https://help.autodesk.com/cloudhelp/2024/FRA/AutoCAD-AutoLISP-Reference/files/GUID-3A2A4AA0-8799-4B0A-AD26-443A8B4DD9BE.htm)
- Autodesk: [Windows Registry functions for AutoLISP](https://help.autodesk.com/view/ACD/2027/ENU/?caas=caas%2Fdocumentation%2FACD%2F2014%2FENU%2Ffiles%2FGUID-E3D3DA29-AF63-41D3-865C-39E50FF31596-htm.html)
- Microsoft Learn: [ADMX DisableRegedit](https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-admx-shellcommandpromptregedittools)
- Microsoft / The Old New Thing: [blocking registry editing tools is not a complete Registry access boundary](https://devblogs.microsoft.com/oldnewthing/20241001-22/?p=110330)

## Notice

This material is provided for security study, hardening, and authorized auditing. Do not use it on third-party systems without permission.

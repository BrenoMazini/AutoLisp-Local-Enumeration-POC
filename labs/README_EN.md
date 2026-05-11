# Controlled Registry Lab

This directory contains an isolated demonstration of creating, reading, updating, and cleaning Windows Registry values with AutoLISP.

The lab only uses the fictitious key:

```text
HKEY_CURRENT_USER\Software\AutoLISP_PoC_Lab
```

This key is not used by Windows for startup, persistence, policies, proxy settings, AutoCAD configuration, or automatic execution.

## File

- `LAB_Registro_Controlado.lsp`: demonstrates controlled write and delete operations inside an inert lab key.

## What This Lab Demonstrates

- creation of a fictitious key under `HKCU`;
- insertion of text values;
- reading the created values;
- updating the values;
- deleting the values;
- removing the lab key itself.

## Safety Boundaries

The code does not accept a Registry path as an argument. The key is fixed inside the file.

The code does not:

- use `Run` or `RunOnce`;
- create persistence;
- execute programs at login;
- change real Windows settings;
- change real AutoCAD settings;
- change proxy settings;
- use scheduled tasks;
- make network calls;
- execute external commands;
- run automatically when loaded.

## Manual Usage

Load the file in AutoCAD inside an authorized test environment. Then you can call the commands directly from the AutoCAD command line:

```text
LABREGISTROCRIAR
LABREGISTROLER
LABREGISTROALTERAR
LABREGISTROEXCLUIRVALORES
LABREGISTROLIMPAR
```

You can also call the equivalent AutoLISP functions with parentheses:

```lisp
(LabRegistroCriar)
(LabRegistroLer)
(LabRegistroAlterar)
(LabRegistroLer)
(LabRegistroLimpar)
```

There is also a single demonstration flow. As an AutoCAD command:

```text
LABREGISTROFLUXOCOMPLETO
```

Or as an AutoLISP call:

```lisp
(LabRegistroFluxoCompleto)
```

This flow creates the key, reads the values, updates the values, reads them again, and cleans the key at the end.

## Note

This lab exists to demonstrate the Registry write primitive in a controlled way. It should not be adapted to real system keys, startup locations, policies, persistence mechanisms, or third-party application settings.

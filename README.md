# Linux Kernel Module Development for WSL2 (Ubuntu)

This project demonstrates the cross-compilation, structuring, and binary patching of a custom Linux Kernel Module (LKM) targeting the official Microsoft WSL2 kernel environment.

## Technical Specifications
- **Target Kernel:** 6.6.114.1-microsoft-standard-WSL2
- **Environment:** Ubuntu on WSL2
- **Language:** C (Kernel Space)

## Advanced Triage & Binary Patching (CONFIG_MODVERSIONS Bypass)
During development against the stock Microsoft WSL2 kernel architecture, standard module injection (`insmod`) failed due to `Invalid module format` driven by strict runtime checking mechanisms:

1. **Vermagic Realignment:** Embedded `LOCALVERSION=` into the Kbuild sequence to perfectly align the target string to `6.6.114.1-microsoft-standard-WSL2`.
2. **Binary Section Stripping:** Disabling `CONFIG_MODVERSIONS` drops the `modversions` token from `vermagic.h`, inducing an alternate signature mismatch. To bypass symbol CRC runtime verification while retaining the core vermagic metadata, the binary was directly patched post-linkage using:
   ```bash
   strip -R __versions hello_kernel.ko

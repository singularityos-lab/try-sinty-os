# Contributing to Try Sinty OS

## Rules
- The program stays one file that runs on any distribution: nothing is loaded from the system it runs on.
- Nothing from the network is used before its signature or hash was checked.
- The machine itself belongs to [Sinty Virtualization](https://github.com/singularityos-lab/sinty-virtualization), and what the trial does inside the guest to [the early boot program](https://github.com/singularityos-lab/sinty-initramfs).

GPL-3.0-only; by contributing you agree to the [CLA](CLA.md).

## Device- and environment-specific code

Code that exists only because of a specific device, architecture, firmware or environment must be marked on the line above it:

```
DEVICE-FIX(<scope>): <what breaks without this>
```

- `<scope>` is one of: `arm64`, `x86_64`, `uno-q`, `jetson`, `msm`, `nvidia`, `intel`, `amd`, `no-tpm`, `vm`, `u-boot`, `uefi`. A new scope is added to this list in the same pull request that first uses it.
- The text states what fails on that device without the code, not what the code does.
- Use the comment syntax of the file's language.
- This covers driver names, hardware probes, architecture constants, firmware quirks, boot-chain differences and anything gated on a specific environment.
- A pull request that adds or changes such code without the marker is not merged.
- `git grep -n "DEVICE-FIX("` lists every marker in the repository.

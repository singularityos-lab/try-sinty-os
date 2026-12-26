# Try Sinty OS

One file that downloads Sinty OS and opens it in a window. Nothing is
installed, no account is needed, and what you do inside is forgotten when you
close it.

```sh
chmod +x try-sinty-os
./try-sinty-os
```

It needs an x86_64 Linux computer with virtualization turned on, a Wayland
session, 4 GB of memory and 2 GB of free disk space.

## What it does

1. Reads the release feed at `updates.sinty.dev` and checks that it was signed
   with the key the program carries.
2. Downloads the system in blocks into `~/.local/share/try-sinty-os`, checking
   the hash of each. A download that was interrupted goes on from where it
   stopped, and later starts download only a newer release.
3. Starts the system in a virtual machine of its own, with
   [Sinty Virtualization](https://github.com/singularityos-lab/sinty-virtualization)
   on KVM. The image is read-only, and the changes stay in memory.

The machine reaches the internet through the connection of the computer, as any
other program does. Nothing outside can open a connection to it.

## Options

- `--channel NAME`: the release channel, `canary` unless given
- `--memory MIB`: the memory of the machine, half of the computer's and at most
  4096 unless given
- `--control DIR`: a directory other programs drive the machine through
- `--remove`: delete what was downloaded

## Build

The Foundation SDK and podman, or another engine named by `CONTAINER_ENGINE`:

```sh
(cd try-sinty-os && foundation package update . --compiler "$(command -v foundationc)")
sh scripts/static.sh out/try-sinty-os
```

`scripts/pictures.py` writes `src/pictures.fn` from the logo and the Inter font
(SIL Open Font License 1.1).

## License

GPL-3.0-only, see [LICENSE](LICENSE). Contributions under the [CLA](CLA.md).

## Use of Generative AI

Maintainers may use generative AI tools as assistants while working on Try
Sinty OS. Non-trivial assisted commits disclose the tool, model, and scope
of the work.

AI tools may assist with code comments, documentation, repetitive code, and issue triage. Maintainers make project decisions and review every assisted change before it is merged.

Use these trailers for non-trivial assisted commits:

```plain
Assisted-by: <tool>:<model-version>
AI-Scope: <what the tool generated and the prompt or a short prompt summary>
```

Single-line completions, renames, and formatting changes do not need trailers.

Coding agents must also follow [AGENTS.md](AGENTS.md) before changing files,
creating commits, or opening pull requests.

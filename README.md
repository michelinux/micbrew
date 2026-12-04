# Intel Homebrew bottles

[![Sequoia](https://img.shields.io/github/actions/workflow/status/michelinux/micbrew/bottle.yml?label=Sequoia)](https://github.com/michelinux/micbrew/actions/workflows/bottle.yml)
[![Tahoe](https://img.shields.io/github/actions/workflow/status/michelinux/micbrew/bottle-tahoe.yml?label=Tahoe)](https://github.com/michelinux/micbrew/actions/workflows/bottle-tahoe.yml)
[![formulae](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fmichelinux%2Fmicbrew%2Fmain%2Fformulae.json&query=%24.length&label=formulae)](formulae.json)

This project aims at providing precompiled Intel Homebrew bottles for large packages that would otherwise take hours to build when installed from source code.

### Context

Since September 2026, Homebrew has stopped building precompiled bottles for Intel Macs, and new versions of macOS only work on ARM CPUs, aka Apple Silicon.

One can still install Homebrew _bottles_ on Intel Macs, but they need to be built from source code. A new version of `llvm` may take several hours. Keeping a developer machine updated becomes challenging.

Despite that, many Intel Macs are stubbornly insisting on working perfectly fine and will be receiving security updates until 2028.

### Installation

Run:

```bash
curl -fsSL https://raw.githubusercontent.com/michelinux/micbrew/main/setup.sh | /bin/bash
```

then open a new terminal and start :beer: `brew`ing.

> [!important]
>
> You need to be signed in to download the bottles, as they are published as GitHub Actions Artifacts. Remember to run `gh auth login`.

### How it works

The micbrew wrapper downloads bottles into a temporary directory, verifies their SHA-256 checksum, and **passes the `.bottle.tar.gz` path directly to `/usr/local/bin/brew`**. The handoff is an explicit local-file install. Homebrew pours the bottle under the original `homebrew/core` formula name and writes its normal install receipt. micbrew then deletes the temporary download.

The project has two parts.

- **GitHub Actions builds the bottles.** Scheduled workflows check the core formulae in `formulae.json` for missing Intel Sequoia and Tahoe builds. They compile the formula, test that Homebrew can install the resulting bottle, and upload it as a GitHub Actions artifact.
- **The local `brew` wrapper picks the bottle.** Setup puts the `brew` wrapper first on your `PATH`. When you run something like `brew install llvm`, the wrapper asks real Homebrew for the current stable formula metadata and looks for an unexpired artifact matching the version, revision, source metadata, and macOS version. It also dry-runs Homebrew’s install plan and installs matching micbrew bottles for pending dependencies first, using `--as-dependency`.

> [!NOTE]
>
> For the moment there is no self-update for the script, but you can update it by just rerunning the `curl` command above.

#### The fallback mechanism

If there’s no micbrew match, a normal named install or upgrade uses a compatible official Homebrew bottle when available and builds from source otherwise.

You can deactivate the fallback mechanism for single bottles by adding them to your `~/.local/share/micbrew/current/bottle-only.txt` file. The wrapper will stop if no precompiled version of that bottle is available. Currently it contains `go`.

#### Available precompiled bottles

The list of all available packages is in [`formulae.json`](formulae.json). It does not contain all the bottles available through `brew` because the aim here is not to provide ***all*** precompiled bottles, but to save time. Hence here you will find **only the packages that take a long time to compile** and their dependencies.

For example, `llvm` takes many hours to compile, and the compilation often fails and needs to start again. Other small packages that would take a couple of minutes to compile will still be installed from source code on your machine.

#### How builds are made

The GitHub Builders run every 8 hours for each version of macOS (Sequoia and Tahoe). At each run they:

- Identify which formulae have been updated in Homebrew
- Build a dependency tree for the formulae that need building
- Build the formulae in waves: each wave only builds packages that already have all their dependencies satisfied by previous waves.

GitHub provides 5 concurrent runners for free on public repositories. When a single run takes longer than 8 hours, the next run is skipped.

Built bottles are retained as GitHub Actions artifacts for 90 days. Once an artifact expires, the next scheduled run automatically treats it as missing and rebuilds it—even if the formula version has not changed—starting a fresh 90-day retention window.

### Contribution

#### Testing

I only have access to one Intel machine running Sequoia.

If you are running macOS Tahoe on Intel, please do get in touch.

#### Adding a Package

If you need a new package, consider the following:

1. Is it a package that takes a long time to build?
2. Is it a dependency (direct or indirect) for another package that takes a long time to build?

If you answered **yes** to one of the two questions, feel free to submit a PR to add it to [`formulae.json`](formulae.json), open an Issue or send me a message on [Twitter](https://x.com/michelinux) or [Bluesky](https://bsky.app/profile/socc.io).

### Some More Context

#### A timeline

* With the release of version 7, Homebrew stopped building new precompiled packages ("bottles") for Intel Macs starting **13 September 2026**. 
* Apple also stopped new releases of macOS for Intel architecture ***one day later*** with the release of Golden Gate. 
* Older versions of macOS will continue to receive security updates for three years from their original release date. This means that there will be Intel Macs still officially supported by Apple until **September 2028**.
* We can expect that GitHub will continue to provide, depending on their kind heart:
  * Intel Sequoia builders `macos-15-intel` until September 2027
  * Intel Tahoe builders `macos-26-intel` until September 2028
* However, Homebrew plans to remove Intel support in or after September 2027. [^1]

#### Is it really worth it?

Yes, even just for my single machine. However, if we take [Apple’s macOS Tahoe compatibility list](https://support.apple.com/en-us/122867) (skipping Sequoia for simplicity), there are 4 Intel models—not many—which should account for ~7M machines shipped. As the good Mike McQuaid estimates, 2% to 4% of Mac users are also using Homebrew. [^2]

That means that there are at least a hundred thousand machines (between 140K and 280K) that could benefit from prebuilt Intel packages.

[^1]: [Homebrew support tiers](https://docs.brew.sh/Support-Tiers). One could say that Homebrew is more Catholic than the Pope.

[^2]: The full estimate is available in [estimates.md](estimates.md).

### Tools

#### Monitor wave builds

Run [bin/micbrew-watch](bin/micbrew-watch) to watch the latest workflow run grouped by wave in the current terminal pane (pass a run ID, `--interval N`, or `--once` as needed). It uses `gh` and requires an active GitHub CLI login (`gh auth login`), and works for any signed-in GitHub user on this public repository:

```sh
./bin/micbrew-watch
```

#### Check package status

Run [bin/micbrew-status](bin/micbrew-status) to see which configured formulae have an up-to-date bottle and which are behind Homebrew—grouped by currently building/queued in an active run, failed, outdated, or not built yet (pass `--os sequoia|tahoe`, `--behind`, `--available`, or `--json` as needed). It uses `gh` (`gh auth login`) and works for any signed-in GitHub user on this public repository:

```sh
./bin/micbrew-status
```

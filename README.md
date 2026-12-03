# Intel Homebrew bottles

This project aims at providing precompiled Intel Homebrew bottles for large packages that would otherwise take hours to build when installed from source code.

### Context

Starting September 2026, Homebrew has stopped building precompiled bottles for Intel Macs and new versions of macOS only works on ARM CPUs, aka Apple Silicon.

Once can still install Homebrew _bottles_ on Intel Macs, but they need to be built from source code. A new version of `llvm` may take several hours. Keeping a developer machine updated become challenging. 

Despite that, many Intel Macs are stubbornly insisting into working perfectly fine and wiil be receiving security updates until 2028.

### Installation

Run:

```bash
curl -fsSL https://raw.githubusercontent.com/michelinux/micbrew/main/setup.sh | /bin/bash
```

then open a new terminal and start :beer: `brew`ing.

> [!important]
>
> You need to be signed in to downloads the bottles, as they are published as Github Actions Artifacts. Remember to run `gh auth login`.

### How it works

The micbrew wrapper downloads bottles into a temporary directory, verifies theirSHA-256 checksum, and **passes the `.bottle.tar.gz` path directly to `/usr/local/bin/brew`**. The handoff is an explicit local-file install. Homebrew pours the bottle under the original `homebrew/core` formula name and writes its normal install receipt. micbrew then deletes the temporary download.

The project has two parts.

- **GitHub Actions builds the bottles.** Scheduled workflows check the core formulae in `formulae.json` for missing Intel Sequoia and Tahoe builds. They compile the formula, test that Homebrew can install the resulting bottle, and upload it as a GitHub Actions artifact.
- **The local `brew` wrapper picks the bottle.** Setup puts the `brew` wrapper first on your `PATH`. When you run something like `brew install llvm`, the wrapper asks real Homebrew for the current stable formula metadata and looks for an unexpired artifact matching the version, revision, source metadata, and macOS version. It also dry-runs Homebrew’s install plan and installs matching micbrew bottles for pending dependencies first, using `--as-dependency`.

> [!NOTE]
>
> For the moment there is no self update of the script, but you can do it by just rerunning the `curl` command above.

#### The fallback mechanism

If there’s no micbrew match, a normal named install or upgrade uses a compatible official Homebrew bottle when available and builds from source otherwise.

You can deactivate the fallback mechanism for single bottles by adding them to your `~/.local/share/micbrew/current/bottle-only.txt` file. The wrapper will stop if no precompiled version of that bottle is available. Currently it contains `go`.

#### Available precompiled bottles

The list of all available packages is in [`formulae.json`](formulae.json). It does not contain all the bottles available through `brew` because the aim here is not to provide ***all*** precompiled bottles, but to save time. Hence here you will find **only the packages that take long time to compile** and their dependencies.

For example `llvm` takes many hours to compile, the compilation often fails and needs to start again. Other small packages that would take a couple of minutes to compile, will still be installed from source code on your machine.

#### How builds are made

The Github Builders run every 8 hours for each version of macOS (Sequoia and Tahoe). At each run they:

- Identify which formulae have been updated in Homebrew
- Build a dependency tree for the formulae that need building
- Build the formulae in waves: each wave only builds packages that already have all their dependecies satisfied by previous waves.

Github provides for free 5 concurrent runners on public repositories. When a single run takes longer than 8 hours, the next run is skipped.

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

* With the release of version 7, Homebrew has stopped building new precompiled packages ("bottles") for Intel Macs starting **13 September 2026**. 
* Apple also stopped new releases of macOS for Intel architecture ***one day later*** with the release of Golden Gate. 
* Older versions of macOS will continue to receive security updates for three years since the original release date. This means that there will be Intel Macs still officially supported by Apple until **September 2028**. In stopping the support two years earlier for those computers.
* We can expect that Github will continue to provide, depending on their kind heart:
  * Intel Sequoia builders `macos-15-intel` until September 2027
  * Intel Tahoe builders `macos-26-intel` until September 2028
* However, Homebrew is plans to remove Intel support in or after September 2027 [^1]

#### Is it really worth?

Yes, even just for my single machine. However, if we take the [Apple’s macOS Tahoe compatibility list](https://support.apple.com/en-us/122867) (skip Sequoia for simplicity), there are 4 Intel models, not many which should account for ~7M machines shipped. As the good Mike McQuaid estimates, 2% to 4% of Mac users are also using Homebrew. [^1]

That means that there are at least a hundred thousand machines (between 140K and 280K) that could benefit from prebuilt Intel packages.

Apple’s macOS Tahoe compatibility lista quick estimate puts that there are 

[^1]: [Homebrew support tiers](https://docs.brew.sh/Support-Tiers). One could say that Homebrew is more Catholic than the Pope.

[^2]: The full estimate is available in [estimates.md](estimates.md).

### Tools

#### Monitor wave builds

Run [bin/micbrew-watch](bin/micbrew-watch) to watch the latest workflow run grouped by wave in the current terminal pane (pass a run ID, `--interval N`, or `--once` as needed). It uses `gh` and requires an active GitHub CLI login (`gh auth login`), and works for any signed-in GitHub user on this public repository:

```sh
./bin/micbrew-watch
```

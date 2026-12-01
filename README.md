# Intel Homebrew bottles

This project aims at providing precompiled Intel Homebrew bottles for large packages that would otherwise take hours to build when installed from source code.

## Context

Starting September 2026, Homebrew has stopped building precompiled bottles for Intel Macs and new versions of macOS only works on ARM CPUs, aka Apple Silicon.

Once can still install Homebrew _bottles_ on Intel Macs, but they need to be built from source code. A new version of `llvm` may take several hours. Keeping a developer machine updated become challenging. 

Despite that, many Intel Macs are stubbornly insisting into working perfectly fine and wiil be receiving security updates until 2028.

## Installation

Run:

```bash
curl -fsSL https://raw.githubusercontent.com/michelinux/micbrew/main/setup.sh | /bin/bash
```

then open a new terminal, and just start :beer: `brew`ing.

## How it works

### On your Mac

The `setup.sh` installs a `brew` wrapper that whenever you run `brew install` or `brew upgrade` will:

1. use a precompiled bottle if that exist for same package and same version
2. _fallback_ to the local compilation if there is no precompiled package is available.

This ensure a transparent behaviour: if the package is not there, just behaves like the _normal_ `brew`, so that you can continue updating even if packages stop compiling for any reason. 

> [!NOTE]
>
> For the moment there is no self update of the script, but you can do it by just rerunning the `curl` command above.

### How builds are made

* [ ] Explain the Github Builders
* [ ] Explain the waves

## Contribution

### Testing

I only have access to one Intel machine, and especially I can only run Sequoia on this machine. 

If you have a Tahoe machine for example, please do get in touch.

### Adding a Package

If you need a new package, consider the following:

1. Is it a package that takes a long time to build?
2. Is it a dependency (direct or indirect) for another package that takes a long time to build?

If you answered **yes** to one of the two questions, feel free to submit a PR to add it into the `formulae.json` file. Or just open an issue. Or send me a message on Twitter or Bluesky.

* [ ] Add link to my twitter
* [ ] add link to my bluesky
* [ ] reinstall bluesky on my mobile

### Some More Context

#### A timeline

With the release of version 7, Homebrew has stopped building new precompiled packages ("bottles") for Intel Macs starting 13 September 2026. Apple also stopped new releases of macOS for Intel architecture one day _later_ with the release of Golden Gate. However older versions of macOS will continue to receive security updates for three years since the original release date. This means that there will be Intel Macs still officially supported by Apple until September 2028. In stopping the support two years earlier for those computers, one could say that Homebrew has been more Catholic than the Pope.

albeit their Security one day *later* (in that regard, one could say that Homebrew has been more Catholic than the Pope.

Despite that, Intel Macs have stubbornly continued to work, and thanks to the amazing work of 

Build official `homebrew/core` formulae on GitHub Actions and install the resulting Homebrew bottles on Intel macOS 15 Sequoia with Homebrew in `/usr/local`. GitHub's standard `macos-15-intel` runner is free for public repositories. [GitHub runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners)

* [ ] Add that Sequoia will continue to build on Github until September 2027
* [ ] Add that Tahoe _should_ be built until September 2028. But that all depends on the good heart of Github.

#### How many Intel Macs could run macOS Tahoe?

An estimated **9–10 million** Intel Macs that can officially run macOS Tahoe 26
shipped worldwide, with a rough range of **7–12 million**. The estimate counts
shipments over the models’ lifetimes. The number still in use is unknown.

Apple lists four eligible Intel models.
[Apple’s macOS Tahoe compatibility list](https://support.apple.com/en-us/122867)

- MacBook Pro (16-inch, 2019)
- MacBook Pro (13-inch, 2020, four Thunderbolt 3 ports)
- iMac (Retina 5K, 27-inch, 2020)
- Mac Pro (2019)

| Calendar year | All Mac shipments | Estimated eligible Intel Mac shipments |
| ------------- | ----------------: | -------------------------------------: |
| 2019          |      19.4 million |                        0.3–0.6 million |
| 2020          |      22.6 million |                            4–6 million |
| 2021          |      29.0 million |                            2–4 million |
| 2022          |      27.0 million |                        0.4–1.2 million |
| 2023          |      23.2 million |                        0.1–0.5 million |

Canalys estimates total Mac shipments. The eligible ranges apply assumed model
shares to those totals based on how long the models were on sale. For 2019, the
16-inch MacBook Pro and Mac Pro launched late in the year. For 2020, the estimate
assumes the four eligible models accounted for about 18–27% of Mac shipments.
TrendForce projected 15.5 million MacBook shipments that year, and Apple
attributed most of its fiscal 2020 Mac revenue growth to the MacBook Pro. The
share attributable to these four models remains the largest uncertainty.
[Canalys 2019–20](https://canalys-prod-public.s3.eu-west-1.amazonaws.com/static/press_release/2021/CanalysGlobal-PC-market-Q4-2020.pdf)
· [Canalys 2021](https://canalys.com/static/press_release/2022/1722929869Canalys_PR-_Global-PC_Shipments-Q4-2021.pdf)
· [Canalys 2022–23](https://www.prnewswire.com/news-releases/global-pc-market-returns-to-growth-in-q4-2023-according-to-canalys-302031756.html)
· [Apple’s 2019 launches](https://www.apple.com/newsroom/2019/11/apple-introduces-16-inch-macbook-pro-the-worlds-best-pro-notebook/)
· [TrendForce’s 2020 forecast](https://www.trendforce.com/presscenter/news/20201112-10549.html)
· [Apple’s 2020 annual report](https://www.sec.gov/Archives/edgar/data/320193/000032019320000096/aapl-20200926.htm)

The estimated share falls as Apple silicon models replace the Intel lineup.
Apple introduced the M1 Pro and M1 Max MacBook Pros in October 2021, retired the
27-inch iMac in March 2022, and switched the Mac Pro to Apple silicon in June
2023.
[MacBook Pro launch](https://www.apple.com/newsroom/2021/10/apple-unveils-game-changing-macbook-pro/)
· [27-inch iMac discontinuation](https://www.macrumors.com/2022/03/08/apple-discontinues-27-inch-imac/)
· [Mac Pro launch](https://www.apple.com/newsroom/2023/06/apple-unveils-new-mac-studio-and-brings-apple-silicon-to-mac-pro/)



These numbers get a slightly larger because of the temeraries that are extending the life of even older machines thank to the [OpenCore Legacy Patcher](https://dortania.github.io/OpenCore-Legacy-Patcher/).

### 

## How common is Homebrew on Macs?

A rough estimate is **2–4%**, with **3%** as a midpoint. In 2025, Homebrew
project lead Mike McQuaid estimated 5–10 million relatively active Homebrew
users. Asymco estimated that about 250 million Macs were in use in 2026.
Dividing those estimates gives the range above. The numerator includes Linux
users, and the denominator counts devices, so the ratio only approximates the
share of Mac users who use Homebrew.
[McQuaid’s estimate](https://mikemcquaid.com/interviews/homebrew-and-macos-package-management-with-mike-mcquaid/)
· [Asymco’s Mac installed-base estimate](https://asymco.com/2026/04/13/monday-notes-neo-still-sinking-in/)

## Scheduled builds

On the default branch of a GitHub repository with Actions enabled, the workflow checks the stable formulae listed in [formulae.json](formulae.json) daily at 05:23 UTC. The list includes `go` and `llvm`. Add or remove canonical `homebrew/core` names to control which packages GitHub builds. A formula builds when there is no live bottle artifact for the current stable source and formula revision. Failed builds retry at the next check, and expired artifacts can be rebuilt.

GitHub can disable scheduled workflows in public repositories after 60 days
without repository activity. See: [GitHub schedule documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).

To build immediately, open **Actions > Build an Intel Homebrew bottle > Run workflow**. Enter a canonical core formula name such as `openssl@4` for a one-off build. Leave the field empty to run the configured list.

The workflow skips formulae that already have a live bottle artifact up front
and topologically sorts the remaining formulae into dependency waves
([lib/plan-waves.py](lib/plan-waves.py)), ordering each wave longest-build-first
using recent job durations so shared dependencies (such as `z3`, `llvm`, and
`rust`) and slow builds start first. Dispatching a single formula also pulls in
any missing transitive dependencies tracked in [formulae.json](formulae.json) in
earlier waves.
The workflow builds each stable formula from the core checkout on the runner.
Before building, it checks the repository's live GitHub bottle artifacts and
pours any exact-version dependency bottles (along with any available upstream
Homebrew bottles), falling back to source builds only for remaining
dependencies that lack both.
When a formula is already pre-installed on the runner (such as `openssl@3`), it
installs dependencies and fetches the source before uninstalling the existing
keg and clearing Homebrew's tool-selection cache, so runner tools linked
against that formula do not break downloads.
For LLVM it uses Homebrew's ordinary source-build settings, which omit
profile-guided and link-time optimization so the build can fit within GitHub's
six-hour job limit. [GitHub Actions limits](https://docs.github.com/en/actions/reference/limits)
For `python@*` formulae it removes preinstalled `Python.framework` symlinks in
`/usr/local/bin` for that version so Homebrew can link the built and verified
bottle cleanly. Before building any formula that does not declare `gettext` or
`gdbm` as a dependency, it unlinks those pre-installed libraries from
`/usr/local` so builds do not pick up undeclared runtime linkage.
It then pours the bottle back into Homebrew, checks dynamic linking, and for
LLVM compiles and runs a small C program before uploading the bottle.

After a build succeeds, download and extract the versioned bottle from the run's
**Artifacts** section. GitHub requires you to sign in for this download. The
workflow requests 90 days of retention.
[Downloading workflow artifacts](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts)

### Monitor wave builds

Run [bin/micbrew-watch](bin/micbrew-watch) to watch the latest workflow run
grouped by wave in the current terminal pane (pass a run ID, `--interval N`, or
`--once` as needed). It uses `gh` and requires an active GitHub CLI login
(`gh auth login`), and works for any signed-in GitHub user on this public
repository:

```sh
./bin/micbrew-watch
```

To open it in a separate Rex split pane beside your current pane (or in a new
tab with `rex window new`):

```sh
rex split -s "$REX_SESSION" -b "$REX_BLOCK" --split=right --ratio 40 \
  --label Waves --focus=false --keep-open -- ./bin/micbrew-watch
```

## Install the bottle

### Automatic selection

On Intel macOS Sequoia with Homebrew in `/usr/local`, run the setup command to
install the wrapper under `~/.local/share/micbrew` and add it to your Zsh or
Bash startup file. Setup installs `gh` and `jq` if needed. GitHub requires
you to sign in to download Actions artifacts, so setup prompts you to sign in
if you run it in a terminal without an active GitHub CLI login.

```sh
curl -fsSL https://raw.githubusercontent.com/michelinux/micbrew/main/setup.sh | /bin/bash
```

Open a new terminal to use the wrapper. Run the same setup command again to
update it. If you're working from a checkout, you can activate that copy in
your current shell with `export PATH="$PWD/bin:$PATH"` from the project directory.

```sh
brew update
brew install llvm
```

`brew update` refreshes Homebrew's metadata and reports matching GitHub bottles
for outdated installed formulae. `brew install` and `brew upgrade` prefer a
verified GitHub bottle matching the current stable source and revision.
If there is no match, a named formula install or upgrade uses an upstream
bottle when one is available and builds from source otherwise. A bare
`brew upgrade` tries matching GitHub bottles before the usual Homebrew upgrade.
The wrapper also checks Homebrew's plan for dependencies due to be installed or
upgraded. It installs exact-version GitHub matches with Homebrew's
`--as-dependency` flag and lets Homebrew resolve the remaining dependencies.
Formulae in `bottle-only.txt` require a verified GitHub bottle. Their
pending dependencies can use matching GitHub or upstream bottles. If a
required bottle is missing, the wrapper stops before starting a local build.
Use `brew reinstall llvm` to replace a local build of the same version.
Explicit options and local archive paths go straight to Homebrew.

### Manual download

From inside the extracted artifact directory, verify the SHA-256 checksum and
install the archive.

```sh
shasum -a 256 -c SHA256SUMS && HOMEBREW_DEVELOPER=1 brew install ./llvm--*.sequoia.bottle.tar.gz
```

If the same version is already installed and you want to replace it with this
bottle, use the same command with `reinstall`. LLVM is keg-only.
Invoke it with `"$(brew --prefix llvm)/bin/clang"`.

The archive installs under the original core formula name and version, with a
Homebrew receipt. Homebrew still resolves dependencies normally, so a missing
dependency can require its own source build or compatible bottle.
[Homebrew bottle documentation](https://docs.brew.sh/Bottles)

Homebrew plans to remove Intel support in or after September 2027.
[Homebrew support tiers](https://docs.brew.sh/Support-Tiers)

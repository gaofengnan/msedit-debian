![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/msedit-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/msedit-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/msedit-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/msedit-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/msedit-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>Microsoft Edit for Debian
   </p>
</h1>
<p align="center">
 A simple terminal text editor for simple needs, installed as msedit.
</p>

# Microsoft Edit for Debian

> Fork of [dariogriffo/msedit-debian](https://github.com/dariogriffo/msedit-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [Microsoft Edit](https://github.com/microsoft/edit)
hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz)

Edit is a simple editor for simple needs. It pays homage to the classic
MS-DOS Editor, with a modern interface and input controls similar to VS Code:
menus (F10), mouse support, find and replace (with regular expressions) and
syntax highlighting. It is meant for people who don't know modal editors.

**The package and the command are `msedit`.** Upstream's binary is called
`edit`, which would clash with `/usr/bin/edit` from Debian's mailcap package;
like Arch, Fedora and Homebrew (and as upstream recommends to packagers),
this package installs it as `/usr/bin/msedit`, with no `edit` alias. The man
page is `msedit(1)`, and a desktop entry (`com.microsoft.edit.desktop`) opens
it in a terminal. Neither Debian nor Ubuntu ship Edit.

**Find and replace need ICU.** Edit loads the ICU library at runtime
(dlopen) by a file name fixed when it is compiled. Upstream's prebuilt Linux
binaries ask for the unversioned `libicuuc.so`, which only `libicu-dev`
provides, so search would not work with the normal runtime library. This
package is instead compiled from upstream's tag once per suite, against that
suite's ICU (as Fedora does), and depends on it:

| Suite | ICU package |
|---|---|
| Bookworm | libicu72 |
| Trixie | libicu76 |
| Forky, Sid | libicu78 |
| Jammy | libicu70 |
| Noble | libicu74 |
| Questing | libicu76 |
| Resolute, Stonking | libicu78 |

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All supported distributions
- arm64 (aarch64) - All supported distributions

Upstream publishes Linux binaries for x86_64 and aarch64 only, so there are
no i386, armhf or riscv64 packages. Each release is compiled here natively on
amd64 and arm64 runners with a pinned stable Rust and upstream's
Cargo.lock, one package per suite and architecture
(`msedit_<version>-<build>~<suite>_<arch>.deb`), each from that suite's
source package. Edit has no update check or telemetry.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Edit source code, see
[microsoft/edit](https://github.com/microsoft/edit).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y msedit
```

### Manual Installation

1. Download the `.deb` for your distribution release and architecture from
   the [Releases](https://github.com/gaofengnan/msedit-debian/releases) page
   (`~trixie_amd64`, `~noble_amd64_ubu`...).
2. Install it with apt, so the dependencies are pulled in:

```sh
sudo apt install ./msedit_<version>~<suite>_<arch>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

The build runs in Docker and compiles natively, so build each architecture
on a host of that architecture.

```sh
./build.sh <msedit_version> <build_version> [suite...]
# Example: ./build.sh 2.1.0 1            # every suite, this host's architecture
# Example: ./build.sh 2.1.0 1 trixie     # one suite
```

`build_src.sh` creates each suite's source package; `build_debian.sh`
compiles one suite's `.deb` from it, and `test_deb.sh <deb> <suite>` installs it
in a clean container with only the runtime ICU, then opens a file in tmux and
searches it.

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to Edit itself. This repo is only for _unofficial_ Debian packaging.

![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/flux-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/flux-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/flux-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/flux-debian)

<h1>
   <p align="center">
     <a href="https://fluxcd.io/"><img src="https://github.com/dariogriffo/flux-debian/blob/main/flux-logo.svg" alt="Flux Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/flux-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>flux for Debian
   </p>
</h1>
<p align="center">
 flux is the command-line interface for Flux CD: bootstrap GitOps on a Kubernetes cluster and manage its sources, Kustomizations and Helm releases.
</p>

# flux for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for the [Flux CD CLI](https://github.com/fluxcd/flux2/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (ARMv7) - All distributions (built from upstream's `linux_arm` binary, GOARM=7)

These are the Linux architectures upstream publishes. There are no i386,
armel, ppc64el, s390x or riscv64 packages.

> ℹ️ Upstream's repository is called `flux2`; the package and the command are
> both **`flux`**. Bash, zsh and fish completions are generated from the
> binary (`flux completion <shell>`) and included.

flux is a statically linked Go binary. Its only dependency is
`ca-certificates`, for TLS connections to the Kubernetes API, Git hosts and
OCI registries. It reaches the cluster through your kubeconfig, like kubectl;
kubectl itself is not required. flux has no self-updater: updates come
through apt (`flux check` may mention a newer release; install it with apt).

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Flux source code, see
[flux2](https://github.com/fluxcd/flux2/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-flux-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-flux-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/flux-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y flux
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/flux-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <flux_version> <build_version> <architecture>
# Example: ./build.sh 2.10.2 1 arm64
```

### Build for all architectures
```sh
./build.sh <flux_version> <build_version> all
# Example: ./build.sh 2.10.2 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to flux. This repo is only for _unofficial_ Debian packaging.

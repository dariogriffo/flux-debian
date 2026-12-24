#!/bin/sh
# Generate flux's shell completions into a package root.
#
# Usage: gen-completions.sh <flux-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream ships none in its release
# tarballs; "flux completion <shell>" prints cobra's scripts.
set -eu

FLUX=$1
ROOT=$2

# Keep anything flux might write (kubeconfig lookups, caches) out of the
# builder's home.
FAKE_HOME=$(mktemp -d)
trap 'rm -rf "$FAKE_HOME"' EXIT
run() {
    HOME="$FAKE_HOME" XDG_CACHE_HOME="$FAKE_HOME/.cache" XDG_CONFIG_HOME="$FAKE_HOME/.config" \
        KUBECONFIG="$FAKE_HOME/kubeconfig" "$FLUX" "$@"
}

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

run completion bash > "$BASH_DIR/flux"
run completion zsh  > "$ZSH_DIR/_flux"
run completion fish > "$FISH_DIR/flux.fish"

# Fail loudly if the output is empty or not what the shells expect.
grep -q '__start_flux flux$' "$BASH_DIR/flux"
grep -q '^#compdef flux$' "$ZSH_DIR/_flux"
grep -q '^complete -c flux ' "$FISH_DIR/flux.fish"

chmod 644 "$BASH_DIR/flux" "$ZSH_DIR/_flux" "$FISH_DIR/flux.fish"

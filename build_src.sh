#!/bin/bash
set -euo pipefail

FLUX_VERSION=$1
BUILD_VERSION=$2

if [ -z "$FLUX_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <flux_version> <build_version>"
    echo "Example: $0 2.10.2 1"
    exit 1
fi

PACKAGE_NAME="flux"
ORIG_TARBALL="${PACKAGE_NAME}_${FLUX_VERSION}.orig.tar.gz"
BUILD_DIR="${PACKAGE_NAME}-${FLUX_VERSION}"

echo "Creating the source package for flux ${FLUX_VERSION}-${BUILD_VERSION}..."

# A rebuild of an upstream version already released here (a +N build bump)
# must ship the very same orig tarball: the pool holds one per upstream
# version and reprepro refuses a different one, and nothing guarantees the
# archive download is byte-identical next time. Reuse the earlier release's copy.
if [ ! -f "$ORIG_TARBALL" ]; then
    for ((b = BUILD_VERSION - 1; b >= 1; b--)); do
        if wget -q "https://github.com/dariogriffo/flux-debian/releases/download/${FLUX_VERSION}%2B${b}/${ORIG_TARBALL}" -O "$ORIG_TARBALL"; then
            echo "  Reusing $ORIG_TARBALL from release ${FLUX_VERSION}+${b}"
            break
        fi
        rm -f "$ORIG_TARBALL"
    done
fi

# Download upstream source tarball (shared .orig.tar.gz across all distributions).
# Upstream tags carry a "v" prefix, which GitHub strips from the archive's top
# level directory; the repository is called flux2, so the archive extracts as
# flux2-<version>/. It is used byte-for-byte with no repacking (dpkg-source
# ignores the orig tarball's top directory name).
if [ ! -f "$ORIG_TARBALL" ]; then
    echo "Downloading upstream source from GitHub..."
    wget -q "https://github.com/fluxcd/flux2/archive/refs/tags/v${FLUX_VERSION}.tar.gz" -O "$ORIG_TARBALL"
    echo "  Downloaded $ORIG_TARBALL"
else
    echo "  Using existing $ORIG_TARBALL"
fi

build_source_package() {
    local FULL_VERSION="${FLUX_VERSION}-${BUILD_VERSION}~griffo"

    echo "  Building source package ${FULL_VERSION}..."

    # Clean and recreate build directory from orig tarball
    rm -rf "$BUILD_DIR" "flux2-${FLUX_VERSION}"
    tar -xf "$ORIG_TARBALL"
    # GitHub archives extract as flux2-<version>/; the source package is flux.
    mv "flux2-${FLUX_VERSION}" "$BUILD_DIR"

    # Copy Debian packaging directory
    cp -r debian "$BUILD_DIR/"

    # Generate the changelog (overwrites placeholder)
    cat > "$BUILD_DIR/debian/changelog" << EOC
flux (${FULL_VERSION}) stable; urgency=medium

  * New upstream release ${FLUX_VERSION}.

 -- Dario Griffo <dariogriffo@gmail.com>  $(date -R)
EOC

    # Build source package (.dsc + .debian.tar.xz); reuses existing .orig.tar.gz
    dpkg-source -b "$BUILD_DIR"

    rm -rf "$BUILD_DIR"
    echo "    ${FULL_VERSION}"
}

echo ""
# One source package for every suite, as with the binaries (see build_debian.sh).
build_source_package

echo ""
echo "Source packages created successfully!"
echo ""
echo "Generated files:"
ls -la "${PACKAGE_NAME}_"*.dsc "${PACKAGE_NAME}_"*.orig.tar.gz "${PACKAGE_NAME}_"*.debian.tar.xz 2>/dev/null || true

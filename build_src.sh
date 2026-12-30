#!/bin/bash
# Creates one source package per suite (msedit_<ver>-<build>~<suite>.dsc and
# .debian.tar.xz), all sharing one msedit_<ver>.orig.tar.gz. build_debian.sh
# compiles each suite's .deb from its own .dsc.
#
# edit dlopen()s ICU by a file name fixed at compile time. Upstream's own
# binaries ask for the unversioned libicuuc.so, which only libicu-dev
# provides, so each suite is compiled against its own ICU soname
# (libicuuc.so.70 ... .78) and depends on that libicuNN: one build per
# suite. The source packages only differ in debian/changelog.
#
# Usage: ./build_src.sh <msedit_version> <build_version> [suite...]
set -euo pipefail

msedit_VERSION=${1:-}
BUILD_VERSION=${2:-}
if [ -z "$msedit_VERSION" ] || [ -z "$BUILD_VERSION" ]; then
    echo "Usage: $0 <msedit_version> <build_version> [suite...]"
    echo "Example: $0 2.1.0 1"
    exit 1
fi
shift 2

SUITES=("$@")
[ ${#SUITES[@]} -gt 0 ] || SUITES=(bookworm trixie forky sid jammy noble questing resolute stonking)

PACKAGE_NAME="msedit"
UPSTREAM_REPO="microsoft/edit"
ORIG_TARBALL="${PACKAGE_NAME}_${msedit_VERSION}.orig.tar.gz"
BUILD_DIR="${PACKAGE_NAME}-${msedit_VERSION}"

# A rebuild of an upstream version already released here (a +N build bump)
# must ship the very same orig tarball: the pool holds one per upstream
# version and reprepro refuses a different one, and nothing guarantees the
# archive download is byte-identical next time. Reuse the earlier release's copy.
if [ ! -f "$ORIG_TARBALL" ]; then
    for ((b = BUILD_VERSION - 1; b >= 1; b--)); do
        if wget -q "https://github.com/gaofengnan/msedit-debian/releases/download/${msedit_VERSION}%2B${b}/${ORIG_TARBALL}" -O "$ORIG_TARBALL"; then
            echo "  Reusing $ORIG_TARBALL from release ${msedit_VERSION}+${b}"
            break
        fi
        rm -f "$ORIG_TARBALL"
    done
fi

# Upstream's release assets are prebuilt binaries only (linked for the
# unversioned ICU name): build from the tagged source instead.
if [ ! -f "$ORIG_TARBALL" ]; then
    echo "Downloading upstream source from GitHub..."
    wget -q "https://github.com/${UPSTREAM_REPO}/archive/refs/tags/v${msedit_VERSION}.tar.gz" -O "$ORIG_TARBALL"
    echo "  Downloaded $ORIG_TARBALL"
else
    echo "  Using existing $ORIG_TARBALL"
fi

build_source_package() {
    local suite=$1
    local FULL_VERSION="${msedit_VERSION}-${BUILD_VERSION}~${suite}"

    echo "  Building source package ${FULL_VERSION}..."

    rm -rf "$BUILD_DIR" "edit-${msedit_VERSION}"
    tar -xf "$ORIG_TARBALL"
    mv "edit-${msedit_VERSION}" "$BUILD_DIR"
    if [ ! -f "$BUILD_DIR/Cargo.lock" ] || ! grep -q "^version = \"${msedit_VERSION}\"" "$BUILD_DIR/crates/edit/Cargo.toml"; then
        echo "❌ Unexpected upstream source: no Cargo.lock, or crates/edit/Cargo.toml is not version ${msedit_VERSION}"
        exit 1
    fi

    cp -r debian "$BUILD_DIR/"

    cat > "$BUILD_DIR/debian/changelog" << EOF2
msedit (${FULL_VERSION}) ${suite}; urgency=medium

  * New upstream release ${msedit_VERSION}, built against ${suite}'s ICU.

 -- Fengnan Gao <gao.fengnan@gmail.com>  $(date -R)
EOF2

    dpkg-source -b "$BUILD_DIR"
    rm -rf "$BUILD_DIR"
}

for suite in "${SUITES[@]}"; do
    build_source_package "$suite"
done

echo ""
ls -la "${PACKAGE_NAME}_"*.dsc "${PACKAGE_NAME}_"*.orig.tar.gz "${PACKAGE_NAME}_"*.debian.tar.xz

#!/bin/bash
set -euo pipefail
cap=$(sysctl -n kern.hv_support || echo unavailable)
echo "kern.hv_support=$cap"
support=$(swift -e 'import Virtualization; print(VZVirtualMachine.isSupported)')
echo "VZVirtualMachine.isSupported=$support"
if [[ "$cap" != 1 || "$support" != true ]]; then
  echo 'Apple Container skipped. Guest virtualization unavailable.' | tee -a "$GITHUB_STEP_SUMMARY"
  exit 0
fi
if [[ $(sw_vers -productVersion | cut -d. -f1) -lt 26 ]]; then
  echo "Guest virtualization available, macOS 26 required for the container smoke test." >> "$GITHUB_STEP_SUMMARY"
  exit 0
fi
cd "$RUNNER_TEMP"
curl --fail --location --retry 2 -o signed.pkg https://github.com/apple/container/releases/download/1.7.1/container-1.7.1-installer-signed.pkg
echo 'b6739caf3d47ca53a78f1a7edf32521420a75c7941838c3cefa75f30b80f5a97  signed.pkg' | shasum -a 256 -c -
pkgutil --check-signature signed.pkg
sudo installer -pkg signed.pkg -target /
export PATH="/usr/local/bin:$PATH"
container system start --enable-kernel-install
container run --rm alpine:3.22 uname -m
echo 'Apple Container started a Linux guest.' >> "$GITHUB_STEP_SUMMARY"

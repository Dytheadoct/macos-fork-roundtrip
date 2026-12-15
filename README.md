# macOS resource fork round-trip

This test extracts a synthetic AppleDouble ZIP with ditto on a local macOS volume. It checks all 16 resource forks, runs the included universal Mach-O reader and compares 641 outputs to expected SHA-256 digests. One volume exercises a fork larger than 1 MiB.

Run `bash check.sh` on macOS with APFS. The supplied reader is a binary test fixture without Developer ID notarization. The test only reads the archive and writes to a temporary directory.

The manual workflow uses a standard public macOS runner. A separate CI step checks whether Virtualization.framework can run a guest. On a capable hosted runner only, it installs a checksum-pinned signed Apple Container package and runs a disposable Alpine guest. No artifacts or caches are uploaded.

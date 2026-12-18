# Bundle audit evidence

The [observed-bundle](observed-bundle/) directory contains a
**non-final audit snapshot** taken from the release-candidate app on
December 18, 2026 (UTC). It contains no app executable, capture data, or
artwork. It is evidence for follow-up, not an approval to distribute that app.

The files were copied byte-for-byte as follows:

- `vendor-sboms/`: seven SPDX JSON documents supplied in the PySide6 and
  Shiboken6 package metadata inside the app's Python archive. These documents
  declare their own `CC0-1.0` data license. They describe the vendors' package
  metadata; they are not a verified bill of materials for the whole app.
- `license-files/in-python-archive/`: license files found in package metadata
  inside that archive, retaining their archive paths.
- `license-files/unpacked-runtime/`: license files found in top-level unpacked
  package metadata directories in the app's Python runtime.
- `SHA256SUMS`: SHA-256 of each copied file, calculated after extraction.

Not every bundled component supplied a license file in those locations, and
the search did not enumerate all native libraries or Qt/Chromium components.
Some vendor SBOM records refer to Python bindings with names similar to the
underlying Qt frameworks; do not assume they settle the framework's license.
The new app must be rebuilt, inventoried, and checked independently. See the
[third-party inventory](../../THIRD_PARTY_NOTICES.md) and
[publication checklist](../PUBLICATION_CHECKLIST.md).

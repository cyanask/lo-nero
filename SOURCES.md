# Corresponding source · L.O.- Nero 26.8.0.3-nero.3

This independent macOS arm64 distribution combines the LibreOffice 26.8.0.3 binary release, its Simplified Chinese language pack and the customizations from [cyanask/lo-nero at v26.8.0.3-nero.1](https://github.com/cyanask/lo-nero/tree/v26.8.0.3-nero.1), with new artwork and a compact recent-document layout for nero.3. The distribution is not published or supported by The Document Foundation.

## Source code for this version

- The accompanying LO-Nero-26.8.0.3-nero.3-source.zip contains the complete customization source, including the native Start Center component, both edited SAL C++ files, a patch against the original, packaging scripts, editable toolbar, menu, localization, configuration and theme resources.
- [LibreOffice core 26.8.0.3](https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3/src/libreoffice-26.8.0.3.tar.xz) · SHA-256 42116e256933aa575974e420ffa04f7cd7096f4b7ca5d0907ddeaf2a07f68f94 · upstream commit bce0998afefdbc355585ca324285661a2170ba77.
- [Translations](https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3/src/libreoffice-translations-26.8.0.3.tar.xz) · [Help](https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3/src/libreoffice-help-26.8.0.3.tar.xz) · [Dictionaries](https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3/src/libreoffice-dictionaries-26.8.0.3.tar.xz) at the matching release.
- Unmodified external projects are listed with versions and hashes in download.lst in that core archive. Sources are available at [the TDF source mirror](https://dev-www.libreoffice.org/src/). The upstream build uses ./autogen.sh and make fetch. See the repository's BUILD.md for the smaller SAL build used here.
- [Original Apple silicon DMGs](https://downloadarchive.documentfoundation.org/libreoffice/old/26.8.0.3/mac/aarch64/) are only needed when reconstructing the app from the customization source. Checksums are in upstream/images.sha256.

The covered code and modifications are available under [MPL 2.0](https://www.mozilla.org/MPL/2.0/). See NOTICE.md, the upstream license files and individual source headers for exceptions and third-party terms. If a source link stops working, report it at https://github.com/cyanask/lo-nero/issues indicating the release tag and filename.

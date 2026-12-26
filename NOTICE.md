# L.O.- Nero · Independent macOS distribution

Modified by cyanask on 2026-12-13. Icon, wordmark and the Start Center list revised on 2026-12-26. Based on LibreOffice 26.8.0.3. Copyright © 2000–2026 LibreOffice contributors. LibreOffice and the LibreOffice marks belong to The Document Foundation. This project is independent of The Document Foundation. No endorsement, affiliation or trademark license is implied.

## Changes from the upstream product

- Two SAL C++ files adapt macOS resource lookup and read buffering for small cached icons. The original file headers are retained. The full edited versions and the exact changes are in src/sal and patches.
- The local Start Center component (src/startcenter/recentlist.cxx) delegates to the original LibreOffice BackingComp and adapts only the recent-document view using the corresponding LibreOffice headers. It is distributed under MPL 2.0. Templates and file-opening behavior remain native.
- A custom application identity, an independent configuration directory, a Chinese compact interface, toolbars and a white and black app icon. The personal settings and documents of the packager are not part of this distribution.
- Modified installation resources include the files in overlay, the Sfx Chinese catalog, localized aliases, UI font preferences, the startup and vendor configuration, Finder identifiers and application signing. The Launch Services environment keeps Python from writing bytecode into the application. The splash screen and crash dumps are turned off in this build. The archive is ad hoc signed and has not been notarized by Apple.
- The distribution includes LibreOffice’s upstream LICENSE, LICENSE.html, NOTICE and CREDITS.fodt under Contents/Resources. Open the app’s license information to read the upstream licenses. The source repository also carries the upstream LICENSE and NOTICE in the upstream folder.

## License information

The customizations of covered code and the build scripts are provided under the Mozilla Public License 2.0, with existing copyright notices and licenses preserved. See the accompanying SOURCES.md for access to the corresponding source. The top-level LICENSE is the MPL 2.0 text. The upstream product also includes components under other terms. Individual licenses take precedence for those components.

The Sifr and Sifr Dark icon themes are the work of the LibreOffice Sifr contributors. [Upstream icons](https://github.com/LibreOffice/core/tree/bce0998afefdbc355585ca324285661a2170ba77/icon-themes/sifr) and the adaptations in themes (Track Changes, start-center symbols and wordmarks, both color variants) are distributed under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). The upstream LICENSE includes the full terms. Modifications to these themes are not endorsed by their creators.

Provided without warranty to the extent permitted by applicable law. Use the releases and issue tracker at https://github.com/cyanask/lo-nero for this distribution.

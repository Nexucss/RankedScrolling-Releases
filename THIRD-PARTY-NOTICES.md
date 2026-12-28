# Third-party notices

Ranked Scrolling © Ranked Scrolling authors. All rights reserved. The Ranked Scrolling
packages are free to download and use; their own source code is not public.

The packages include the following third-party components, each under its own license.

## Qt 6

- Used by: the app and the server (bundled as separate libraries: `Qt6*.dll` / `libQt6*.so`, plugins).
- License: GNU Lesser General Public License v3 (LGPLv3). https://www.gnu.org/licenses/lgpl-3.0.html
- Source code: https://download.qt.io/official_releases/qt/ (Qt version listed in each release).
- The Qt libraries are dynamically linked and can be replaced by a compatible build of the
  same Qt version.

## Qt WebEngine (Chromium)

- Used by: the PC app's Scroll tab (the TikTok, Instagram and YouTube sites of the player's
  own accounts).
- Qt WebEngine is under the LGPL v3; it contains Chromium, whose components are under the BSD
  license and other open-source licenses. The full list ships with Qt WebEngine and is
  available at https://doc.qt.io/qt-6/qtwebengine-licensing.html.

## QuickJS (quickjs-ng)

- Used by: yt-dlp, which needs a JavaScript runtime for YouTube (`qjs` / `qjs.exe`, shipped
  with the PC app and downloaded by servers).
- License: MIT. Source code: https://github.com/quickjs-ng/quickjs

## FFmpeg

- Used by: the app (video playback through Qt Multimedia, and `ffmpeg` / `ffmpeg.exe`
  used by yt-dlp to merge audio and video).
- License: GNU Lesser General Public License v2.1 or later (LGPL build, without GPL
  components). https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html
- Source code: https://ffmpeg.org/download.html. The bundled `ffmpeg` executable comes from
  the LGPL builds of https://github.com/BtbN/FFmpeg-Builds (build scripts and sources listed there).

## yt-dlp

- Used by: the app, to fetch videos from TikTok, Instagram, YouTube and other sites.
- License: The Unlicense (public domain). https://github.com/yt-dlp/yt-dlp/blob/master/LICENSE
- Source code: https://github.com/yt-dlp/yt-dlp

## SQLite

- Used by: the server (database).
- License: public domain. https://www.sqlite.org/copyright.html

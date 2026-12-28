<p align="center"><img src="icon.png" width="128" alt="Ranked Scrolling"></p>

<h1 align="center">Ranked Scrolling</h1>

<p align="center">
Send your best TikToks, Reels and Shorts to your friends.<br>
They react with any emoji, and you climb from <b>Bronze</b> to <b>Diamond</b>.
</p>

<p align="center">
<a href="https://github.com/Nexucss/RankedScrolling-Releases/releases/latest"><b>⬇ Download the latest version</b></a>
</p>

This page only hosts the installers and guides. Pick the file for your system in the
[latest release](https://github.com/Nexucss/RankedScrolling-Releases/releases/latest):

| You want to… | System | File |
|---|---|---|
| **Play** | Windows 10/11 (64-bit) | `RankedScrolling-<version>-windows-x64-setup.exe` |
| **Play** | Linux (64-bit) | `RankedScrolling-<version>-linux-x64.tar.gz` |
| **Play** | Android 9+ | `RankedScrolling-<version>-android.apk` |
| **Play** | iPhone (iOS 16+) | `RankedScrolling-<version>-ios.ipa` (with Sideloadly, see below) |
| **Host a server** | Windows 10/11 (64-bit) | `rs-server-<version>-windows-x64.zip` |
| **Host a server** | Linux (64-bit) | `rs-server-<version>-linux-x64.tar.gz` |

---

## Installing the app

### Windows

1. Download `RankedScrolling-<version>-windows-x64-setup.exe` and open it.
2. If Windows shows *"Windows protected your PC"*, click **More info → Run anyway**
   (the installer is not code-signed yet).
3. That's it: a progress bar, then Ranked Scrolling starts. Its icon is on your desktop
   and in the Start menu. No administrator rights are needed, and the video playback tools
   (yt-dlp and ffmpeg) are included.

To update, run the installer of the new version: it replaces the old one and keeps your
account and settings. To uninstall: *Settings → Apps → Ranked Scrolling → Uninstall*.

### Linux

```bash
tar xzf RankedScrolling-<version>-linux-x64.tar.gz
cd RankedScrolling-<version>-linux-x64
./install.sh
```

Ranked Scrolling now shows up on your desktop and in your application menu. Everything is installed in your
home folder (no root needed). To update, do the same with the new version. To uninstall:
`~/.local/share/ranked-scrolling/install.sh --uninstall`.

Works on recent distributions (Ubuntu 22.04+, Debian 12+, Fedora 36+, Arch…) with
X11 or Wayland. Video playback tools (yt-dlp and ffmpeg) are included.

### Android

1. On your phone, download `RankedScrolling-<version>-android.apk` and open it.
2. Android asks to allow installing apps from your browser (or file manager): allow it, then
   tap **Install**. If Play Protect warns about an unknown app, tap **More details →
   Install anyway** (the app isn't on the Play Store).

Updates: install the APK of the new version the same way; your account is kept.
Needs Android 9 or newer.

### iPhone

The app isn't on the App Store: you install it yourself with a free Apple ID and a Windows PC
(or a Mac), using **Sideloadly**. Apple limits apps installed this way to **7 days**: after
that, plug the phone in and install it again (your account is kept).

1. On the PC: install **iTunes** and **iCloud** from Apple's website (not the Microsoft
   Store versions), then [Sideloadly](https://sideloadly.io).
2. Download `RankedScrolling-<version>-ios.ipa` on the PC.
3. Plug the iPhone in with a cable, unlock it and tap **Trust** on the phone.
4. In Sideloadly: drop the `.ipa` in, type your Apple ID, click **Start** (it may ask for
   your Apple ID password and a code: it's only sent to Apple).
5. On the iPhone: *Settings → Privacy & Security → Developer Mode* → on (the phone
   restarts). Then *Settings → General → VPN & Device Management* → your Apple ID →
   **Trust**.
6. Open Ranked Scrolling. On first launch, allow **Local Network** access if your server
   is on your home network.

Tip: in Sideloadly, tick *Automatically refresh* (with the PC on and on the same Wi-Fi) so you
don't have to re-install every week.

### Videos on phones

Swipe up and down through the videos your friends sent, like in TikTok. The server keeps a
copy of each video, so it starts instantly in full quality (the next ones are downloaded
ahead). When it has none, the video plays in the platform's own player (YouTube, TikTok,
Instagram…); some videos only offer an **Open in …** button, which opens the official app.

### Scroll: your own feeds, mixed (PC and phones)

The **Scroll** tab mixes your own TikTok, Instagram and YouTube feeds, with nothing but the
videos: no comments, no shop, no other tabs. Connect the apps you want (**+ TikTok**, …: you
log in on the app's own page, Ranked Scrolling never sees your passwords), then pick which
ones to scroll with the buttons at the top; one app alone works too.

- **Like** likes the video on the platform itself, **Send** sends it to your friends without
  leaving the feed, **Share** / **Copy link** gives you its link.
- **PC**: wheel or ↑ ↓ for the next video, Space to pause, L like, S send, M sound. Google
  refuses logins inside apps: for YouTube, log in in your usual browser and use **Import
  from my browser** in the login window.
- **Phones**: swipe like in TikTok, tap a video for its sound or to pause it. YouTube can
  also be used **without an account**.

These sites don't offer this officially: if one changes its pages, Scroll may need an
app update to keep working with it.

### Notifications

- **Phones**: install the free **ntfy** app (App Store / Google Play), then in Ranked Scrolling
  go to **Profile → Notifications → Turn on → Subscribe in the ntfy app**. You're notified of
  new videos, messages, reactions and friend requests when the app isn't open.
- **PCs**: notifications appear while the window is in the background. Closing the window
  keeps the app in the system tray (right-click its icon → **Quit** to stop it); this can be
  turned off in Profile → Notifications.

### First launch

1. Pick **Sign up**, choose a username and a password. The app connects to the main server
   (`wss://rs.kyneprojects.com`) by default.
2. Add your friends (**Friends** tab) with their username: they must be on the same server.

Playing on another server (one a friend hosts): on the login screen, open **+ Server** and type
its address, for example `192.168.1.20` or `wss://ranked.example.com`. Leave the field empty to
go back to the main server. Each server has its own accounts, friends and leaderboard.

### Updates

The app checks this page for new versions. When one is out, a banner offers to download
it. You can also check from **Profile → About**.

---

## Hosting a server

Anyone can host a Ranked Scrolling server for their friends, on Windows or Linux. It
is very light (about 30 MB of RAM) and never stores videos, only links.

**→ [Server setup guide](SERVER-GUIDE.md)**

---

## How ranking works

| Rank     | LP needed |
|----------|-----------|
| Bronze   | 0 |
| Silver   | 300 |
| Gold     | 900 |
| Platinum | 1800 |
| Diamond  | 3000 |

When a friend reacts to a video you sent them (any emoji), you earn **+10 LP**, and they
earn +2 LP. No reaction, no change. But if more than 5 of your videos in a row get no
reaction within 10 hours, each extra one costs you 5 LP: send gems, not spam!

---

Ranked Scrolling is free to download and use. Its source code is not public.
Third-party components and their licenses: [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

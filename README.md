# Stremflix for Android (unofficial)

An unofficial Android port of [stremflix-rs](https://github.com/theoneand33/stremflix-rs) by theoneand33, a Rust client for Stremio addons. This port is not affiliated with the original developer or with Stremio.

> **Status: early test build.** Expect bugs. It's made for phones; Android TV isn't supported yet.

## What's different from the desktop app

- Touch scrolling and Android back button
- Layout adjusted for phone screens
- Paste button for addon URLs
- Search suggestions while typing
- Built-in video playback with libmpv

## Install

1. Download `stremflix.apk` from the [Releases](../../releases) page.
2. Open it on your phone and allow installing from that source.

Needs a 64-bit (arm64) phone with Android 8.0 or newer.

When updating, uninstall the old version first. This removes your settings and library stored in the app.

## Known limitations

- Video is decoded in software, so high-resolution files may stutter.
- The status bar is hidden throughout the app.
- Paste only works for the addon URL box.
- The mini player and separate player window are turned off on Android.
- This is a debug build. Think twice before signing in to an account you care about.

## Using it

The app includes no content. You choose which addons to install, and you're responsible for only streaming what you have the right to watch. Torrent streams show your IP address to other people sharing the file.

## Building

GitHub Actions builds the APK on every push, using [`.github/workflows/android.yml`](.github/workflows/android.yml). Download it from the run's **Artifacts**.

## Credits and license

- Original app: [theoneand33/stremflix-rs](https://github.com/theoneand33/stremflix-rs)
- Video libraries (libmpv and FFmpeg) from [mpv-android](https://github.com/mpv-android/mpv-android)

Licensed under GPL-3.0, the same as the original. See [LICENSE](LICENSE).

The Android changes were written with help from AI assistants and are only lightly tested.

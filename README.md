<p align="center">
  <img src="docs/icon.svg" width="96" alt="Settle Lockscreen icon">
</p>

# Settle Lockscreen

**Settle Lockscreen** plays a video behind the GNOME lock screen. After you unlock, it keeps moving for a moment, slows to a stop, and the frame it stopped on becomes your wallpaper. The next lock carries on from there.

🇩🇪 [Deutsche Version](README.de.md) · 🔧 [Details](docs/details.md) · 🌊 [Original project](https://github.com/uofm-matt/settle-lockscreen)

> **Fork** of [uofm-matt/settle-lockscreen](https://github.com/uofm-matt/settle-lockscreen), which did the hard part.
> Tested on Fedora 45 with GNOME 51 and a MacBook Pro 13" 2020 (A2251).

| Light | Dark |
|---|---|
| ![Lock screen in the light style: a river by day](docs/screenshots/day.jpg) | ![Lock screen in the dark style: the same river at night](docs/screenshots/night.jpg) |

## What this fork adds

| Feature | What it does | In the original? |
|---|---|---|
| **Clear lock screen** | Sets how much of GNOME's blur and darkening stays, separately behind the clock and behind the password | Offered in [pull request 1](https://github.com/uofm-matt/settle-lockscreen/pull/1) |
| **Day and night** | Plays a second video in the dark style, with its own wallpaper and its own position | Offered in [pull request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Works with Blur my Shell** | Shows the video even when Blur my Shell's lock screen blur is on. While Settle has a video to play, its own blur settings apply there | Offered in [pull request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Play to the end** | After unlock, the video slows down at the end of the clip instead of a few seconds later, wherever it happens to be. After a login with the login screen set up, it plays on over the desktop until then | Offered in [pull request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Login screen in both styles** | The login screen starts in the style last used, and its own switch changes the video | Offered in [pull request 3](https://github.com/uofm-matt/settle-lockscreen/pull/3) |

Without changes in the preferences, the extension looks and works like the original.

## Install

You need GNOME 50 or 51 with GDM, and mpv:

```bash
sudo dnf install mpv
curl -LO https://github.com/mordu646/settle-lockscreen/releases/latest/download/settle-lockscreen-mordu.zip
gnome-extensions install --force settle-lockscreen-mordu.zip
```

Log out and back in, then:

```bash
gnome-extensions enable settle-lockscreen@uofm-matt.github.io
```

- **It takes the place of the original.** Both have the same ID, so only one can be installed, and your settings stay.
- **There are no automatic updates.** New versions are on the [releases page](https://github.com/mordu646/settle-lockscreen/releases). If you install the original from extensions.gnome.org again, it replaces this one.
- **If an MP4 clip stays black,** Fedora's own mpv may be missing the codec. A WebM clip works without extra packages, or use the codecs from [RPM Fusion](https://rpmfusion.org/Howto/Multimedia).
- **From the source:** clone this repository, run `tools/pack.sh` and install the zip it makes.

## Usage

1. Open the preferences: in Extension Manager or the Extensions app, or with `gnome-extensions prefs settle-lockscreen@uofm-matt.github.io`.
2. Choose a **Video** and, if you like, a **Video in the dark style**.
3. Click **Make the first frame the wallpaper**. This replaces your wallpaper.
4. Set **Blur behind the clock** and **Darkening behind the clock** to 0. The video is then clear until you type your password.
5. Turn on **Play to the end** if the video should stop only where the clip ends.
6. Lock with <kbd>Super</kbd>+<kbd>L</kbd>.

<p align="center">
  <img src="docs/screenshots/preferences.png" width="480" alt="The preferences window">
</p>

### On the login screen too

The video can also play on GDM's login screen after a restart. The original has the code for this, and this fork adds a script for Fedora that sets it up. It needs `ffmpeg` (`sudo dnf install ffmpeg-free`) and `unzip`:

```bash
curl -LO https://github.com/mordu646/settle-lockscreen/releases/latest/download/settle-lockscreen-login-setup.zip
unzip settle-lockscreen-login-setup.zip
cd settle-lockscreen-login
sudo tools/login-screen.sh install /path/to/clip.mp4 /path/to/dark-clip.mp4
```

The second video is for the dark style and can be left out. The login screen shows the style you last used. If you switch the style there, the video changes, and your desktop takes the style over.

This installs the extension system-wide and sets your own copy aside. Signing in takes a few seconds longer, because the video slows to a stop first. With **Play to the end** it then plays on over the desktop to the end of the clip. To undo it, run `sudo tools/login-screen.sh remove` in the same folder. More in [the login screen's notes](docs/login-screen.md).

### Good to know

- **No video included:** any file mpv can play works. The [details](docs/details.md#where-to-get-a-video) name sources for free clips.
- **Changing between light and dark:** if the style changes while the screen is locked, the other video takes over. If it changes afterwards, you see that style's last frame until the next lock.
- **Battery:** mpv runs only while the screen is locked and for a few seconds after, or with **Play to the end** for up to a little over the clip's length. On the MacBook it used about 6% of one CPU core and 155 MB for a 1080p H.264 clip.

## Troubleshooting

**The video does not show.** Look at **Status** in the preferences, which says why.

**"Make the first frame the wallpaper" does nothing.** Choose a video first.

**The password screen is too blurred.** Lower **Blur behind the password**, for example to 5. 100 is GNOME's own strength.

**A short pause at unlock.** GNOME reloads your extensions at that moment. With Blur my Shell and Dash2Dock Lite it was about 0.13 seconds here. We tried holding the video still meanwhile, but it gained next to nothing, so it is not in this fork.

**Something else?** Please open an issue in the [original project](https://github.com/uofm-matt/settle-lockscreen/issues) if it happens there too.

## Remove

```bash
gnome-extensions uninstall settle-lockscreen@uofm-matt.github.io
```

Choose another wallpaper before you delete `~/.local/share/settle-lockscreen`, because the current one is stored there.

<details>
<summary><b>What was tested, and what was not</b></summary>

- **On the MacBook:** locking and unlocking in the light and the dark style, with no errors from the extension or mpv in the system log. Also restarts and sign-ins with the login screen set up, in the dark style and with its style switch.
- **In a separate GNOME 51 shell with virtual monitors:** two monitors, enabling the second one while locked, locking again during the slow-down, and changing the style while locked. The same with Blur my Shell's lock screen blur on.
- **Play to the end:** in the same shell with a 20-second clip, also locking again while the video plays on, and after a simulated login.
- **Not tested:** real external monitors, and GNOME 50. ESLint and shellcheck have not been run on the changes.

</details>

## License

[GPL-2.0-or-later](LICENSE) © uofm-matt, changes by mordu.

The pictures `day.jpg`, `night.jpg` and `preferences.png` show an animated adaptation of the [Fedora 42 wallpaper](https://fedoraproject.org/wiki/Design) by the Fedora Design Team, and are under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). This fork is not affiliated with the Fedora Project.

---
by **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)

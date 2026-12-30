<p align="center">
  <img src="docs/icon.svg" width="96" alt="Symbol von Settle Lockscreen">
</p>

# Settle Lockscreen

**Settle Lockscreen** spielt ein Video hinter dem Sperrbildschirm von GNOME ab. Nach dem Entsperren läuft es kurz weiter, wird langsamer und bleibt stehen. Das letzte Bild wird dein Hintergrund, und beim nächsten Sperren geht es dort weiter.

🇬🇧 [English version](README.md) · 🔧 [Details (englisch)](docs/details.md) · 🌊 [Originalprojekt](https://github.com/uofm-matt/settle-lockscreen)

> **Fork** von [uofm-matt/settle-lockscreen](https://github.com/uofm-matt/settle-lockscreen), von dort kommt der schwierige Teil.
> Getestet unter Fedora 45 mit GNOME 51 auf einem MacBook Pro 13" 2020 (A2251).

| Hell | Dunkel |
|---|---|
| ![Sperrbildschirm im hellen Stil: ein Fluss am Tag](docs/screenshots/day.jpg) | ![Sperrbildschirm im dunklen Stil: derselbe Fluss bei Nacht](docs/screenshots/night.jpg) |

## Was dieser Fork ergänzt

| Funktion | Was sie macht | Im Original? |
|---|---|---|
| **Klarer Sperrbildschirm** | Legt fest, wie viel von GNOMEs Unschärfe und Abdunklung bleibt, getrennt für Uhr und Passwortfeld | Angeboten in [Pull Request 1](https://github.com/uofm-matt/settle-lockscreen/pull/1) |
| **Tag und Nacht** | Spielt im dunklen Stil ein zweites Video ab, mit eigenem Hintergrund und eigener Position | Angeboten in [Pull Request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Verträgt sich mit Blur my Shell** | Zeigt das Video auch, wenn in Blur my Shell der „Sperrbildschirm“ an ist. Solange Settle ein Video zu spielen hat, gelten dort die Unschärfe-Einstellungen von Settle | Angeboten in [Pull Request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Bis zum Ende laufen** | Nach dem Entsperren wird das Video erst am Ende des Clips langsamer statt nach ein paar Sekunden mitten in der Bewegung. Nach dem Anmelden mit eingerichtetem Anmeldebildschirm läuft es bis dahin auf dem Desktop weiter | Angeboten in [Pull Request 2](https://github.com/uofm-matt/settle-lockscreen/pull/2) |
| **Anmeldebildschirm in hell und dunkel** | Der Anmeldebildschirm startet im zuletzt benutzten Stil, und der Schalter dort wechselt das Video | Angeboten in [Pull Request 3](https://github.com/uofm-matt/settle-lockscreen/pull/3) |

Solange du in den Einstellungen nichts änderst, verhält sich die Erweiterung wie das Original.

## Installieren

Du brauchst GNOME 50 oder 51 mit GDM und mpv:

```bash
sudo dnf install mpv
curl -LO https://github.com/mordu646/settle-lockscreen/releases/latest/download/settle-lockscreen-mordu.zip
gnome-extensions install --force settle-lockscreen-mordu.zip
```

Ab- und wieder anmelden, dann:

```bash
gnome-extensions enable settle-lockscreen@uofm-matt.github.io
```

- **Sie ersetzt das Original.** Beide haben dieselbe Kennung, darum kann nur eine installiert sein. Deine Einstellungen bleiben.
- **Automatische Updates gibt es nicht.** Neue Fassungen stehen bei den [Releases](https://github.com/mordu646/settle-lockscreen/releases). Installierst du das Original von extensions.gnome.org neu, ersetzt es diese hier.
- **Bleibt ein MP4-Clip schwarz,** fehlt Fedoras mpv vielleicht der Codec. Ein WebM-Clip geht ohne weitere Pakete, oder du nimmst die Codecs von [RPM Fusion](https://rpmfusion.org/Howto/Multimedia).
- **Aus dem Quellcode:** dieses Repository klonen, `tools/pack.sh` ausführen und das entstandene ZIP installieren.

## Benutzen

Das Einstellungsfenster ist auf Englisch.

1. Die Einstellungen öffnen: im Erweiterungs-Manager, in der App „Erweiterungen“ oder mit `gnome-extensions prefs settle-lockscreen@uofm-matt.github.io`.
2. Bei **Video** einen Clip wählen und, wenn du magst, einen zweiten bei **Video in the dark style**.
3. **Make the first frame the wallpaper** anklicken. Das ersetzt deinen Hintergrund.
4. **Blur behind the clock** und **Darkening behind the clock** auf 0 stellen. Dann ist das Video klar, bis du dein Passwort eingibst.
5. **Play to the end** einschalten, wenn das Video erst am Ende des Clips stehen bleiben soll.
6. Mit <kbd>Super</kbd>+<kbd>L</kbd> sperren.

<p align="center">
  <img src="docs/screenshots/preferences.png" width="480" alt="Das Einstellungsfenster">
</p>

### Auch auf dem Anmeldebildschirm

Das Video kann nach einem Neustart auch auf dem Anmeldebildschirm von GDM laufen. Der Code dafür stammt aus dem Original, dieser Fork ergänzt ein Skript, das es unter Fedora einrichtet. Es braucht `ffmpeg` (`sudo dnf install ffmpeg-free`) und `unzip`:

```bash
curl -LO https://github.com/mordu646/settle-lockscreen/releases/latest/download/settle-lockscreen-login-setup.zip
unzip settle-lockscreen-login-setup.zip
cd settle-lockscreen-login
sudo tools/login-screen.sh install /pfad/zum/clip.mp4 /pfad/zum/dunklen-clip.mp4
```

Das zweite Video ist für den dunklen Stil und kann wegfallen. Der Anmeldebildschirm zeigt den Stil, den du zuletzt benutzt hast. Schaltest du ihn dort um, wechselt das Video, und dein Desktop übernimmt den Stil.

Das installiert die Erweiterung systemweit und legt deine eigene Kopie beiseite. Das Anmelden dauert ein paar Sekunden länger, weil das Video erst ausläuft. Mit **Play to the end** läuft es danach auf dem Desktop bis zum Ende des Clips weiter. Rückgängig machst du es mit `sudo tools/login-screen.sh remove` im selben Ordner. Mehr dazu in den [Notizen zum Anmeldebildschirm (englisch)](docs/login-screen.md).

### Gut zu wissen

- **Kein Video dabei:** Es geht jede Datei, die mpv abspielt. Quellen für freie Clips stehen in den [Details](docs/details.md#where-to-get-a-video).
- **Wechsel zwischen hell und dunkel:** Wechselt der Stil im gesperrten Zustand, übernimmt das andere Video. Wechselt er danach, siehst du bis zum nächsten Sperren das letzte Bild dieses Stils.
- **Akku:** mpv läuft nur im gesperrten Zustand und ein paar Sekunden danach, mit **Play to the end** bis etwas länger als ein Durchlauf des Clips. Auf dem MacBook brauchte es für einen Clip in 1080p (H.264) etwa 6 % eines CPU-Kerns und 155 MB.

## Wenn etwas nicht klappt

**Das Video erscheint nicht.** Unter **Status** in den Einstellungen steht der Grund.

**„Make the first frame the wallpaper“ tut nichts.** Wähle zuerst ein Video.

**Beim Passwort ist es zu unscharf.** Stelle **Blur behind the password** niedriger, zum Beispiel auf 5. 100 ist GNOMEs eigene Stärke.

**Eine kurze Pause beim Entsperren.** GNOME lädt in diesem Moment deine Erweiterungen neu. Mit Blur my Shell und Dash2Dock Lite waren es hier etwa 0,13 Sekunden. Wir haben versucht, das Video so lange anzuhalten. Das brachte fast nichts und ist deshalb nicht im Fork.

**Etwas anderes?** Wenn es auch im Original passiert, melde es bitte [dort](https://github.com/uofm-matt/settle-lockscreen/issues).

## Entfernen

```bash
gnome-extensions uninstall settle-lockscreen@uofm-matt.github.io
```

Wähle einen anderen Hintergrund, bevor du `~/.local/share/settle-lockscreen` löschst, denn dort liegt der aktuelle.

<details>
<summary><b>Was getestet ist und was nicht</b></summary>

- **Auf dem MacBook:** Sperren und Entsperren im hellen und im dunklen Stil, ohne Fehler der Erweiterung oder von mpv im Systemprotokoll. Dazu Neustarts und Anmeldungen bei eingerichtetem Anmeldebildschirm, im dunklen Stil und mit dem Umschalter dort.
- **In einer getrennten GNOME-51-Shell mit virtuellen Monitoren:** zwei Monitore, Zuschalten des zweiten im gesperrten Zustand, erneutes Sperren während des Auslaufens und Stilwechsel im gesperrten Zustand. Dasselbe auch mit eingeschaltetem „Sperrbildschirm“ in Blur my Shell.
- **Play to the end:** in derselben Shell mit einem Clip von 20 Sekunden, auch mit erneutem Sperren, während das Video noch läuft, und nach einer nachgestellten Anmeldung.
- **Nicht getestet:** echte externe Monitore und GNOME 50. ESLint und Shellcheck liefen für die Änderungen nicht.

</details>

## Lizenz

[GPL-2.0-or-later](LICENSE) © uofm-matt, Änderungen von mordu.

Die Bilder `day.jpg`, `night.jpg` und `preferences.png` zeigen eine animierte Bearbeitung des [Hintergrunds von Fedora 42](https://fedoraproject.org/wiki/Design) vom Fedora Design Team und stehen unter [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/deed.de). Dieser Fork gehört nicht zum Fedora-Projekt.

---
von **mordu** · [wiki.mordulab.bid](https://wiki.mordulab.bid)

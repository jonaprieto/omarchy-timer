# Omarchy Timer

[![Version](https://img.shields.io/github/v/tag/jonaprieto/omarchy-timer?label=version&sort=semver)](https://github.com/jonaprieto/omarchy-timer/tags)
[![Omarchy plugin](https://img.shields.io/badge/Omarchy-plugin-ff9e0f)](https://omarchy.org)
[![Built with QML](https://img.shields.io/badge/built%20with-QML-41cd52?logo=qt&logoColor=white)](https://doc.qt.io/qt-6/qtqml-index.html)

A countdown timer for the [Omarchy](https://omarchy.org) bar.

<img src="screenshot.png" alt="The timer card, with 18:42 left on a 25 minute timer" width="405">

## Install

```bash
omarchy plugin add https://github.com/jonaprieto/omarchy-timer.git --enable
```

## Use

- **Left click** the icon to open the card. Pick 5, 10, 15, 20 or 25 minutes, or set your own time from 1 to 999 minutes and press Enter.
- **Right click** the icon to pause, resume or stop the timer, or to quit. Quitting takes the timer off the bar.

The bar shows the time left, and a notification tells you when it runs out. A running timer survives a shell restart, but not a reboot.

To put the timer back after quitting:

```bash
omarchy plugin enable jonaprieto.timer
```

To open the card from a key binding, bind this command:

```bash
omarchy-shell shell toggle jonaprieto.timer '{}'
```

## Update

```bash
omarchy plugin update jonaprieto.timer
omarchy restart shell
```

The restart loads the new code. The card shows the version that is running.

## Languages

English and Spanish. To add another, copy `i18n/en.json` to a file named after its language code and translate the values.

# Omarchy Timer

[![Version](https://badgen.net/github/tag/jonaprieto/omarchy-timer?label=version)](https://github.com/jonaprieto/omarchy-timer/tags)
[![Omarchy plugin](https://badgen.net/badge/Omarchy/plugin/orange)](https://omarchy.org)
[![Built with QML](https://badgen.net/badge/built%20with/QML/green)](https://doc.qt.io/qt-6/qtqml-index.html)
[![License: MIT](https://badgen.net/badge/license/MIT/blue)](LICENSE)

A countdown timer for the [Omarchy](https://omarchy.org) bar.

<img src="preview.png" alt="The timer in the bar and its card, with 18:43 left of 25 minutes" width="525">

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

## Remove

```bash
omarchy plugin remove jonaprieto.timer
```

## Languages

English and Spanish. To add another, copy `i18n/en.json` to a file named after its language code and translate the values.

## License

[MIT](LICENSE), the same as Omarchy.

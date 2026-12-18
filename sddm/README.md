GoldenGate SDDM Theme
======

The GoldenGate login screen for SDDM, part of [GoldenGate KDE](../README.md), a fork of
[MacTahoe KDE](https://github.com/vinceliuice/MacTahoe-kde). The login theme is adapted from the
MacTahoe SDDM theme by [Vince Liuice](https://github.com/vinceliuice).

> **For SDDM only, and not working on Plasma 6.8.** That version removed a component this theme uses
> ([GG-035](../docs/issues.md#gg-035)). Plasma's own login screen (Plasma Login Manager) cannot load login themes at all;
> see [Login screen](../README.md#login-screen) for what it can do.

## Installation

```sh
sudo ./install.sh   # copies into /usr/share/sddm/themes
```

Test it before you select it, so that you don't end up with a broken login screen:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/GoldenGate-Dark
```

## License

GNU GPL v3

## Preview

![light](images/Preview-Light.jpeg)
![dark](images/Preview-Dark.jpeg)

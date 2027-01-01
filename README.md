# MiddleSpaces

**Mac gestures for the mouse you actually like.**

![Animation of MiddleSpaces: dragging with the mouse wheel held down switches desktops, opens Mission Control and shows the windows of an app](docs/demo.gif)

The Magic Mouse had a great idea: gestures belong on the mouse too, not only on the trackpad. The mouse itself is the hard part to love.

MiddleSpaces keeps the idea and lets you choose the mouse. Hold the wheel, drag, and move around your Mac: switch desktops, open Mission Control, or see all the windows of an app. It works with any mouse that has a clickable wheel. It is tiny, free and open source.

## Gestures

Hold the mouse wheel down and drag:

| Drag | What it does |
|---|---|
| ← → | Go to the previous or next desktop |
| ↑ | Open Mission Control |
| ↓ | Show the windows of the current app |
| ↓ in Mission Control | Go back to the desktop |
| ↑ in the app windows | Close them |

## Features

- **See it before it happens.** A small capsule next to the cursor fills up as you drag. It tells you what is about to happen and how far you are from it. Prefer a clean screen? Hide it from the menu bar and the gestures work the same.
- **It knows what is possible.** On the last desktop, or when a full-screen app has no windows to show, the capsule dims and tells you why.
- **One desktop at a time.** A fast swipe never throws you five desktops away. Keep holding the wheel to move on to the next one.
- **Your middle click still works.** Click the wheel without dragging and apps get a normal middle click.
- **Hold Control to pause.** Some apps use the wheel button themselves: in Figma, for example, dragging with it moves the canvas. Hold Control while you press the wheel and that drag goes to the app instead. It is much faster than turning the gestures off in the menu bar and on again every time. If you prefer to keep the gestures off, Control does the opposite and turns them on for that drag. The menu bar icon changes while you hold Control, so you always know which one you get.
- **Always ready.** It opens when you log in. You can turn that off in the menu bar.
- **Nine languages.** It starts in the language of your Mac. English, 简体中文, हिन्दी, Español, العربية, Français, Deutsch, Português and Italiano. Change it from the menu bar.
- **Private.** No accounts, no tracking and no internet connection.

## Install

There are two ways. The first one is for everyone.

### Option 1: Download the app

1. Download [**MiddleSpaces.zip**](https://github.com/vicentel89/middle-spaces/releases/latest/download/MiddleSpaces.zip) and open it to unzip it.
2. Move **MiddleSpaces** to your **Applications** folder and open it.
3. macOS will say that it cannot verify the app. Close that message, go to **System Settings › Privacy & Security**, scroll down and click **Open Anyway**. You only do this once.
4. macOS will ask for the Accessibility permission. Turn on **MiddleSpaces** in **System Settings › Privacy & Security › Accessibility**.
5. A mouse icon appears in the menu bar. Hold the wheel and drag!

**Why the warning?** Apple only verifies apps from developers who pay for a yearly membership, and this is a free project. The code is all here if you want to check it, or you can build the app yourself with option 2.

**Why Accessibility?** It is the permission macOS requires to detect the wheel button and to press the Mission Control shortcuts for you.

### Option 2: Build it yourself

You need Apple's Command Line Tools. If you do not have them, run `xcode-select --install`.

```bash
git clone https://github.com/vicentel89/middle-spaces.git
cd middle-spaces
./build.sh
open MiddleSpaces.app
```

Then turn on **MiddleSpaces** in **System Settings › Privacy & Security › Accessibility**.

If you build it again, macOS may ignore the permission you gave to the previous build. Reset it, open the app and turn it on again:

```bash
tccutil reset Accessibility com.vicentelosada.middlespaces
```

## If something does not work

- **The menu bar shows a triangle:** the Accessibility permission is missing. Click the triangle to open the settings.
- **The capsule appears but nothing happens:** MiddleSpaces uses the macOS shortcuts. Check that they are on, with their default keys (Control and the arrows), in **System Settings › Keyboard › Keyboard Shortcuts › Mission Control**.

## Compatibility

Only tested on macOS 26 with Apple silicon. It should work on macOS 13 or later and on Intel Macs, but nobody has checked yet. If you try it, [tell me how it went](https://github.com/vicentel89/middle-spaces/issues).

macOS has no public way to know which desktop you are on, so MiddleSpaces uses a private function for that. If a future macOS changes it, the gestures should keep working, but the app will not know when you reach the last desktop.

## For developers

| Folder | What is in it |
|---|---|
| `Sources/MiddleSpacesCore` | The gesture rules and the translations, without any interface |
| `Sources/MiddleSpaces` | The app: mouse events, keyboard shortcuts, the capsule and the menu |
| `Tests` | Unit tests of the core. Run them with `swift test` (needs Xcode) |

To fix a translation, edit [`Translations.swift`](Sources/MiddleSpacesCore/Localization/Translations.swift). To add a language, add it to [`Language.swift`](Sources/MiddleSpacesCore/Localization/Language.swift) and the compiler will tell you what is missing.

Issues and pull requests are welcome.

## License

[MIT](LICENSE) © Vicente Losada

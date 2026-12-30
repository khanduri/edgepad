<p align="center"><img src="docs/icon.png" width="128" alt=""></p>
<h1 align="center">EdgePad</h1>
<p align="center">Hold a key and slide along the edge of your Mac's trackpad to change brightness and volume.</p>

<p align="center"><img src="docs/overlay.png" width="720" alt="EdgePad's glass overlay, shaped like a trackpad, with a brightness slider on the left edge and a volume slider on the right"></p>

## How it works

1. Hold the **right ⌘** key. A map of the trackpad appears on screen.
2. Put one finger on an edge and slide up or down.
3. Let go of the key, and it's a normal trackpad again.

| Edge | Changes |
|---|---|
| Left | Brightness of the built-in screen |
| Right | Volume |

The pointer stays still while you slide, and you should feel a light tick at each step. Touching with a second finger cancels the slide.

## Install

There is no download yet, so you build it yourself. You need macOS 14 or later and Apple's Command Line Tools, which `xcode-select --install` adds. You don't need Xcode.

```sh
git clone https://github.com/khanduri/edgepad.git
cd edgepad
./build.sh
open build/EdgePad.app
```

macOS then asks for the Accessibility permission. Turn on **EdgePad** in System Settings > Privacy & Security > Accessibility.

EdgePad has no window. Look for the hand icon in the menu bar, which is also where you quit it.

## Privacy

EdgePad needs the Accessibility permission to notice the ⌘ key and hold the pointer still. It asks macOS only for modifier key changes and pointer movement, so it never sees what you type. It saves nothing and never goes online.

## Limits

EdgePad is an early experiment, tried on one MacBook with macOS 26.

- It reads one trackpad, the one macOS treats as the main one.
- Brightness doesn't work on external displays. Volume doesn't work on outputs without a volume control, such as many HDMI displays.
- The key and what each edge does can't be changed in the app yet.
- It uses two macOS frameworks Apple doesn't document: MultitouchSupport for finger positions and DisplayServices for brightness. A macOS update could break either one.

## If it doesn't respond

Click the hand icon and read the first line of the menu.

- **"Waiting for the Accessibility permission"**, even though it's turned on: select EdgePad in the Accessibility list, remove it with **−**, then quit and reopen the app. This usually happens after a rebuild.
- **"Hold right ⌘ and slide a side edge"**: hold the key first, then touch the very edge with one finger.

To keep the permission across rebuilds, create a code signing certificate named `Local App Signing` in Keychain Access. `build.sh` uses it when it exists.

## Development

```sh
./test.sh                    # tests the slider rules
swift Icon/make-icon.swift   # redraws the app icon
```

| Folder | Contents |
|---|---|
| `Sources/SliderCore` | The rules that turn touches into slides |
| `Sources/EdgePad` | The app, the overlay, and the volume and brightness controls |
| `Sources/CMultitouch` | The bridge to MultitouchSupport |

To change what an edge does, start with `Sources/EdgePad/EdgeControl.swift`.

## License

[MIT](LICENSE). Free to use, change and share, with no warranty.

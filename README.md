# EdgePad

A test of one idea: hold right ⌘, slide one finger along the right edge of the trackpad, and the volume changes. While the key is down, a see-through map in the middle of the screen shows where each control is.

```sh
./build.sh                     # makes build/EdgePad.app
open "build/EdgePad.app"
./test.sh                      # slider rules
```

Needs macOS 14 or later and Apple's Command Line Tools (`xcode-select --install`). It is an early experiment, tried on one MacBook. It reads finger positions through MultitouchSupport, a macOS framework Apple does not document, so a macOS update could break it.

It needs the Accessibility permission, to see the ⌘ key and hold the pointer still. It lives in the menu bar, where you can quit it. It saves nothing and never goes online.

Without a signing certificate, macOS ties the permission to the exact build, so after rebuilding you have to remove the app from the Accessibility list and add it again. To avoid that, create a code signing certificate named `Local App Signing` in Keychain Access. `build.sh` uses it when it exists.

## Licence

[MIT](LICENSE). Free to use, change and share, with no warranty.

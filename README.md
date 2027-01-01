# Top Island for iPhone

The iPhone version of Top Island, for iPhones with a notch (no Dynamic Island).
A black island wraps the notch, and notifications open into liquid glass boxes
(real Liquid Glass on iOS 26, a frosted look on older iOS).

## What it does
- **Island in the app:** black pill at the notch; sample music and timer live activities; tap for a notification, hold for the full glass box with Reply, Mark read and Mute.
- **Floating island over other apps:** a picture-in-picture window that shows Top Island's own island. iOS places the window, and taps inside it don't reach the app.
- **Lock Screen:** the sample music and timer show as a Live Activity card.
- **Landscape popup:** turn the phone sideways for the popup box with the Android app's values (310 × 130, corners 20, 73 from camera, 20 from top) and the 3D swing.
- **Settings:** island size and style, popup box size, speed, bounce and 3D swing.

## What iPhone doesn't allow
A normal iPhone app can't read other apps' notifications and can't draw on top of other apps.
The floating window shows only what Top Island draws, so the messages in it are samples.

## Build
GitHub Actions (`.github/workflows/build.yml`) builds an unsigned `TopIsland.ipa` on a Mac
runner with XcodeGen. Download **TopIsland.ipa** from the run's Artifacts (a plain .ipa, not a zip) and sign it with
your own sideloading tool when you install it.

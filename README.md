# PixelTrigger

**Turn what you see on screen into keystrokes.**

PixelTrigger is a native macOS app that watches a small square region of your screen (a *viewport*) and, whenever that region looks like an image you saved earlier, presses the key you assigned to it. It is a screen-driven key emitter: you teach it what to look for, tell it which key to press, and it does the rest.

It is not tied to any particular game or application. Anything that shows a recognizable visual state in a fixed spot can drive it: a cooldown icon lighting up in a game, a buff or debuff appearing, a button changing color, a status indicator in a tool, a progress marker in a long-running app. If you can see it, PixelTrigger can react to it.

<p align="center">
  <img src="sample.png" alt="PixelTrigger preview" width="320">
</p>

## How it works

1. **Pick a viewport.** Choose a display and select a square portion of it. This is the only area PixelTrigger evaluates.
2. **Save reference images.** Capture the viewport as it looks in a state you care about. Each capture is a screenshot of that square region.
3. **Assign a key to each image.** When the live viewport matches a saved image, PixelTrigger emits that image's key.
4. **Turn it on.** Use the global shortcut (default `⌘D`) to start and stop evaluation from anywhere.

Matching is similarity-based, not pixel-exact. Each frame of the viewport is compared against your saved images and the closest one is accepted only if its similarity is above the block's **match threshold**. Raise the threshold to be stricter, lower it to tolerate more variation.

## Blocks

Everything lives inside **blocks**. A block is one independent watcher: one viewport, its own saved images, its own settings.

- **Add as many blocks as you need.** Blocks run in parallel, so you can watch several regions of the screen at once.
- **A block emits only one key at a time.** If several of its images could match, only the best match fires, so a single block never emits multiple keys simultaneously.
- **Each block has its own settings:**
  - **Match threshold** (default 50%): how similar the viewport must be to a saved image.
  - **Repeat interval** (default 120 ms): how often the assigned key is emitted while its image keeps matching.

## Saving images and assigning keys

Each block holds a gallery of saved images.

- **Add an image:** click the **[ + ]** tile to capture the current viewport as a new image. You can capture as many images per block as you want.
- **Assign a key:** click an image, then press the key you want it to emit.
- **Unassign a key:** right-click an image to remove its key binding. Once an image has no key, it can be deleted.

## Keys and modifiers

Keys are emitted exactly as you recorded them. To emit the same key with a modifier, simply hold **Shift**, **Option (Alt)** or **Control** on your keyboard while PixelTrigger is running. The held modifier is added to the emitted key on every tick, and releasing it takes effect on the next one.

For example, if an image is bound to `P` and you hold Shift, PixelTrigger emits `Shift + P`.

Only the left-side Shift, Control and Option keys are picked up as modifiers.

## Collapsed indicator mode

You do not need the full interface open while using it. Enable **collapse to indicator** to hide most of the UI and leave a single large block. It lights up while PixelTrigger is actively evaluating and emitting keystrokes, so you can see at a glance whether it is working without it covering what you are looking at.

## Saving and sharing configurations

Your blocks, regions, images, keys and thresholds are stored automatically between launches. You can also export a configuration to a JSON file and import it later, which is useful for keeping a setup per game or app, or for sharing one.

## Download

Get the latest `PixelTrigger.zip` from the [Releases page](https://github.com/nhereveri/PixelTrigger/releases/latest). It is a universal build that runs on Apple Silicon and Intel Macs.

The app is not notarized by Apple, so macOS will block it the first time you open it. To allow it:

1. Unzip `PixelTrigger.zip` and move `PixelTrigger.app` to your `Applications` folder.
2. Open it. macOS will say it cannot verify the app. Dismiss the message.
3. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to PixelTrigger, then confirm.

Prefer the Terminal? This removes the download quarantine flag instead:

```bash
xattr -cr /Applications/PixelTrigger.app
```

On first launch, grant **Screen Recording** and **Accessibility** in System Settings → Privacy & Security, then relaunch the app. Because the app is not signed with an Apple Developer ID, macOS may ask for these permissions again after you update to a new version. If PixelTrigger stops working after an update, remove it from both lists and add it again.

## Requirements

- macOS 26.5 or later, on Apple Silicon or Intel (universal build)
- Xcode to build from source
- **Screen Recording** permission, so PixelTrigger can see the viewport
- **Accessibility** permission, so PixelTrigger can emit keystrokes and listen for its global shortcut

The app shows a banner with a shortcut to the right System Settings pane when either permission is missing.

## Building

```bash
git clone https://github.com/nhereveri/PixelTrigger.git
cd PixelTrigger
open PixelTrigger.xcodeproj
```

Select the **PixelTrigger** scheme and run. Grant the two permissions above on first launch and relaunch if macOS asks you to.

## Tech

SwiftUI, ScreenCaptureKit for capturing the viewport, and Core Graphics events for emitting keys. Image matching compares downsampled color signatures of the live viewport and each saved image.

## Responsible use

PixelTrigger sends synthetic keystrokes. Some online games and services prohibit automation in their terms of service. Check the rules of whatever you use it with.

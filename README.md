<p align="center">
  <img src="LingoLock/Assets.xcassets/AppIcon.appiconset/LingoLock.png" width="104" alt="LingoLock">
</p>

# LingoLock

Learn one Italian word a day on your iPhone Home Screen or Lock Screen. See **la sfida** and its meaning, **challenge**, or hide the translation and try to recall it. Tap the widget to hear the word, see it in a sentence, and practice.

LingoLock includes 120 Italian words and English translations. The deck and review history stay on your device. No account, server, notifications, or subscription are needed. Pronunciation uses the Italian voice available on your device.

## Set up the widget

Open LingoLock once on iOS 17.5 or later. You can then leave the app closed.

- **Home Screen** — Touch and hold an empty area. Choose **Edit** → **Add Widget** (or **+**), search for LingoLock, pick a size, and tap **Add Widget**.
- **Lock Screen** — Touch and hold the Lock Screen, choose **Customize**, and select the Lock Screen. Tap the widget area below the clock and choose **LingoLock**. Add the rectangular widget for a word and its meaning. To practice recall, tap the widget while editing and turn off **Show translation**. Close the picker and tap **Done**.

The rectangular Lock Screen widget pairs the Italian word with its English meaning and shows an Italian sentence underneath. Turning off **Show translation** keeps the sentence as a clue. If there isn't room for the full sentence at larger text sizes, tap the widget to read it in the app. [iOS adapts Lock Screen colors to your wallpaper](https://developer.apple.com/documentation/widgetkit/widgetrenderingmode/vibrant).

The inline and circular layouts show just the Italian word. Both Home Screen sizes can show the English meaning, and the medium widget also shows the example.

## Choose a pace

Both screens follow **Widget schedule** in the app. [iOS controls refresh timing](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date), so changes can arrive late. Viewing the widget never counts as a correct answer.

- **Daily** is the default. One word stays up all day, even if you practice. The next word is scheduled for local midnight. The 120-word deck repeats after 120 days.
- **Every 2, 4, 6, or 12 hours** advances one word at fixed local times starting at midnight. Switching to a fixed schedule keeps the current word until the next boundary.
- **Hourly review** rotates three new words a day, words from 1, 3, 7, and 15 days earlier, and scheduled reviews. This mode starts its study day at 6 a.m. local time.

## Optional practice

- **Tap** a widget to open that word. The speaker button plays its Italian pronunciation. **Vocabulary** searches in both languages.
- **Again** makes a word due at the next hour. **Got it** spaces successful reviews by 1, 3, 7, 15, and then 30 days. Three spaced successes mark the word as learned. Multiple words can be due together, so the app prioritizes them in practice.
- **Show answer** reveals the meaning and translated example during practice. Choose **Back to widget** to return to the scheduled card.

## Build and test

To try it on a Mac, install Xcode with an iOS Simulator runtime. Open [LingoLock.xcodeproj](LingoLock.xcodeproj), select the **LingoLock** scheme and a [simulated iPhone](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices), then press **⌘R**. Add the widget on the simulated Home Screen. Simulator runs do not use a physical-device provisioning profile.

[GitHub Actions](https://github.com/maximus-f/LingoLock/actions/workflows/ios.yml) runs an unsigned device build and iPhone simulator tests. The workflow also saves screenshots of the app and sample widget layouts. It uses GitHub’s macOS runner, so contributors can work without installing Xcode locally.

The scheduling and persistence tests can also run with Swift 6 and the macOS Command Line Tools.

```sh
bash Scripts/test-core.sh
```

With Xcode and an iPhone 17 simulator installed, run the same checks as CI with `bash Scripts/ci-ios.sh`. The [deck](Resources/words.json) is bundled separately with the app and the extension. Each card needs a unique Italian headword, a short definition, an Italian example and its English translation. Changing a headword changes its review identity.

## Testing on an iPhone

The unsigned CI build cannot be installed on an iPhone. For a personal device, sign in to Xcode with your Apple Account and select your team for both the app and widget targets. Use automatic signing. With a [free Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account/), provisioning profiles expire seven days from issuance. Rebuild and reinstall from Xcode to continue testing.

The two identifiers are `me.perotin.LingoLock` and `me.perotin.LingoLock.LingoLockWidget`. Both use [the shared App Group](https://developer.apple.com/help/account/identifiers/register-an-app-group/) `group.me.perotin.LingoLock`. If a name is taken, use unique identifiers and keep the group name in both entitlements and [StudyStore](WordFramework/StudyStore.swift) in sync.

On a signed build, check both screens with and without the meaning, lock and unlock the phone, tap through to the same card, and mark it **Again**. In Daily mode, check that the review survives relaunch and the widget keeps its word until the next day. Simulator layout samples cannot verify iOS tinting, update timing, or physical Lock Screen behavior.

## License

[GNU General Public License v3](LICENSE)

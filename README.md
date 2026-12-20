<p align="center">
  <img src="LingoLock/Assets.xcassets/AppIcon.appiconset/LingoLock.png" width="104" alt="LingoLock">
</p>

# LingoLock

Learn Italian a word at a time on your iPhone Lock Screen. See **la sfida** and its meaning, **challenge**, or hide the translation and try to recall it. Tap the widget to hear the word, see it in a sentence, and practice.

LingoLock includes 120 Italian words and English translations. The deck and review history stay on your device. No account, server, notifications, or subscription are needed. Pronunciation uses the Italian voice available on your device.

## Set up the widget

1. Open LingoLock once on iOS 17.5 or later.
2. Touch and hold your Lock Screen, choose **Customize**, and select the Lock Screen.
3. Tap the widget area below the clock and choose **LingoLock**.
4. Add the rectangular widget for a word and its meaning. To practice recall, tap the widget while editing and turn off **Show translation**. Close the picker and tap **Done**.

The inline layout above the clock and the circular layout show just the Italian word. The rectangular layout and both Home Screen sizes can also show the English meaning.

## How review works

The widget schedules one word per hour. iOS decides when to refresh the display, so a change can arrive late. Picking up your phone or viewing the widget never counts as a correct answer.

- **Glance** at the widget to follow a rotation of three new words each day, mixed with words from 1, 3, 7, and 15 days earlier. The study day starts at 6 a.m. local time and the deck cycles after 40 days.
- **Tap** a widget to open that word. The speaker button plays its Italian pronunciation. **Vocabulary** searches in both languages.
- **Again** makes a word due at the next hour. **Got it** spaces successful reviews by 1, 3, 7, 15, and then 30 days. Three spaced successes mark the word as learned. Multiple words can be due together, so the app prioritizes them in practice.
- **Show answer** reveals the meaning and translated example during practice. Choose **Back to widget** to return to the scheduled card.

## Build and test

[GitHub Actions](https://github.com/maximus-f/LingoLock/actions/workflows/ios.yml) runs an unsigned device build and iPhone simulator tests. The workflow also saves screenshots of the app and sample widget layouts. It uses GitHub’s macOS runner, so contributors can work without installing Xcode locally.

The scheduling and persistence tests can also run with Swift 6 and the macOS Command Line Tools.

```sh
bash Scripts/test-core.sh
```

With Xcode and an iPhone 17 simulator installed, run the same checks as CI with `bash Scripts/ci-ios.sh`. The [deck](Resources/words.json) is bundled separately with the app and the extension. Each card needs a unique Italian headword, a short definition, an Italian example and its English translation. Changing a headword changes its review identity.

## Testing on an iPhone

The unsigned CI build cannot be installed on an iPhone. A device or TestFlight build needs signing for both `me.perotin.LingoLock` and `me.perotin.LingoLock.LingoLockWidget`. Register [the shared App Group](https://developer.apple.com/help/account/identifiers/register-an-app-group/) `group.me.perotin.LingoLock` and enable it for both identifiers before generating profiles.

On a signed build, check the rectangular widget with and without the meaning, lock and unlock the phone, tap through to the same card, and mark it **Again**. Check that the review survives relaunch and returns after the hour changes. Simulator layout samples cannot verify iOS tinting, update timing, or physical Lock Screen behavior.

## License

[GNU General Public License v3](LICENSE)

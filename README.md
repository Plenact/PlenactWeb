# Plenact website

**Scope:** Current static introduction website; its v5 media/authoring history is retained below.
See the [web documentation](doc/README.md), [shared platform matrix](../Doc/Platform-Status.md),
and [documentation ownership](../Doc/Documentation-Map.md). An interactive synchronized planning
client remains future work.

This is a self-contained, static portfolio page for introducing Plenact as a personal iOS project. It is separate from the earlier website versions; those versions and the legacy API/demo wiring remain untouched.

Version 5 prominently links to the owner's full app recording through the navigation and hero button. The original two-minute overview remains a separate option. The app recording is a development snapshot, including an older Library Saved banner; this distinction is explained beside the player.

The owner approved retaining their visible name in local profile/activity entries. The recording has a silent audio track. No notifications, email addresses, credentials, or bank account details were observed in the one-second frame review spanning the complete recording. This sampled visual review is not a guarantee that no transient content exists between frames; owner review of the complete original remains required before publishing.

The video is 120 seconds, six times v3's length, with 12 ten-second scenes covering a family vacation idea, its context and artwork, Lists/Cards/actions, Today/Week, Search/Saved, local storage, and engineering care. It combines app captures and explicitly labeled planning illustrations; it is not an interactive app recording. The tour outline on the page provides a text alternative.

## Preview

Serve this folder with any static HTTP server so browsers can load the local video, for example:

```sh
python3 -m http.server 8000 --directory .
```

The site has no build step, third-party scripts, analytics, API calls, account flows, or remote media dependencies.

## Media

- `assets/images/note-editor-example.png` is a fresh app capture using a fictional family-vacation Note. `assets/images/cover-library-example.png` is retained from the earlier example artwork preview.
- `assets/video/plenact-walkthrough.mp4` is a two-minute, silent visual tour using fictional example content. It is not a live account or a recording of personal Boards. Regenerate it on macOS with `swift tools/make-walkthrough.swift`; pass `--replace` to replace the generated MP4. The export is optimized for web playback.
- `assets/video/plenact-app-demo.mp4` contains the owner's full 213.268-second recording, repackaged from the original `Plenact Demo.mov` without re-encoding, trimming, or cropping. The native 296×640 portrait resolution is preserved; it is not upscaled. Its MP4 is optimized for web playback and is loaded only when the visitor requests playback.
- `assets/images/app-demo-poster.png` is the opening frame of that recording.
- Regenerate the app recording and poster on macOS with `swift tools/prepare-app-demo.swift`, using the original `Plenact Demo.mov` in the parent directory. Pass `--replace` only when intentionally regenerating the derived MP4; the original remains untouched.

The page provides a timestamped text guide and explains that local profiles/member names do not imply online accounts or collaboration. The Calendar browser displays Card dates, not external calendar synchronization.

Do not substitute personal app screenshots, recordings, or data without checking every visible detail and retained attachment for private information. Do not connect this page to the shared demo service.

## Before publishing

- Review every screenshot and the complete video at presentation size.
- Confirm the video and page are copied to the intended hosting directory.
- Include both video files and the new `app-demo-poster.png`; the full app demo is approximately 44 MB. Check playback and seeking after upload; serving MP4 with HTTP byte-range support enables reliable scrubbing.
- Check responsive layout, keyboard navigation, screen-reader labels, contrast, and video controls in current browsers.
- Reconfirm all product and privacy statements against the current app before public release.
- Publishing and live-site changes require separate approval.

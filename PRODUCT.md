# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users
People with a cluttered Android camera roll. There is no single dominant scene: the same person may open Sweep in a storage-full panic (needs space back now, cares about bytes reclaimed), for an idle-time tidy on the couch or commute (short, satisfying bursts), or for a deliberate archive cull (careful, wants to see each photo clearly). The design must serve a 30-second burst and a 30-minute session equally well.

## Product Purpose
Sweep makes decluttering a phone gallery fast and safe. Photos are shown one at a time as cards; a swipe records a decision. Videos get their own full-screen vertical pager with playback. Decisions are staged in a deletion queue and nothing is removed until the user reviews the queue and confirms. Success is a lighter gallery with zero regret: nothing deleted that the user did not explicitly confirm.

## Positioning
Decide-now, delete-later. A swipe only marks; deletion is a separate, deliberate, reviewed step, and it all happens on the device with no account and no upload.

## Operating Context
- One-handed phone use, often in short sessions that can be interrupted at any time.
- Photo flow: swipe stack with on-screen Delete / Undo / Share / Keep buttons as alternatives to gestures; an undo snackbar after each delete mark.
- Video flow: entered from Home; vertical pager, tap to play/pause, double-tap a side to skip 10 s, hold for 2×, swipe left to mark for deletion, swipe up for next; seek bar with skip, speed (1/1.5/2/3×) and mute buttons, speed and mute remembered; shows duration, file size (files over 500 MB flagged), date, and running storage-to-reclaim total.
- Review tab: grid of queued items, tap to preview full size (videos play, with the same playback controls), remove single items, "Restore all", "Delete permanently" (optional confirm dialog, then Android's own system delete confirmation).
- Settings: album filter (all or one album), sort order (newest / oldest / random / largest), confirm-before-delete toggle, gesture reference, privacy explainer.
- First run: photo-permission screen with a privacy explainer; a permanently-denied state routes to Android settings.

## Capabilities and Constraints
- Android only. Flutter + Material 3, Riverpod, `photo_manager` (MediaStore delete-request flow), `video_player`, `shared_preferences`, `google_fonts`, `share_plus`.
- Gesture mapping is fixed: left = delete, right = keep, up = favourite, down = skip. Video pager: vertical paging, swipe left = delete; seeking never uses a swipe on the video itself, only the seek bar, buttons and double-tap.
- The "favourite" gesture currently records a decision only; it does not write to the system Favourites album. Do not claim otherwise.
- Three-tab structure is fixed: Home / Review / Settings.
- No backend, no account, no analytics. Everything is processed on the device.
- Undecided: accent-colour choice in Settings was floated in the original spec but never built; not required.

## Brand Commitments
- Name: Sweep.
- Voice: privacy-first, calm, plain. "Nothing leaves your phone." "A swipe only marks a photo." No hype, no gamified pressure.
- The existing app icon (`assets/icon/`) is not a binding commitment; it may change with the redesign.

## Evidence on Hand
- No real user testimonials, ratings, storage-saved statistics, or user counts exist. Do not fabricate any.
- The only figures the app may show are the user's own live counts (remaining, reviewed, marked, bytes to reclaim).

## Product Principles
1. A swipe is reversible; only the Review step is final. Every surface must make that difference legible.
2. The photo is the subject. Chrome recedes while deciding; it speaks up only around the irreversible step.
3. Fast in a burst, comfortable in a long session: one thumb, no hunting, progress always visible.
4. Privacy is a fact of the product, stated plainly, never a marketing flourish.

## Accessibility & Inclusion
Every gesture has an on-screen button equivalent. Touch targets at least 48dp. Text and controls must meet WCAG AA contrast on both light and dark grounds (the video flow is dark).

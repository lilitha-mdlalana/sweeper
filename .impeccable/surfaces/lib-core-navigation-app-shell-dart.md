---
version: 1
slug: "lib-core-navigation-app-shell-dart"
primary_target: "lib/core/navigation/app_shell.dart"
related_targets: ["lib/features"]
---

# Sweep app (whole Android app)

Scope: every screen of the Android app: Home swipe stack, Done, Video cleaner + end screen, Review queue + preview + confirm dialog, Settings + album sheet, Permission, Privacy. Visitor mode: **Operate**.

Audience & job: Android users culling a camera roll, in bursts or long sessions (see PRODUCT.md). Task: decide each item fast, see progress and space reclaimed, then deliberately confirm deletion in Review.

Constraints: gesture mapping, 3-tab structure (Home / Review / Settings) and the privacy-first voice are fixed. Material 3 controls throughout. Dark-only scene (photos read on black; the video flow is already black, unifying the app).

Pain to fix: generic look, disjointed screens (video end screen was dark text on black), weak progress/payoff. Anti-goals: cute/playful, gamified/dating-app.

Memorable moment: dragging a photo draws the grease-pencil mark onto it, stroke by stroke.

Unresolved: app icon not redesigned in this pass.

## Direction contract

THESIS: Sweep is a contact sheet you cull with a grease pencil: every photo is a numbered frame, a swipe marks it, and only the Review desk deletes. Refuses the dating-app card stack (hearts, flames, green/red stamps) and the stock Material lavender cleaner.

OWN-WORLD: Rebate-black ground #0E0E0D, film-strip surface #1C1B19, raised #26241F; bone text #EDEAE2, secondary #A29E94. Grease-pencil red #E0362C is the only colour for marked/delete; edge-print amber #F2C230 for frame numbers, edge labels and the favourite star. Display and edge print in Archivo Narrow (condensed, tabular figures); UI text in Atkinson Hyperlegible. Material 3 components themed dark: pill buttons, NavigationBar, snackbars, sheets.

STORY: The user sees how many frames remain and how much space is marked, culls frame by frame with gestures or the button row, watches the reject count and bytes climb, then opens Review, sees the rejects as a contact sheet with red X marks, and deliberately deletes.

FIRST VIEWPORT: Home. Top: "Remaining" label with 2,869 in large Archivo Narrow left; amber edge-print "FRAME 412 · 38 X · 1.2 GB" right. Thin progress rule. Middle: the photo framed in a film strip (sprocket holes top and bottom, edge number under the frame), filling ~60% height. Bottom row: red Delete pill, Undo and Share icon buttons, bone Keep pill. NavigationBar Home / Review (red count) / Settings.

FORM: Contact Sheet (my top grounded candidate, chosen as IMPECCABLE'S PICK over the rolled Weeding Pass), position 1 on my ordered list; seed:58158f9b45491a0a. Signature move: drag draws the grease-pencil mark (X delete, circle keep, star favourite, dash skip) proportional to drag distance; the same marks recur in Review tiles, gesture legend, video flow.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

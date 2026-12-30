---
name: Sweep
description: A contact sheet you cull with a grease pencil. Swipes mark frames; only the Review desk deletes.
colors:
  rebate: "#0E0E0D"
  nav-bar: "#151513"
  strip: "#1C1B19"
  raised: "#26241F"
  hairline: "#34322C"
  outline: "#4A473F"
  bone: "#EDEAE2"
  bone-muted: "#A29E94"
  pencil: "#D42F25"
  pencil-bright: "#F2584A"
  edge-amber: "#F2C230"
typography:
  display:
    fontFamily: "Archivo Narrow, sans-serif-condensed"
    fontSize: "56px"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "-0.01em"
    fontFeature: "tnum"
  headline:
    fontFamily: "Archivo Narrow, sans-serif-condensed"
    fontSize: "44px"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "-0.01em"
    fontFeature: "tnum"
  title:
    fontFamily: "Atkinson Hyperlegible, sans-serif"
    fontSize: "20px"
    fontWeight: 700
    lineHeight: 1.35
  body:
    fontFamily: "Atkinson Hyperlegible, sans-serif"
    fontSize: "15px"
    fontWeight: 400
    lineHeight: 1.35
  label:
    fontFamily: "Atkinson Hyperlegible, sans-serif"
    fontSize: "16px"
    fontWeight: 700
    lineHeight: 1.35
  edge-print:
    fontFamily: "Archivo Narrow, sans-serif-condensed"
    fontSize: "12px"
    fontWeight: 600
    letterSpacing: "0.12em"
    fontFeature: "tnum"
rounded:
  frame-image: "3px"
  strip: "6px"
  frame: "10px"
  snackbar: "12px"
  group: "16px"
  sheet: "24px"
  pill: "9999px"
spacing:
  gap: "8px"
  row: "12px"
  gutter: "16px"
  page: "20px"
  section: "28px"
components:
  button-keep:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.rebate}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    height: "56px"
    padding: "0 24px"
  button-delete:
    backgroundColor: "{colors.pencil}"
    textColor: "#FFFFFF"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    height: "56px"
    padding: "0 24px"
  button-outlined:
    backgroundColor: "{colors.rebate}"
    textColor: "{colors.bone}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    height: "56px"
    padding: "0 24px"
  button-disabled:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.bone-muted}"
    rounded: "{rounded.pill}"
  icon-button-outlined:
    textColor: "{colors.bone}"
    rounded: "{rounded.pill}"
    size: "52px"
    height: "56px"
  settings-group:
    backgroundColor: "{colors.strip}"
    textColor: "{colors.bone}"
    rounded: "{rounded.group}"
  segmented-selected:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.rebate}"
    height: "48px"
  segmented-unselected:
    textColor: "{colors.bone-muted}"
    height: "48px"
  snackbar:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.rebate}"
    rounded: "{rounded.snackbar}"
  dialog:
    backgroundColor: "{colors.strip}"
    textColor: "{colors.bone-muted}"
    rounded: "{rounded.sheet}"
  bottom-sheet:
    backgroundColor: "{colors.strip}"
    rounded: "{rounded.sheet}"
  nav-bar:
    backgroundColor: "{colors.nav-bar}"
    textColor: "{colors.bone-muted}"
    height: "72px"
  nav-indicator:
    backgroundColor: "{colors.raised}"
    textColor: "{colors.bone}"
  badge:
    backgroundColor: "{colors.pencil}"
    textColor: "#FFFFFF"
  film-frame:
    backgroundColor: "{colors.strip}"
    rounded: "{rounded.frame}"
    padding: "22px 10px 40px"
  contact-strip:
    backgroundColor: "{colors.strip}"
    rounded: "{rounded.strip}"
    padding: "20px 8px 0"
---

# Design System: Sweep

## Overview

**Creative North Star: "The Contact Sheet"**

Sweep is a darkroom contact sheet culled with a grease pencil. Every photo is a numbered frame on a strip of film; a swipe draws a china-marker mark on it (X to delete, circle to keep, star to favourite, dash to skip); only the Review desk actually deletes. The ground is film-rebate black, so photos read at their true tones and the chrome recedes while the user decides.

The system has two inks on black. Grease-pencil red means marked or deleted. Edge-print amber labels frames, counts and the favourite star, the way a film stock prints its own edge. Everything else is bone on near-black: bone text, bone fills for Keep, and warm grey hairlines. Headlines and counts are set condensed and tabular, like edge print blown up. Sentences and controls are set in a legibility-first humanist sans. Density is calm: one frame at a time on Home, three frames per strip in Review and Done.

The world rejects the dating-app card stack (hearts, flames, green and red stamps) and the stock lavender Material cleaner. Material 3 still supplies the controls (pill buttons, NavigationBar, floating snackbars, sheets), all re-themed into the film palette.

**Key Characteristics:**
- Dark only. Rebate black ground, warm film-strip surfaces, no surface tint.
- Photos sit inside film frames with sprocket holes punched to the ground colour.
- Hand-drawn grease-pencil marks are the only decision iconography, and the same four marks recur on Home, Review, Done, the gesture legend and the video flow.
- Two accents with fixed jobs: red for the delete path, amber for edge print.
- Condensed tabular display numerals for counts; Atkinson Hyperlegible for every sentence.
- Fully offline type: fonts are bundled and runtime fetching is off.

## Colors

Warm near-blacks and bone, with one red for consequence and one amber for labelling.

### Primary
- **Bone** (`bone`): primary text, the Keep fill, filled-button default, selected segment, switch track, snackbar ground, progress indicator. Material `primary`, `secondary` and `tertiary` all resolve to bone.

### Secondary
- **Grease Pencil** (`pencil`): a fill behind white text only. Delete pill, Delete permanently, Review deletions, dialog Delete button, the Review count badge, `error`.
- **Grease Pencil, Bright** (`pencil-bright`): the same pencil drawn on black or over a photo. Delete X strokes, red counts ("3 items", "Space to reclaim" figures), LARGE FILE edge print, the dialog's warning icon.

### Tertiary
- **Edge-Print Amber** (`edge-amber`): frame numbers, edge labels under frames, counters such as "FRAME 1" and "1 / 12", group labels set as edge print, and the favourite star mark.

### Neutral
- **Film Rebate** (`rebate`): page ground, app bar, scaffold, sprocket holes, and text on a bone fill.
- **Nav Bar** (`nav-bar`): the NavigationBar, a half-step above rebate.
- **Film Strip** (`strip`): frames, contact strips, settings groups, dialogs, bottom sheets.
- **Raised** (`raised`): pressed and selected states, the nav indicator, disabled fills, the placeholder behind a loading image.
- **Hairline** (`hairline`): dividers and row separators.
- **Outline** (`outline`): outlined buttons, segmented borders, the drag handle.
- **Bone, Muted** (`bone-muted`): secondary text, unselected nav items, the skip mark (at least 7:1 on rebate).

### Named Rules
**The Edge-Print Rule.** Amber is only for edge print, frame numbers, counters and the favourite star. No Material colour role uses it, so no stock control can pick it up by accident.

**The Two Pencils Rule.** Pencil red (`pencil`) is a fill behind white text. Bright pencil (`pencil-bright`) is for strokes and for red text on black. Never put white text on bright pencil, and never set text in `pencil` on black.

**The Bone Keeps Rule.** Keep is bone, never green. The affirmative action is the quiet, light one; red is the only loud colour.

## Typography

**Display Font:** Archivo Narrow 700 (bundled, condensed sans fallback)
**Edge-Print Font:** Archivo Narrow 600, caps, tracked, tabular figures
**Body Font:** Atkinson Hyperlegible 400/700 (bundled, sans-serif fallback)

**Character:** The display face is the film's edge print scaled up: condensed and tabular, so counts change width without jitter. Atkinson carries every sentence and control and was chosen to read at a glance mid-swipe.

### Hierarchy
- **Display** (700, 44 to 56px, line-height 1.0, -0.01em): screen headlines ("To delete", "You're done.", "Settings") and the large remaining count. Always tabular.
- **Headline** (700, 24 to 32px, line-height 1.0): dialog titles (26px), tally values on Done, secondary counts.
- **Title** (Atkinson 700, 14 to 20px, line-height 1.35): app bar titles (20px), list-row titles (16px).
- **Body** (Atkinson 400, 13 to 16px, line-height 1.35): explanatory sentences; secondary copy in bone-muted at 13 to 15px.
- **Label** (Atkinson 700, 13 to 16px): button and control labels; nav labels at 12px.
- **Edge print** (Archivo Narrow 600, 10.5 to 14px, letter-spacing 0.12em, uppercase): frame numbers, dates and sizes under frames, counters, group labels. Amber by default; bone or bright pencil only where the label is a status (NEXT, LARGE FILE, the review count).

### Named Rules
**The Tabular Figures Rule.** Every number that can change (counts, frame numbers, bytes, durations) is set in Archivo Narrow with tabular figures.

**The Two Voices Rule.** Archivo Narrow never sets a sentence; Atkinson never sets a count or an edge label.

## Layout

Single-column phone layout. Page gutters are 16 to 20px; groups and rows step on an 8px gap and 12px row rhythm, and sections separate by about 28px. Home puts the count and edge-print counters at the top, a thin progress rule, the film frame filling the middle, then the action row (Delete pill, outlined Undo and Share icon buttons, Keep pill) above the 72px NavigationBar. Review and Done lay frames out as contact strips of three columns; a short final strip keeps full frame width so it lines up like cut film.

The layout reflows for large text. The contact strip's bottom band grows with the system text scale so edge print never collides with the sprocket row. Above a text scale of 1.1, the Review action pair (Restore all, Delete permanently) stacks vertically with Delete on top instead of sitting side by side. Captures at font scale 1.3 confirm Home, Done, Review and Settings.

## Elevation & Depth

Depth is tonal: rebate, nav bar, strip, raised. Surface tint is off everywhere, and app bar elevation and scrolled-under elevation are both 0. The one shadow is under the Home film frame, which lifts the frame being decided off the sheet.

### Shadow Vocabulary
- **Frame lift** (`0 10px 24px rgba(0,0,0,0.6)`): only under the active FilmFrame on Home.

### Named Rules
**The Tonal Stack Rule.** Surfaces separate by stepping through rebate, strip and raised, never by shadow or tint. The single frame-lift shadow belongs to the frame under the thumb.

## Shapes

Controls are soft and photos are near-square. All buttons, segmented controls and the nav indicator are full pills. Film frames round at 10px, contact strips at 6px, and the image inside a frame clips at only 2 to 3px, so the photo reads as a print rather than a card. Settings groups round at 16px, snackbars at 12px, and dialogs and sheet tops at 24px. Sprocket holes are 11 by 7px rounded rectangles (2px radius) on a 13px gap, centred along the top and bottom bands and punched in the ground colour.

## Components

### Buttons
Tactile and plain: 56px-tall pills with Atkinson 700 labels.
- **Shape:** full pill (`rounded.pill`), minimum 64 by 56px, 24px horizontal padding.
- **Keep / default filled:** bone fill, rebate text.
- **Delete:** pencil fill, white text. Used for Delete, Delete permanently, Review deletions and the dialog's Delete.
- **Outlined:** transparent with an outline-coloured border and bone text (Restore all, Start again).
- **Icon buttons:** 52 by 56px outlined pills (Undo, Share); 48px minimum elsewhere.
- **Disabled:** raised fill, bone-muted text.
- **Press:** Material ink sparkle; no colour shift.

### Chips and Segmented Controls
- **Segmented (sort order):** outline border; the selected segment fills bone with rebate text; unselected segments use bone-muted text; 48px tall.
- **NEXT chip (video):** edge-print label in bone with an up chevron, overlaid on the video.
- **Playback controls (video):** bone seek bar over skip, speed and mute buttons, on the dark gradient beneath Delete/Keep; shared by the video pager and the Review preview. Skip and 2× feedback appears as bone display type on a dark chip.

### Cards / Containers
- **Settings groups:** strip fill, 16px radius, hairline dividers between rows; rows use 16px horizontal padding and 12px minimum vertical padding.
- **Dialogs:** strip fill, 24px radius, display-face title at 26px, bone-muted body; the destructive confirm carries a bright-pencil icon and a pencil Delete button beside a text Cancel.
- **Bottom sheet (album picker):** strip fill, 24px top corners, outline-coloured drag handle.

### Navigation
- **NavigationBar:** 72px, nav-bar ground, raised pill indicator. Selected icon and label are bone; unselected are bone-muted; labels are Atkinson 700 at 12px. Review carries a pencil badge with white edge-print digits.
- **Transitions:** Android predictive-back page transitions.

### Snackbar
Bone ground, rebate Atkinson 700 text, pencil action colour, 12px radius. Always floating and created with `persist: false` so it times out (4s) and never parks over the strip.

### Film Frame (signature)
A single frame on a strip: strip fill, sprocket holes punched along a 22px top band and the bottom band, the photo clipped at 3px on a raised placeholder, and an amber edge-print line (frame number with ▸, date, size) in a 40px bottom band. File size is omitted when it is 0, never shown as "0 B".

### Contact Strip (signature)
Three frames side by side on a strip with 8px sides and a 6px gap, a 20px sprocket band above, and a text-scaled band below for 10.5px edge print. Used for the Review queue (each frame carries a bright-pencil X and an undo button) and the Done screen's "THE CULL" strip.

### Grease Pencil Mark (signature)
Four hand-drawn single-stroke marks: X (bright pencil), circle overshooting its start (bone), one-stroke star (amber) and a flicked dash (bone-muted). Each mark is drawn progressively along its path length, at 92% opacity with round caps and no sheen or gradient. The stroke is the larger of 2.5px and 7.5% of the mark size. The marks are decorative to assistive tech; the meaning is carried by text.

### Swipe Card
Dragging draws the matching mark onto the photo in proportion to drag distance. A selection-click haptic fires when the threshold arms. Releasing flings the card (220ms ease-out-cubic to the mark point, then 200ms ease-in-cubic away) with a medium haptic for delete and a light one otherwise. An unarmed release springs back over 260ms with ease-out-back. The on-screen buttons call the same `fling()`. Reduced motion zeroes every duration.

## Do's and Don'ts

### Do:
- **Do** keep amber to edge print, frame numbers, counters and the favourite star.
- **Do** use `pencil` as a fill behind white text and `pencil-bright` for strokes and red text on black.
- **Do** make bone the Keep fill and the primary text colour.
- **Do** show photos inside a FilmFrame or ContactStrip with sprocket holes punched to the ground colour.
- **Do** show decisions with the four grease-pencil marks, drawn progressively.
- **Do** set every changing number in Archivo Narrow with tabular figures.
- **Do** hide file sizes that are 0 instead of printing "0 B".
- **Do** make snackbars floating, with `persist: false`.
- **Do** stack paired actions vertically when text scale exceeds 1.1, and let edge-print bands grow with text scale.
- **Do** give every gesture an on-screen button and keep touch targets at least 48px.
- **Do** honour reduced motion by zeroing animation durations.

### Don't:
- **Don't** assign amber to any Material colour role, or use it for buttons, links or emphasis.
- **Don't** use green for Keep, or hearts, flames or stamps for decisions.
- **Don't** add surface tint, gradients or sheen to surfaces or marks.
- **Don't** draw marks on a photo with stock icons; marks on frames are always grease-pencil strokes. (Button icons such as the close and check on the Delete and Keep pills are labels, not marks.)
- **Don't** fetch fonts at runtime; Sweep makes no network requests.
- **Don't** add a light theme; the world is dark only.

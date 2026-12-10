---
name: motion
description: "Decide whether something should animate and build animation that feels right - the right easing, duration, properties and origin, choreography of several elements, and performance without dropped frames. Includes a strict review format. Use when adding or reviewing transitions, chart and number animations, hover and press feedback, panels, drawers, popovers, toasts, drag interactions, or when the user says \"animate\", \"make it feel smooth\", \"this feels janky\"."
---

# Motion

Motion explains change and gives feedback. If it does neither, remove it. Most of what users never notice is what makes an interface feel right.

## 1. Should it animate at all?

| How often the user sees it | Decision |
|---|---|
| Many times a minute (typing, shortcuts, tooltips on scrub, filter chips) | No animation, or opacity only under 100 ms |
| Many times a day (hover, press, panel open, data refresh) | Short and subtle, 120–250 ms |
| Occasionally (first load, onboarding, an empty state) | Can be expressive, still under ~500 ms total |

Also ask: does it help the user track what changed or where something went? If not, skip it.

## 2. The rules

- **Easing**: `ease-out` for anything entering or responding to the user. Never `ease-in` for UI (it feels sluggish). `ease-in-out` for things moving between two on-screen positions. Good custom curve: `cubic-bezier(0.22, 1, 0.36, 1)`.
- **Duration**: 100–150 ms for color and press feedback, 150–250 ms for small elements, 250–350 ms for panels and charts. Larger distance, slightly longer.
- **Properties**: animate `transform` and `opacity` only. Never `all`. Avoid animating width, height, top or left; use transforms or the View Transitions API.
- **Origin**: popovers, menus and drill-downs scale from their trigger (`transform-origin` at the trigger). Modals stay centered.
- **Nothing appears from nothing**: scale from 0.95 with opacity 0, not from 0.
- **Press feedback**: buttons and clickable cards `scale(0.97)` on `:active`.
- **Interruptible**: a transition reversed mid-way should reverse from where it is. Prefer CSS transitions or springs over fixed keyframes for interactive state.
- **Reduced motion**: under `prefers-reduced-motion: reduce`, replace movement with instant or opacity-only changes.

## 3. Data and charts

- On filter change, morph marks from old to new values in 200–300 ms so the eye can follow the change. Keep the axis transition in sync.
- Headline numbers may count to the new value under 400 ms. Never count on every hover.
- Entrance draw-in once on first load, never on every refresh.
- Do not animate tooltips or crosshairs; they must track the pointer instantly.

## 4. Choreography (several things moving)

Decide what leads, what follows, and what stays still. The element the user acted on responds first; related elements follow with a 30–50 ms stagger; the rest stays still. Keep total sequences under ~400 ms. Do not stagger more than about 6 items; group the rest.

## 5. Performance

Check in the browser performance panel or by recording with `playwright-cli`. Fixes for dropped frames: animate transforms, add `will-change` only during the animation, avoid layout reads during animation, reduce blur and shadow animation, move heavy work off the main thread, use canvas for many animated marks.

## Review format

Report motion issues as one table, one row per issue:

| Before | After | Why |
|---|---|---|
| `transition: all 300ms` | `transition: transform 200ms var(--ease-out)` | Name the properties; `all` animates layout |
| Dropdown with `ease-in` | `ease-out`, 180 ms | `ease-in` delays the response |
| Popover scales from center | `transform-origin` at the trigger | It should grow from what opened it |

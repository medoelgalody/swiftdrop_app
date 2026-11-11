# Motion & interaction system

The app uses a small, dependency-free motion layer so screens share the same
rhythm without pulling in an animation package.

## Tokens — `lib/core/motion/app_motion.dart`

| Token | Value | Used for |
|---|---|---|
| `AppMotion.fast` | 140 ms | press feedback, small switches |
| `AppMotion.base` | 240 ms | cards, chips, counters |
| `AppMotion.slow` | 420 ms | entrance reveals |
| `AppMotion.page` / `pageReverse` | 320 / 220 ms | route pushes and pops |
| `AppMotion.curve` | `easeOutCubic` | default easing |
| `AppMotion.emphasized` | `Cubic(0.2, 0, 0, 1)` | page transitions |
| `AppMotion.spring` | `easeOutBack` | playful pops |

## Shared widgets

- **`Reveal`** — one-shot fade + lift (+ optional scale) with an optional delay.
  Delays are folded into a single `Interval` over one controller, so no pending
  timers are left behind when a widget is disposed. This keeps lazy lists cheap
  and `pumpAndSettle`-based tests reliable.
- **`PressableScale`** — pointer-driven press scale for custom tappable areas;
  the child still receives its own tap.
- **`Bump`** — replays a short scale pop whenever its `value` changes (cart
  badges, counts).
- **`AnimatedMoney`** — rolls totals from the previous amount to the new one.
- **`fadeScaleTransition` / `fadeSlideTransition`** — shared
  `AnimatedSwitcher` transitions.
- **`SuccessBurst`** — one-shot confetti, expanding rings and a check draw for
  order confirmation.

## Routes

`lib/app/router/page_transitions.dart` exposes `appPage`, a
`CustomTransitionPage` with a fade + lift + subtle scale. Every non-shell route
in `app_router.dart` uses it. Product images use `Hero` between the store,
catalog and product detail screens.

## Accessibility & performance

- All animations are finite and one-shot; there are no infinite tickers.
- `AppMotion.reduced(context)` checks `MediaQuery.disableAnimations`. When
  reduced motion is on, `Reveal`, `Bump`, `AnimatedMoney`, `SuccessBurst` and
  route transitions render their final state immediately.
- Haptics are emitted at key moments (add to cart, tab change, successful
  order) with `HapticFeedback`, which is a no-op on platforms without it.

## Adding motion

1. Prefer `Reveal` for entrance and `AnimatedSwitcher` + one of the shared
   transitions for content changes.
2. Reuse the tokens above instead of hard-coded durations.
3. Guard decorative motion with `AppMotion.reduced(context)`.
4. Avoid repeating animations or timers longer than a few hundred milliseconds;
   widget tests use `pumpAndSettle`.

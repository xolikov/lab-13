# Motion Lab — Notes

## Assets (source and licence)

- `assets/lottie/like.json`: a heart that pops and turns red. Hand-written for this lab (own work), free to use (CC0).
- `assets/rive/vehicles.riv`: the "vehicles" example from the Rive CDN (`https://cdn.rive.app/animations/vehicles.riv`), the same file the lab sheet uses. It's an official Rive example file, free for learning use. It has the state machine `bumpy` with the trigger `bump`.

## Part 1

- **Decision tree, first question:** "Is the animation drawing-like, or made by a designer?" If yes, use Lottie or Rive. Otherwise the next question is whether the animation repeats forever or depends on a controller. If not, an implicit animation is enough.
- **Controller-based rows you may never create yourself:** 3 Pre-canned (OpenContainer), 8 Hero and 10 AnimatedList. All of them use an AnimationController internally.
- **Slowed by `timeDilation = 5.0`:** the MaterialPageRoute push/pop transition. The ink ripples also slow down.

## Part 2

- **Tapping the FAB twice quickly:** the box turns around smoothly and does not jump. An implicit animation always starts from the value currently on screen.
- **`begin: 0.5`:** `begin` is used only on the first build, so the logo starts at 0.5. After that, every new `end` animates from the current value and `begin` is ignored.
- **Overshoot:** `elasticOut` goes past the end point and comes back. It is still a tween between 0 and 1. The curve is what maps time to t outside the 0..1 range.
- **T4, `easeOutBack`:** the dot overshoots its target slightly, then settles, which feels springy.
- **T5, without the `ValueKey`:** AnimatedSwitcher sees the same widget type and key, so it updates the text in place. There's no fade or scale.

## Part 3

- **Removing `dispose()`:** you get the error "_ExplicitDemoState was disposed with an active Ticker". It comes from the `late final AnimationController` line, whose ticker is never stopped.
- **Damping 30 vs 12:** with 30 the card returns slowly with almost no wobble. Critical damping = 2·√(180·1) ≈ 26.8. Any damping of at least about 27 gives no overshoot.
- **What overlaps in the staggered demo:** width (0.25–0.6) overlaps radius (0.5–0.8), and radius overlaps colour (0.75–1.0). For strict order use the intervals 0–0.25, 0.25–0.5, 0.5–0.75 and 0.75–1.0.
- **AnimatedBuilder vs setState:** AnimatedBuilder rebuilds only its own subtree on each tick. setState in a listener rebuilds the whole State's `build`, including the Scaffold and app bar.

## Part 4

- **Two Heroes with the same tag on one route:** you get "There are multiple heroes that share the same tag within a subtree". It appears when a navigation starts, because that is when the hero flight collects the tags.
- **Why `removeItem` needs a builder:** the item must stay on screen while it animates out. The list can no longer build it from `_items`, so you build it one last time.
- **SharedAxisTransition vs FadeThroughTransition:** SharedAxisTransition shows that screens are next to each other in space, so it fits onboarding steps. FadeThroughTransition fits unrelated tabs, like Inbox and Starred.
- **AnimatedGrid version:** swap `AnimatedList` for `AnimatedGrid` with `gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`. Change the key type to `GlobalKey<AnimatedGridState>`. Insert and remove calls stay the same.

## Part 5

- **Removing `super(repaint: progress)`:** the wave stops moving. `shouldRepaint` is only called when a new painter object is given on rebuild. Animation ticks never rebuild, so returning `true` doesn't help.
- **`like.json` timing:** `fr` = 30, `ip` = 0 and `op` = 30, so (30 − 0) / 30 = 1.0 s. That equals `composition.duration`.
- **What Rive can do that Lottie can't:** a state machine reacts to inputs at runtime (triggers, bools, numbers) and switches animations. Lottie only plays a timeline.
- **When CustomPainter beats Lottie:** use it when shapes come from data (charts, progress), when they must use theme colours, or when you want no extra file size.

## Checkpoint questions

1. **One frame of the explicit demo.** The screen refresh (vsync) fires the **Ticker**. The ticker is created by `SingleTickerProviderStateMixin` in `explicit_demo.dart`. The ticker advances the **AnimationController** (`explicit_demo.dart`, `_controller`). **CurvedAnimation** (`_turns`, same file) maps the value through `easeInOut`. **RotationTransition** (in `build`) listens and updates its **RenderTransform** render object. Finally the engine composites and rasterises the rotated logo.
2. **Implicit vs explicit.** The implicit demo (AnimatedContainer) only toggles between two states on tap, so implicit fits. The explicit demo needs forward, reverse, repeat and scrubbing, so it needs a controller. Switch to explicit once you need looping, scrubbing, sequencing or physics.
3. **Tween vs Curve.** A Tween decides *which* values (100 → 200). A Curve decides *how fast* over time. At half the duration, linear gives 150. `easeIn` gives a smaller value (about 131), because it starts slow.
4. **Hero and AnimatedList.** A Hero needs the same `tag` on both routes. Without it there is no flight, and a duplicate tag throws an error. AnimatedList needs `insertItem`/`removeItem` calls at the same index as your data change, through its GlobalKey. If they disagree, it shows the wrong item or throws a RangeError.
5. **dispose and vsync.** `dispose` stops and frees the ticker. Without it you get the "disposed with an active Ticker" error and a leak. `vsync` ties the ticker to screen refresh and mutes it when the widget is off screen. Without it, hidden animations would waste CPU and battery.

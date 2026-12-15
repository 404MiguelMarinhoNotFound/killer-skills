# Batch G1 — SwiftUI motion, accessibility, text, charts

Skill folder: `skills/ui-ux/ui-ux-swiftui-expert-skill/`
Frontmatter name: `swiftui-expert-skill`
Notes cover the slice listed below plus `SKILL.md` (158 lines, read in full for router context). No skill file was edited.

Line counts are `(Get-Content).Count` (all lines, including blanks). Every file in the slice was read from the first line through the last line.

This skill is a general SwiftUI implementation router. `SKILL.md` sends animation, transitions, advanced animation, accessibility, focus, text, styled text, localization, Liquid Glass, charts, and chart accessibility to the files in this slice. The YAML description names localization, animation, Liquid Glass, and `AnimatableValues` explicitly. Focus, accessibility, charts, text, and styled text appear in the topic table and are easy to miss if a router matches the description sentence only. The opening clause still says to use the skill when writing, reviewing, or refactoring SwiftUI for iOS or macOS, so any real SwiftUI task can land here.

Two operating rules from `SKILL.md` matter for this slice:

- Only adopt Liquid Glass when the user explicitly asks (`references/liquid-glass.md`).
- `.animation(_:value:)` always includes the `value` parameter. That line is a hard correctness rule.

Version-specific APIs are supposed to be gated with `#available` and a fallback. Several samples in this slice state a floor in a heading and then show ungated calls.

Nothing in this slice, and nothing elsewhere in `swiftui-expert-skill` (repo search for the identifiers), mentions `matchedGeometryEffect`, `accessibilityReduceMotion`, `contentTransition`, or `numericText`. Haptics exist only in `references/latest-apis.md` as `sensoryFeedback` (outside this slice). Symbol effects exist only in `references/image-optimization.md` (outside this slice).

---

## animation-basics.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/animation-basics.md`
Lines: 284
Read fully: yes

### Purpose

This file teaches the everyday SwiftUI animation split: implicit `.animation(_:value:)` versus explicit `withAnimation`, where to put the modifier, how to animate one property and not another, which stock curve to pick, and how to keep animation off the hot path. It is the file for a button toggle, a size or color change, or “why did everything animate.” It does not teach insertion/removal transitions, phase or keyframe sequences, or Liquid Glass.

### Key contents

State changes rebuild the view tree. SwiftUI interpolates animatable properties from the current render tree. The file says animations are additive and cancelable, always start from the current render, blend when interrupted, and run at about 60 fps.

Implicit form, marked good:

```swift
.animation(.spring, value: isExpanded)
```

The no-value `.animation(.spring)` is marked deprecated. That matches the `SKILL.md` rule that `.animation(_:value:)` always includes `value`.

Explicit form is `withAnimation` around the state write. The file’s rule: implicit when the animation is tied to one value and a precise subtree; explicit when a button or gesture causes the change.

Placement: put `.animation` after the modifiers that should animate. An `.animation` above `.frame` does not animate that frame.

Selective animation uses two modifiers. Size gets `.animation(.spring, value:)`. Color below it gets `.animation(nil, value:)` so the color snaps. An iOS 17+ alternative is the closure form:

```swift
.animation(.spring) {
    $0.frame(width: isExpanded ? 200 : 100, height: 50)
}
```

Properties outside that closure (the sample’s `foregroundStyle`) are not animated.

Timing table in the file:

| Curve | Use |
| --- | --- |
| `.spring` | Interactive elements, most UI |
| `.easeInOut` | Appearance changes |
| `.bouncy` | Playful feedback, labeled iOS 17+ |
| `.linear` | Progress indicators only |

Timing modifiers shown: `.speed(2.0)`, `.delay(0.5)`, `.repeatCount(3, autoreverses: true)`.

Concrete numbers:

| Example | Values |
| --- | --- |
| Good button | `withAnimation(.spring(response: 0.3, dampingFraction: 0.7))`, `.scaleEffect(isActive ? 0.95 : 1.0)` |
| Too slow | `.easeInOut(duration: 1.0)` on a tap |
| Mechanical | `.linear(duration: 0.5)` on a rectangle |
| Fast transforms | `scaleEffect` 1.5, `offset` x 50, `rotationEffect` 45° |
| Expensive layout | `frame` 150 vs 100, `padding` 50 vs 0 |
| Teaching frames | width 200 vs 100, height 50 |
| Scroll title | animate only when `offset.y < -50` changes, `.easeOut(duration: 0.2)` |
| Debug slow-mo | `#if DEBUG` `.linear(duration: 3.0).speed(0.2)` |

Disable animation with `.transaction { $0.animation = nil }` or `.transaction { $0.disablesAnimations = true }`. `.animation(.linear(duration: 0), value:)` is called a hack even though it includes `value`.

The debug `AnimationDebugModifier` conforms to `Animatable`, assigns `animatableData` to a `Double`, prints inside the setter, and applies `content.opacity(value)`.

Do: `.animation(_:value:)`, `withAnimation` for events, transforms over layout, narrow scope, a curve that matches the interaction.
Don’t: no-value `.animation(_:)`, layout animation on a hot path, a root-level animation, linear timing for ordinary UI, `withAnimation` on every scroll callback.

### Platform and version floors

The file names iOS 17+ only for `.bouncy` and for the closure form of `.animation`. It never names macOS, tvOS, watchOS, or visionOS. It never wraps samples in `#available`.

The bare names `.spring`, `.smooth` (used in other files in this slice), and `.bouncy` are written without parentheses. The one parenthesized spring is `.spring(response: 0.3, dampingFraction: 0.7)`. In Swift, a function with default arguments is not an `Animation` value until it is called. Bare `.spring` type-checks as `Animation` only when a static `Animation.spring` property exists. That property, along with `.smooth`, `.snappy`, and `.bouncy`, is the iOS 17 preset family in public SwiftUI docs. This pass did not open a local SDK interface. If that memory is right, most `.spring` samples in this file are unlabeled iOS 17 APIs, and `.spring()` would be the older `spring(response:dampingFraction:blendDuration:)` call. The file only puts the iOS 17 label on `.bouncy`.

The no-value `.animation(_:)` overload is the one deprecated when the `value` parameter arrived (iOS 15 in public docs). The file says “Deprecated!” and does not give that release.

`~60 fps` ignores ProMotion 120 Hz displays. The animation-vocabulary skill in this repo says 60 is the baseline and 120 is what newer displays do.

### Triggers

Route here for: implicit vs explicit SwiftUI animation, `.animation(_:value:)`, `withAnimation` around a toggle, animation modifier order, animate size but not color, `.animation(nil, value:)`, `withAnimation` vs no animation, `disablesAnimations`, transaction to turn animation off, spring vs easeInOut vs linear vs bouncy for a simple state change, `speed` / `delay` / `repeatCount`, scroll-offset threshold so a title does not animate every frame, transform (`scaleEffect`, `offset`, `rotationEffect`) instead of `frame` or `padding`.

### Exclusions

Insertion and removal go to `animation-transitions.md`. Transactions beyond a nil animation, `phaseAnimator`, `keyframeAnimator`, completion handlers, and `@Animatable` go to `animation-advanced.md`. Liquid Glass goes to `liquid-glass.md` and only when the user asked for it. Reduced motion is not in this file. `matchedGeometryEffect` is not in this skill. Web CSS, Framer Motion, and Reanimated do not belong here.

### Quality

- The early “good” samples animate `frame(width:height:)`. The performance section then says frame and padding changes are expensive and shows the same rectangle pattern as the bad case. Both passages are internally consistent as “teaching placement” versus “hot path,” and a router should treat the performance section as the one that wins for real UI.
- Samples are not gated, which misses the `SKILL.md` `#available` checklist whenever the preset springs are iOS 17-only.
- No `accessibilityReduceMotion` handling. `ui-ux-pro-max`’s `swiftui.csv` row 35 treats that environment value as high severity.
- The rectangle demo uses `onTapGesture`. `accessibility-patterns.md` says tappable controls should be `Button`s. Fine for a snippet, wrong if copied as production guidance.
- `AnimationDebugModifier` compiles as a struct with `animatableData`. Opacity is only meaningful for 0...1. It is a debug probe, not a pattern to ship.
- No broken relative links. The table-of-contents anchors match the headings.

---

## animation-transitions.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/animation-transitions.md`
Lines: 328
Read fully: yes

### Purpose

This file separates property animation (a view that stays in the tree) from transitions (a view inserted or removed). It covers built-in transitions, asymmetric insert/remove, custom transitions before and after iOS 17, view identity, and the `Animatable` protocol including `AnimatablePair`. The iOS 26 `@Animatable` / `AnimatableValues` pointer is a cross-link into `animation-advanced.md`, not a full treatment.

### Key contents

Property animation example: one `Rectangle` whose `frame` depends on `isExpanded`, plus `.animation(.spring, value:)`.
Transition example: `if showDetail { DetailView().transition(.scale) }`.

The animation context has to outlive the view being removed. Good: `.animation(.spring, value: showDetail)` on the parent `VStack`, or `withAnimation(.spring)` around the toggle. Bad: `.animation` inside the `if`, and a toggle with no animation at all (the transition is ignored and the view pops).

Built-in transitions:

| Transition | Effect as written |
| --- | --- |
| `.opacity` | Fade. Called the default |
| `.scale` | Scale up/down |
| `.slide` | From the leading edge |
| `.move(edge:)` | From a chosen edge |
| `.offset(x:y:)` | By a fixed offset |

Combine with `.combined(with:)`. The chain example adds `.offset(y: 20)`.

Asymmetric sample: insertion `.scale.combined(with: .opacity)`, removal `.move(edge: .bottom).combined(with: .opacity)`. The file says a symmetric `.slide` can feel awkward when insert and remove should differ.

Pre-iOS 17 custom transition: `BlurModifier` with `radius: CGFloat`, applied through `AnyTransition.modifier(active:identity:)`. Usage `.transition(.blur(radius: 10))`. Identity radius is 0.

iOS 17+ `Transition` protocol: `BlurTransition.body(content:phase:)` sets blur to `0` when `phase.isIdentity` and to `radius` otherwise, and opacity to `1` or `0` the same way. Usage `.transition(BlurTransition(radius: 10))`.

Identity: an `if/else` with two `Rectangle`s, or `.id(flag)`, changes identity and runs a transition. The same view with a ternary `frame` and `.animation` is a property animation.

`Animatable` requires `animatableData: VectorArithmetic`. `ShakeModifier` stores `shakeCount: Double`, maps it through `animatableData`, and offsets by `sin(shakeCount * .pi * 2) * 10`. Call pattern: `shakeCount += 3`, `.shake(count:)`, `.animation(.default, value: shakeCount)`. A modifier that omits `animatableData` is described as silently using `EmptyAnimatableData` and jumping to the final value.

Below iOS 26, two properties use `AnimatablePair<CGFloat, Double>` (`scale`, `rotation` in degrees). Three properties nest `AnimatablePair<AnimatablePair<CGFloat, CGFloat>, Double>` for x, y, and rotation. iOS 26+ should use `@Animatable` or `AnimatableValues` instead. The link target is `animation-advanced.md#animatable-macro-ios-26`. That heading exists (`## @Animatable Macro (iOS 26+)`). The file `animation-advanced.md` exists. The slug was not rendered in a preview.

Do: transition on the appearing view, animation context outside the `if` or via `withAnimation`, explicit `animatableData`, `AnimatablePair` under iOS 26, asymmetric transitions when the directions differ.
Don’t: animation modifier inside the conditional, missing `animatableData`, inline `.blur` / `.opacity` used as a fake transition, expecting a property animation after an identity change.

The Do line “Place transitions outside conditional structures” disagrees with every good sample, which puts `.transition` inside the `if` and puts `.animation` outside. The Don’t line is the accurate one: do not put the animation modifier inside the conditional.

### Platform and version floors

- Custom `Transition` protocol: labeled iOS 17+. No macOS floor (public docs pair this with macOS 14; the file does not say so).
- `AnimatablePair`: “deployment targets below iOS 26.”
- `@Animatable` / `AnimatableValues`: iOS 26+, details in the other file.
- No watchOS, tvOS, or visionOS floors.
- Samples are not wrapped in `#available`.

### Triggers

Route here for: `.transition`, `AnyTransition`, insert/remove, `.opacity` / `.scale` / `.slide` / `.move` / `.offset` transitions, `.combined(with:)`, `.asymmetric`, “transition ignored,” “animation inside if doesn’t run on removal,” `.id()` causing a transition, `Animatable`, `animatableData`, `AnimatablePair`, `EmptyAnimatableData`, a shake modifier, custom `Transition` / `TransitionPhase` / `isIdentity`.

### Exclusions

Ordinary `.animation(_:value:)` and `withAnimation` timing stay in `animation-basics.md` unless the view is entering or leaving. `phaseAnimator`, `keyframeAnimator`, completion closures, and the `@Animatable` macro stay in `animation-advanced.md`. Shared-element / hero movement (`matchedGeometryEffect`) is absent. CSS “shared element transition” is the vocabulary skill’s term, not this API.

### Quality

- `BlurModifier` does not conform to `Animatable` and has no `animatableData`. Later on the same page, omitting `animatableData` is a silent failure. `AnyTransition.modifier` only interpolates when the modifier is animatable. The pre-iOS 17 blur sample is the bug the shake section warns about. The iOS 17 `BlurTransition` that branches on `phase.isIdentity` matches Apple’s usual pattern (the system interpolates the resulting animatable attributes). The file never mentions `TransitionPhase.value` or the `willAppear` / `identity` / `didDisappear` cases. Those members were not re-checked against a header here.
- The quick-reference Do sentence about placing transitions outside the `if` is wrong relative to the samples.
- The cross-link file exists. No missing file path in this document.
- `.slide` “from the leading edge” matches the usual SwiftUI description (insert from leading, remove toward trailing). Not re-rendered here.

---

## animation-advanced.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/animation-advanced.md`
Lines: 429
Read fully: yes

### Purpose

This file is the advanced half of SwiftUI motion: `Transaction` and `withTransaction`, per-phase timing, keyframe tracks, completion callbacks, and the iOS 26 `@Animatable` macro. Use it when `withAnimation` and `.transition` are not enough, or when the user names `phaseAnimator`, `keyframeAnimator`, or `AnimatableValues`.

### Key contents

`withAnimation(.default)` is described as shorthand for building a `Transaction(animation:)` and calling `withTransaction`. The quick reference says the inverse: `withTransaction` is the explicit form of `withAnimation`. Same claim.

`.transaction { t in t.animation = .default }` is called out as behaving like the deprecated no-value `.animation(_:)`: it animates every state change.

Precedence rule in the file: implicit animations override explicit ones, and the later modifier in the tree wins. The sample sets `withAnimation(.linear)` inside a button and `.animation(.bouncy, value: flag)` on that button, and says `.bouncy` wins.

Disable with `t.disablesAnimations = true` or `$0.animation = nil`. Same two tools as animation-basics.

Custom `TransactionKey` (labeled iOS 17+): `ChangeSourceKey` with `defaultValue` `"unknown"`, a `changeSource` string on `Transaction`, set to `"server"` before `withTransaction`. The view then picks `.smooth` for `"server"` and `.bouncy` otherwise.

`phaseAnimator` (labeled iOS 17+):

| Sample | Phases | Effect |
| --- | --- | --- |
| Shake | `[0.0, -10.0, 10.0, -5.0, 5.0, 0.0]`, `trigger` | `offset(x:)` |
| Infinite | `[1.0, 1.2, 1.0]`, no trigger | `scaleEffect` |
| Enum `BouncePhase` | `initial` 1.0, `up` 1.2, `down` 0.9, `settle` 1.0 | `scaleEffect` |
| Per-phase timing | `[0, -20, 20]` | `-20` → `.bouncy`, `20` → `.linear`, default `.smooth` |

Each phase change is its own animation. `trigger` is for one-shot. Omitting `trigger` loops. The file rejects `DispatchQueue.main.asyncAfter` chains (`easeOut(duration: 0.1)`, then +0.1s, then +0.2s).

`keyframeAnimator` (labeled iOS 17+). Tracks run in parallel. Initial struct `AnimationValues` with `scale: CGFloat = 1.0` and `verticalOffset: CGFloat = 0`.

Keyframe types:

| Type | Behavior in the file |
| --- | --- |
| `CubicKeyframe` | Smooth interpolation |
| `LinearKeyframe` | Straight line |
| `SpringKeyframe` | Spring physics |
| `MoveKeyframe` | Instant jump |

Bounce track: `SpringKeyframe(1.2, duration: 0.15)`, `SpringKeyframe(0.9, duration: 0.1)`, `SpringKeyframe(1.0, duration: 0.15)` on scale. `LinearKeyframe(-20, duration: 0.15)` then `LinearKeyframe(0, duration: 0.25)` on vertical offset.

Bell: rotation `CubicKeyframe` values 15, -15, 10, -10, 0, each `duration: 0.1` (0.5s of rotation keyframes). Scale `CubicKeyframe(1.1, duration: 0.25)` then `CubicKeyframe(1.0, duration: 0.25)`.

`KeyframeTimeline` (labeled iOS 17+) builds the same scale track and reads `timeline.value(time: 0.25)`. The comment does not claim the numeric result.

Completions (labeled iOS 17+): `withAnimation(.spring) { } completion: { }` runs once for that call. For a completion that must re-arm, use `.transaction(value: bounceCount)` and `transaction.addAnimationCompletion`. Scale in that sample is `bounceCount % 2 == 0 ? 1.0 : 1.2`. A `.transaction` without `value` is claimed to register a completion that fires only once ever.

`@Animatable` (labeled iOS 26+) synthesizes `animatableData`. `@AnimatableIgnored` skips `drawClockwise` on a `Wedge` shape with `startAngle` and `endAngle`. The manual version stores `AnimatablePair(startAngle.radians, endAngle.radians)`.

The file says to conform `ViewModifier` to `Animatable` directly. `AnimatableModifier` is soft-deprecated in SDK 27. The macro works for any `Animatable` type, not only `Shape`. Source line: WWDC25 session 256, “What’s new in SwiftUI.”

Use a hand-written `animatableData` when the interpolated value is clamped or wrapped. iOS 26+ sample uses `AnimatableValues<CGFloat, CGFloat>`, reads `newValue.value.0` and `newValue.value.1`, clamps amplitude with `min(max(..., 0), maxAmplitude)`, and wraps phase with `truncatingRemainder(dividingBy: 2 * .pi)`. Earlier OS versions use `AnimatablePair` and `.first` / `.second`.

### Platform and version floors

| API as labeled | Floor in the file |
| --- | --- |
| `withTransaction`, `.transaction`, `disablesAnimations` | Quick reference says all iOS versions |
| `TransactionKey`, `phaseAnimator`, `keyframeAnimator`, `KeyframeTimeline`, `withAnimation` completion, `addAnimationCompletion` | iOS 17+ |
| `@Animatable`, `@AnimatableIgnored`, `AnimatableValues` | iOS 26+ |
| `AnimatableModifier` | Soft-deprecated in SDK 27 |

No macOS, watchOS, tvOS, or visionOS floors. The “all iOS versions” transaction section still uses `.bouncy` and `.smooth`, which animation-basics only partly labels as iOS 17. No `#available` in the samples. `SKILL.md`’s checklist would require gates.

### Triggers

Route here for: `Transaction`, `withTransaction`, `TransactionKey`, implicit overriding explicit, `phaseAnimator`, `PhaseAnimator`, multi-step shake or bounce without `DispatchQueue`, `keyframeAnimator`, `KeyframeAnimator`, `KeyframeTrack`, `CubicKeyframe`, `LinearKeyframe`, `SpringKeyframe`, `MoveKeyframe`, `KeyframeTimeline`, animation completion, `addAnimationCompletion`, `@Animatable`, `@AnimatableIgnored`, `AnimatableValues`, `AnimatableModifier` deprecation.

`SKILL.md`’s description already lists `AnimatableValues` as a trigger for the whole skill.

### Exclusions

A single spring on a toggle stays in animation-basics. View insertion stays in animation-transitions unless the user is implementing `animatableData` for a custom modifier. Do not send CSS `@keyframes` percentage stops here. Do not send Reanimated `withSpring` here.

### Quality

- `AnimatableValues` and `newValue.value.0` are unusual. The same names appear in `SKILL.md` and in `latest-apis.md` (outside this slice, checked only because this file cites the macro). This pass did not compile them. Treat the tuple access as unverified SDK surface.
- The precedence rule (implicit wins) is asserted, not demonstrated with a runnable project here.
- “Completion without `value` fires once ever” is asserted. Not executed here.
- `KeyframeTimeline.value(time:)` is asserted. Not checked against a header.
- No `matchedGeometryEffect`, no velocity-from-drag into a spring, no `spring(duration:bounce:)`, no `interpolatingSpring(mass:stiffness:damping:)`, no `CustomAnimation`.
- The link target used by animation-transitions resolves to a real heading in this file.
- Manual `asyncAfter` is correctly shown as the bad pattern.

---

## liquid-glass.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/liquid-glass.md`
Lines: 441
Read fully: yes

### Purpose

This is the iOS 26 Liquid Glass API sheet: `glassEffect`, `Glass` styles, `GlassEffectContainer`, glass button styles, morphing with `glassEffectID`, and material fallbacks. The first rule, repeated from `SKILL.md`, is to use it only when the user explicitly asks. It is not a general materials or animation file.

### Key contents

Availability block:

```swift
if #available(iOS 26, *) {
    // Liquid Glass
} else {
    // materials
}
```

`glassEffect(_:in:)` signature as written: `Glass = .regular`, shape default `DefaultGlassEffectShape()`. The comment says the default shape is a capsule.

Shapes shown: `.rect(cornerRadius: 16)`, `.circle`, `.capsule` with horizontal padding 20 and vertical padding 10.

`Glass` styles the file says exist: `.regular`, `.clear`, `.identity`. It says there is no `.prominent`. Emphasis is tint opacity, for example `.regular.tint(.blue)` or `.regular.tint(.red.opacity(0.3))`.

`.interactive()` is only for controls that respond to input. Combined form: `.regular.tint(.blue).interactive()`.

`GlassEffectContainer` exists because glass cannot sample other glass. Nearby glass in different containers looks inconsistent. `GlassEffectContainer(spacing: 24)` should match the layout `HStack(spacing: 24)`. Source cited: WWDC25 session 323, “Build a SwiftUI app with the new design.”

Button styles: `.buttonStyle(.glass)` and `.buttonStyle(.glassProminent)`. A custom button applies `.glassEffect(.regular.interactive(), in: .capsule)` on the button, not only the style.

Morphing requirements written in the file:

1. Same `glassEffectID` on both views.
2. Same `@Namespace`.
3. Wrapped in `GlassEffectContainer`.
4. Animation on the container or parent (sample uses `.animation(.smooth, value: isExpanded)`).

`glassEffectUnion(id:namespace:)` keeps separate views while drawing one glass union. The id is optional. Availability written here: iOS 26+, macOS 26+, tvOS 26+, watchOS 26+. Unavailable on visionOS.

Modifier order: font, foreground, padding, then `glassEffect` last. Glass before padding is wrong.

Examples and numbers:

| Example | Numbers and APIs |
| --- | --- |
| Toolbar | `GlassEffectContainer(spacing: 16)`, `HStack(spacing: 16)`, icon `.font(.title2)`, `.frame(width: 44, height: 44)`, `.glassEffect(.regular.interactive(), in: .circle)` |
| Card | `.glassEffect(.regular, in: .rect(cornerRadius: 20))` or `.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))`, `VStack` spacing 8 |
| Segmented control | container spacing 4, padding 4, button padding horizontal 16 and vertical 8, selected glass `.regular.tint(.accentColor.opacity(0.4)).interactive()`, others `.regular.interactive()`, shape `.capsule`, `withAnimation(.smooth)`, `glassEffectID` |

Fallback materials, from closest-to-glass toward opaque: `.ultraThinMaterial`, `.thinMaterial`, `.regularMaterial`, `.thickMaterial`, `.ultraThickMaterial`. Helper `glassEffectWithFallback` defaults glass `.regular`, shape `.rect`, material `.ultraThinMaterial`.

Design notes: toolbar icons are monochrome; `tint` only when it means something. Partial-height sheets are Liquid Glass by default; remove custom `presentationBackground(_:)` so the system material shows. Sheets “morph out of the glass controls that present them using `navigationZoomTransition`.” An automatic scroll-edge effect already blurs content under system bars; custom darkening behind bar items fights it.

Do: container for grouped glass, glass after layout, `.interactive()` only on controls, matching spacing, material fallbacks, consistent shapes, remove custom sheet backgrounds.
Don’t: glass on everything, `.interactive()` on static content, mixed corner radii, missing version checks, glass before padding or frame, nested containers without a reason, custom toolbar darkening. Toolbar structure itself belongs in `toolbar-patterns.md` (that file exists).

Checklist: `#available(iOS 26, *)`, container, modifier order, interactive only on controls, `glassEffectID` plus namespace, consistent shape and spacing, tint opacity instead of `.prominent`.

### Platform and version floors

The overview says all Liquid Glass APIs require iOS 26 and shows only `#available(iOS 26, *)`. One later paragraph adds macOS 26, tvOS 26, and watchOS 26 for `glassEffectUnion`, and excludes visionOS. The other platforms are not given a fallback sample. There is no Xcode version in this file. `.smooth` is used for the segmented morph and is an iOS 17-era preset name; inside an iOS 26 branch that is moot.

### Triggers

Route here only after the user asks for Liquid Glass, glass, or the iOS 26 material: `glassEffect`, `Glass.regular` / `.clear` / `.identity`, `.interactive()`, `GlassEffectContainer`, `.buttonStyle(.glass)`, `.buttonStyle(.glassProminent)`, `glassEffectID`, `glassEffectUnion`, morphing glass, capsule glass chips, “what replaced the toolbar material on iOS 26.”

### Exclusions

Do not route here for a general blur, a web glassmorphism mock, or `backdrop-filter`. Those are `apple-design` (web) or `ui-ux-pro-max` style search. Do not introduce Liquid Glass while implementing an unrelated SwiftUI screen. Toolbar overflow, spacers, and minimization stay in `toolbar-patterns.md`. Ordinary `.ultraThinMaterial` on older OS versions can be answered from this file’s fallback list, and the implementation should not call `glassEffect` unless iOS 26 is available.

### Quality

- `navigationZoomTransition` is backticked as if it were a symbol. This file never calls it. Elsewhere in the same skill, the names diverge. `toolbar-patterns.md` (read only to check this name) shows `.matchedTransitionSource(id:in:)` and `.navigationTransition(.zoom(sourceID:in:))` with floors iOS 18+, macOS 15+, tvOS 18+, watchOS 11+, visionOS 2+. `latest-apis.md` (presentations section only) uses the prose label `navigationZoomTransition` and then shows `.navigationTransitionSource(id:namespace:)` and `.navigationTransitionDestination(id:namespace:)`, attributed to WWDC25 session 323. A router must not collapse those three spellings into one call.
- `ToolbarButton.body` calls `.glassEffect` with no `#available` and no `@available` on the type. `GlassToolbar` only branches at the call site. Swift checks availability per declaration, so a deployment target below iOS 26 rejects `ToolbarButton` even though the parent is gated. `GlassCard` and the segmented control put `glassEffect` inside `if #available` in `body`, which is the pattern that actually compiles. `glassEffectWithFallback` takes a `Glass` parameter, so the function signature itself names an iOS 26 type. Not compiled in this pass. Likely availability holes, and they contradict the file’s own fallback policy.
- The helper’s default shape is `.rect`. The prose default for `glassEffect()` is a capsule. Callers who omit the shape do not get the same shape the basic example describes.
- The segmented `ForEach(Array(options.enumerated()), id: \.offset)` uses offset identity. `SKILL.md` says `ForEach` must not use `.indices` or `\.offset`.
- The segmented `glassEffectID` is `"selected"` for the current index and `"option\(index)"` otherwise. Both buttons exist at once, and the shared id moves. The morphing section’s four rules describe an if/else pair that shares one stable id. This is a second, unexplained pattern. It may be intentional. It is not the pattern the requirements list describes.
- `.glassProminent` as a button style is real in the file and is distinct from the `Glass` value `.prominent`, which the file says does not exist. Keep that split.
- `toolbar-patterns.md` link target exists. WWDC session URLs in this file are titles plus session numbers, not fetched over HTTP.
- No reduced-transparency fallback. `apple-design` has `prefers-reduced-transparency`. This file’s pre-iOS 26 path is always a material, with no `accessibilityReduceTransparency` branch.

---

## accessibility-patterns.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/accessibility-patterns.md`
Lines: 215
Read fully: yes

### Purpose

This is the general SwiftUI accessibility sheet for this skill: Dynamic Type, traits, decorative images, grouping, and custom controls. It is short on purpose. Chart VoiceOver and audio graphs are a different file. Keyboard focus is a different file. Reduced motion is absent.

### Key contents

Core rule, same as `SKILL.md`: prefer `Button` over `onTapGesture`. `Button` supplies VoiceOver, focus, and traits.

Text styles that scale: `.largeTitle`, `.title`, `.title2`, `.title3`, `.headline`, `.subheadline`, `.body`, `.callout`, `.footnote`, `.caption`, `.caption2`.

Custom fonts:

- `.custom("SourceSerif4-Semibold", size: 28, relativeTo: .title2)` tracks title2.
- `.custom("SourceSerif4-Regular", size: 17)` tracks body, because `relativeTo` is omitted.
- `.custom("AvenirNext-Regular", size: 17, relativeTo: .body)` with an icon.

`@ScaledMetric` for non-text sizes. Avatar `60.0`, spacing `12.0`. Icon `@ScaledMetric(relativeTo: .body)` default `18.0`, beside an `HStack(spacing: 8)`.

Traits: `accessibilityAddTraits(item.isSelected ? [.isSelected, .isButton] : .isButton)`. `.disabled(true)` so VoiceOver says “Dimmed.”

Images: `Image(decorative: "confetti")` for asset decorations. Informative images keep a label, for example `.accessibilityLabel("Receipt")`. Decorative SF Symbols use `.accessibilityHidden(true)`, not `Image(decorative:)`.

Grouping:

| `accessibilityElement(children:)` | Behavior in the file |
| --- | --- |
| `.combine` | One element. Child labels joined by commas |
| `.ignore` | Container label replaces children. Sample label `"\(item.name), \(item.price)"` |
| `.contain` | Container name on enter and exit. Sample label `"Tab bar"` |

Custom controls:

- `accessibilityElement()` then `accessibilityValue("Page \(selectedIndex + 1) of \(pageCount)")` and `accessibilityAdjustableAction` for `.increment` / `.decrement`, with bounds checks and `@unknown default`.
- `accessibilityRepresentation { Toggle(label, isOn: $isOn) }` so a custom row behaves like a toggle.
- `accessibilityLabeledPair(role:id:in:)` with roles `.label` and `.content`, id `"volume"`, and a `@Namespace`.

Checklist: `Button`, Dynamic Type fonts, `@ScaledMetric`, hide decorative images, group with `accessibilityElement(children:)`, labels when the default is unclear, `accessibilityRepresentation`, `accessibilityAdjustableAction`, logical VoiceOver order.

### Platform and version floors

None. No iOS, macOS, watchOS, tvOS, or visionOS release is named. No `#available`. `accessibilityLabeledPair` is a relatively new API in public docs. This pass did not confirm the release. A router should not assume it is safe on the deployment target that the rest of this file implies.

### Triggers

Route here for: SwiftUI VoiceOver labels, Dynamic Type, `@ScaledMetric`, `Font.custom(_:size:relativeTo:)`, `accessibilityAddTraits`, `.isSelected`, decorative `Image`, `accessibilityHidden`, `accessibilityElement(children:)`, `.combine` / `.ignore` / `.contain`, `accessibilityAdjustableAction`, `accessibilityRepresentation`, `accessibilityLabeledPair`, “Button instead of onTapGesture” for accessibility.

### Exclusions

Chart describe / audio graph / `AXChartDescriptor` go to `charts-accessibility.md`. `@FocusState`, `.focusable`, and key commands go to `focus-patterns.md`. String catalogs and RTL go to `localization.md`. `accessibilityReduceMotion`, increase contrast, differentiate without color, rotors, `accessibilityHint`, `accessibilitySortPriority`, and `accessibilityAnnouncement` are not in this file. Web `prefers-reduced-motion` and ARIA go to the Emil skills or `ui-ux-pro-max` web guidelines.

### Quality

- Agrees with `SKILL.md` on `Button` and with `localization.md` on text styles instead of fixed sizes. Localization does not mention `@ScaledMetric`. The two files complement each other.
- The traits ternary mixes an array literal with a single trait. `AccessibilityTraits` is an option set, so that form usually type-checks. Not compiled here.
- `accessibilityElement()` with no `children` argument uses the framework default (`.ignore` in long-standing SwiftUI). The file does not say that.
- No broken links. No cross-links to the chart or focus files, so a router cannot rely on this page to hand off.

---

## focus-patterns.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/focus-patterns.md`
Lines: 299
Read fully: yes

### Purpose

This is keyboard, remote, and focus-engine guidance: `@FocusState`, making non-text views focusable, focused values for menus, default focus, focus sections, focus rings, and search-field focus. It matches two `SKILL.md` checklist lines: `@FocusState` is `private`, and a tap gesture must not also write `@FocusState` on a `.focusable()` view.

### Key contents

`@FocusState` is `private`. One field uses `Bool` and `.focused($isFocused)`. Several fields use an optional `Hashable` enum and `.focused($focusedField, equals:)`. Assign the enum to move focus. Assign `nil` to dismiss the keyboard.

`.focused($bool)` is true when that view or any focusable descendant is focused. `.focused($enum, equals:)` is true only for that view. The sample uses one `@FocusState` of enum `Focus` with `.container` and `.field` to tell those cases apart.

`@Environment(\.isFocused)` is read-only and follows the nearest focusable ancestor. Sample background is `Color.accentColor.opacity(0.1)` versus `.clear`.

`.focusable()` lets a non-text view take focus, `onKeyPress`, and `onDeleteCommand`. Sample draws `.border(isFocused ? Color.accentColor : .clear)`.

`.focusable(_:interactions:)` is labeled iOS 17+. `FocusInteractions`:

| Value | Meaning in the file |
| --- | --- |
| `.activate` | Button-like. Focusable when keyboard navigation is on |
| `.edit` | Keyboard or Digital Crown input |
| `.automatic` | Platform default, both |

Use `.activate` so a custom button matches system keyboard navigation.

`@Entry` on `FocusedValues` must be optional with the implicit `nil` default. Sample: `@Entry var selectedDocument: Binding<Document>?`. Publish with `.focusedValue(\.selectedDocument, $document)` or scene-scoped `.focusedSceneValue`. Read with `@FocusedValue` or `@FocusedBinding` (the binding wrapper). `@FocusedObject` is labeled iOS 16+ for `ObservableObject`, published with `.focusedObject` and read as `@FocusedObject var model: MyModel?`. Scene form: `.focusedSceneObject(_:)`.

`.defaultFocus(_:_:priority:)` is labeled iOS 17+, macOS 13+, tvOS 16+. Prefer it over setting `@FocusState` in `onAppear`. `.automatic` applies on window appearance and programmatic focus changes. `.userInitiated` also applies during user navigation. Sample defaults to `.email`.

`prefersDefaultFocus(_:in:)`, `.focusScope(_:)`, and `@Environment(\.resetFocus)` are labeled macOS, tvOS, and watchOS, with no releases. `resetFocus(in: scopeID)` uses a `@Namespace`.

`.focusSection()` is labeled macOS 13+ and tvOS 15+. It keeps directional focus from skipping a spatially separated stack. iOS is not listed.

`.focusEffectDisabled()` hides the system focus ring or hover effect. `isFocusEffectEnabled` reads that state.

`.searchFocused(_:)` and `.searchFocused(_:equals:)` bind the nearest `.searchable` field. Setting the flag to `true` focuses search.

Pitfalls:

- `.focusable()` plus `.focused()` already focuses on click. An extra `.onTapGesture { isFocused = true }` evaluates the body twice and drops focus, so `onDeleteCommand` never sticks. This is the `SKILL.md` checklist item.
- The same enum case on two fields is ambiguous. SwiftUI picks the first and warns at runtime.
- `@FocusState` in `.onAppear` can run before the tree is ready. Prefer `.defaultFocus`. `DispatchQueue.main.async` is a last resort.
- `TextField` and `SecureField` are focusable without `.focusable()`. Stacks, shapes, and images are not. A `.focused` binding on them does nothing until `.focusable()` is added.

### Platform and version floors

| API | Floor written in the file |
| --- | --- |
| `.focusable(_:interactions:)` | iOS 17+ |
| `@FocusedObject` | iOS 16+ |
| `.defaultFocus` | iOS 17+, macOS 13+, tvOS 16+ |
| `.focusSection()` | macOS 13+, tvOS 15+ |
| `prefersDefaultFocus`, `.focusScope`, `resetFocus` | macOS, tvOS, watchOS. No versions. No iOS |
| `.searchFocused`, `.focusEffectDisabled`, `isFocused`, `onKeyPress`, `@FocusedBinding`, `@Entry` on `FocusedValues` | No floors |

These floors were not re-checked against an SDK. `defaultFocus` in particular should be confirmed before a router treats iOS 17 as the introduction release. Some public docs have placed that modifier earlier. This pass did not resolve that.

### Triggers

Route here for: `@FocusState`, `.focused`, keyboard focus in SwiftUI, dismiss keyboard, `.focusable`, `FocusInteractions`, `onDeleteCommand`, `onKeyPress` on a SwiftUI view, `@FocusedValue`, `@FocusedBinding`, `@FocusedObject`, `.focusedSceneValue`, menu commands enabled by the focused document, `.defaultFocus`, `DefaultFocusEvaluationPriority`, `.focusSection`, `resetFocus`, `.focusEffectDisabled`, `.searchFocused`, focus that appears and then vanishes, duplicate `equals:` cases.

### Exclusions

VoiceOver labels, traits, and Dynamic Type stay in `accessibility-patterns.md`. Text localization stays in `localization.md`. Web `:focus-visible` and `prefers-reduced-motion` stay in the Emil review skill. The file does not cover focus on `Chart` selection or Liquid Glass.

### Quality

- `@FocusedObject` is specified for `ObservableObject` only. `SKILL.md` prefers `@Observable` and `@State` on iOS 17+. This file does not say whether `@FocusedObject` works with `@Observable`.
- `DispatchQueue.main.async` as a focus fix conflicts in spirit with `ui-ux-pro-max` swiftui.csv row 32, which treats `DispatchQueue.main` as the bad example versus `@MainActor`. Different problems (timing versus thread). The file already ranks `defaultFocus` first.
- No broken links. No cross-link to accessibility-patterns, so the `Button` versus `.focusable()` split has to be made by the router.
- Agrees with `SKILL.md` on private `@FocusState` and on the redundant tap-gesture write.

---

## text-patterns.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/text-patterns.md`
Lines: 36
Read fully: yes

### Purpose

This file answers one question: for a single `Text`, when is the string localized, and when is it verbatim. Broader catalogs, bundles, RTL, and formatters are `localization.md`. Rich text and Markdown are `styled-text-editing.md`. Both pointers are in the header.

### Key contents

Default is `Text("…")`. `Text(verbatim:)` is only for a literal that must not be localized.

| Input | Call | Result in the file |
| --- | --- | --- |
| Localized literal | `Text("Save")` | Key looked up in `Localizable.strings` if that file exists |
| `String` variable | `Text(filename)` | Skips localization. No `verbatim` |
| Non-localized literal | `Text(verbatim: "pencil")` | Not looked up |

Decision flow: a `String` variable or other dynamic value goes to `Text(variable)`. A literal meant to be localized goes to `Text("…")`. A literal that must stay as written goes to `Text(verbatim:)`.

### Platform and version floors

None.

### Triggers

Route here for: `Text(verbatim:)`, “is this `Text` localized,” a filename or other runtime string shown in `Text`, the difference between a string literal and a `String` variable in `Text`.

### Exclusions

String Catalogs, `#bundle`, `LocalizedStringResource`, interpolation, plural, dates, currency, RTL, and translator comments go to `localization.md`. `TextEditor`, `AttributedString`, and Markdown go to `styled-text-editing.md`.

### Quality

- The lookup sentence says `Localizable.strings`. `localization.md` says most projects use String Catalogs (`.xcstrings`), and that existing `.strings` / `.stringsdict` projects should stay on those files. Both can be true. A router that stops at this 36-line file will under-specify catalogs.
- Header paths are written `references/localization.md` and `references/styled-text-editing.md`. Those paths exist from the skill root. Resolved relative to this file’s directory they would be `references/references/...`, which does not exist. The targets themselves exist. `localization.md` and `styled-text-editing.md` use the same skill-root-style backticks back to `references/text-patterns.md`.
- Agrees with localization.md that a `String` variable skips localization and that `Text(verbatim:)` is the opt-out for literals.

---

## styled-text-editing.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/styled-text-editing.md`
Lines: 198
Read fully: yes

### Purpose

This file is rich text in SwiftUI: the attributed `TextEditor`, selection, attribute edits, font resolution, formatting constraints, and the small Markdown subset that `Text` understands. The header sends ordinary verbatim-versus-localized questions back to `text-patterns.md`.

### Key contents

Header floors: attributed `TextEditor`, `AttributedTextSelection`, and `AttributedTextFormattingDefinition` require iOS 26, macOS 26, or visionOS 26. `TextEditor` is unavailable on watchOS and tvOS.

Three initializers, as written:

| Initializer | Floor in the file |
| --- | --- |
| `TextEditor(text: Binding<String>)` | iOS 14+ |
| `TextEditor(text: Binding<String>, selection: Binding<TextSelection?>)` | iOS 18+ |
| `TextEditor(text: Binding<AttributedString>, selection: Binding<AttributedTextSelection>?)` | iOS 26+ |

An `AttributedString` binding is a rich-text editor with system bold, italic, and standard commands. Pass the selection binding when custom controls must read or change the selection. Without it, the selection cannot be read.

`AttributedTextSelection` is `Equatable` and `Sendable`. `indices(in:)` is `.insertionPoint(index)` or `.ranges(rangeSet)`. Initializers: `init()`, `init(range:)`, `init(ranges:)`, `init(insertionPoint:typingAttributes:)`. `affinity(in:)` returns `TextSelectionAffinity`. A selection may be a `RangeSet`. Do not assume one `Range`.

`typingAttributes(in:)` is the `AttributeContainer` for the next typed characters, including a bare caret. Sample: `foregroundColor ?? .primary`. `attributes(in:)[\.underlineStyle]` is a sequence used to detect mixed underline.

`AttributedString.transformAttributes(in:body:)` takes the selection `inout`. Samples toggle `underlineStyle` between `nil` and `.single`, and set `foregroundColor`. An insertion point updates typing attributes, which is why the selection is `inout`.

Fonts are declarative. Read `@Environment(\.fontResolutionContext)` (`Font.Context`) and `font.resolve(in:)` to get `Font.Resolved` with `isBold`, `isItalic`, and `weight`. Toggle with `font.bold(!resolved.isBold)` and `font.italic(!resolved.isItalic)`. An unstyled run has no font attribute. The sample uses `container.font ?? .default` so Dynamic Type and inherited fonts stay intact. Buttons are `Button("Bold", systemImage: "bold")` and the italic equivalent.

Replacing text: `replaceSelection(&selection, with:)` and `replaceSelection(&selection, withCharacters:)`. Foundation `transform(updating:)` takes attributed-string ranges, not `AttributedTextSelection`.

`AttributedTextFormattingDefinition` has a `Scope: AttributeScope` and a `body`. Sample `BrandFormatting` allows `foregroundColor` and `font`, and constrains color with `ValueConstraint(for: \.foregroundColor, values: [.primary, .brandRed], default: .primary)`. Custom constraints conform to `AttributedTextValueConstraint` and implement `constrain(_:)`. Apply with `.attributedTextFormattingDefinition(BrandFormatting())`. The file says the name is not `textFormattingDefinition(_:)`. Other overloads take an `AttributeScope` type or a key path on `AttributeScopes` when the goal is only to limit which attributes survive. Attributes outside the scope are dropped.

Markdown in a localized `Text` literal is inline only: emphasis, strong, strikethrough, inline code, and links. Samples: `Text("This is **bold** and *italic*")` and `Text("Visit [Apple](https://www.apple.com)")`. Not supported: headings, lists, block quotes, code blocks, tables, images, hard or soft breaks. The file says `Text` parses with `inlineOnlyPreservingWhitespace`, so `#` and `-` stay literal and newlines stay whitespace. A `String` interpolation skips both localization and Markdown. Block Markdown should be parsed into `AttributedString` with `AttributedString.MarkdownParsingOptions` and laid out as separate views. Read-only color is an `AttributedString` range plus `foregroundColor`, then `Text(styled)`. Prefer `foregroundStyle(_:)` over `foregroundColor(_:)` on `Text` because it accepts any `ShapeStyle`.

### Platform and version floors

Attributed APIs: iOS 26, macOS 26, visionOS 26. `TextEditor` unavailable on watchOS and tvOS. The iOS 14 and iOS 18 initializers are labeled with iOS versions only. No Xcode version. No `#available` sample, despite the header floor. `SKILL.md` would want a gate and a plain `TextEditor(text:)` fallback.

### Triggers

Route here for: attributed `TextEditor`, `AttributedTextSelection`, `TextSelection`, rich text editor, `transformAttributes`, `typingAttributes`, `fontResolutionContext`, `Font.Resolved`, `replaceSelection`, `AttributedTextFormattingDefinition`, `ValueConstraint`, `attributedTextFormattingDefinition`, Markdown in `Text`, `inlineOnlyPreservingWhitespace`, bold and italic toggles in a SwiftUI editor.

### Exclusions

`Text("Save")` versus `Text(verbatim:)` stays in `text-patterns.md`. Catalogs and `#bundle` stay in `localization.md`. Web `contentEditable` does not belong here.

### Quality

- The formatting-definition sample (`some AttributedTextFormattingDefinition<Scope>`, `ValueConstraint`, `AttributeScopes.SwiftUIAttributes`) was not compiled. Same for `indices(in:)`, `transformAttributes(in:)`, and `font.bold(_:)`.
- `latest-apis.md` (rich-text section, checked because the floors should match) shows `TextEditor(text: $text)` on an `AttributedString` with no selection binding, and lists underline, strikethrough, paragraph styles, and Genmoji. This file says the system handles bold and italic, and that custom controls need the selection binding. Those can both be true. This file does not mention Genmoji or paragraph styles.
- Header path `references/text-patterns.md` is skill-root-relative. The file exists.
- Preferring `foregroundStyle` over `foregroundColor` disagrees with `ui-ux-pro-max` swiftui.csv row 20, whose good sample uses `.foregroundColor`. For SwiftUI text, this file is the one to follow.

---

## localization.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/localization.md`
Lines: 194
Read fully: yes

### Purpose

This is the full user-facing string guide: literals, String Catalogs, package bundles, model types, interpolation, casing, dates and money, RTL layout, locale, and translator comments. The header sends the single-`Text` verbatim decision to `text-patterns.md`.

### Key contents

`Text`, `Button`, `Label`, `.navigationTitle`, and alert titles take `LocalizedStringKey` and treat literals as keys. Do not wrap those literals in `NSLocalizedString`, `String(localized:)`, or `LocalizedStringResource`. The first two resolve immediately and ignore `\.locale`. Prefer `Text("start_workout")` over `Text(String(localized: "start_workout"))`. Opaque keys and English sentences both work. Follow the project’s existing convention. `Text(verbatim:)` opts a literal out. A `String` variable hits the `StringProtocol` overload and is not localized. `LocalizedStringKey(_:)` around a runtime value does not get extracted into the catalog.

String Catalogs (`.xcstrings`) are the usual mechanism. The catalog file must already exist. Xcode does not create one by itself. The file says each build syncs new keys into an existing catalog. If the project already has `.strings` or `.stringsdict`, add strings there instead of migrating. `tableName:` picks a catalog. Sample: `Text("Explore", tableName: "Navigation", comment: "Tab bar item title for the Explore screen.")`.

Apps, extensions, and XPC services are their own main bundle, so `bundle` can be omitted. Frameworks and packages must pass `bundle: #bundle`. Without it, lookup uses `Bundle.main`, fails silently, and shows the key. `#bundle` is preferred. `Bundle.module` and `Bundle(for:)` still work and are called older.

Known sets of user-facing names should be `LocalizedStringResource` on the model (`Category.name` returning `"Appetizers"` and so on), then `Text(category.name)`. View or model text should be `LocalizedStringKey` or `LocalizedStringResource`, not `String`. SwiftUI views accept both. Do not convert existing `String` properties as part of an unrelated edit.

Non-view types (tips, queued notifications) should store `LocalizedStringResource` so resolution happens at display time. `String(localized:)` at init time cannot follow a later locale.

Interpolation keeps a `LocalizedStringKey` and a format string such as `"Welcome, %@"`. `+` produces a `String` and breaks word order. Do not concatenate separately localized fragments. Prefer `Text("Error: \(statusMessage)")` and `Text("Created by \(authorName)")`.

Bake case into the source string. Avoid `.textCase(_:)`, `.localizedUppercase`, and `.localizedCapitalized` on translated strings. `Text("SECTION HEADER")` rather than `Text("Section Header").textCase(.uppercase)`. Show user-entered text as the user typed it. If a transform is unavoidable, the localized variants follow the locale.

Dates, numbers, and currency use `Text`’s `format:` or `.formatted()`. Avoid `DateFormatter.dateFormat = "MM/dd/yyyy"` and `"$\(product.price, specifier: "%.2f")"`. Prefer `Text(workout.date, format: .dateTime.month().day().year())` and `Text(product.price, format: .currency(code: store.currencyCode))`. Field order is the locale’s. Lists should use `Array.formatted()` rather than `joined(separator:)`. If `DateFormatter` is required, use `setLocalizedDateFormatFromTemplate(_:)`.

Layout: `.leading` / `.trailing`, not `.left` / `.right`. Do not hardcode text frames. `ViewThatFits` with an `HStack` then a `VStack` for buttons. Text styles (`.body`, `.headline`) rather than fixed point sizes. Sample: `.frame(maxWidth: .infinity, alignment: .leading)`.

In views, `@Environment(\.locale)`, not `Locale.current`.

Outside views, `String(localized:)` rather than `NSLocalizedString`. Do not interpolate inside `NSLocalizedString`, because extraction only sees literals. `String(localized:)` extracts the format and treats values as arguments. `String(format:)` is worse because digits stay 0–9. Sample: `String(localized: "activity_summary", comment: "Dashboard header")`.

Comments describe the control and, for interpolation, each placeholder by position. Sample: `Text("Completed \(count) of \(total)", comment: "Progress label — first variable is finished items, second is the total.")`. One comment source of truth, either the call site or the catalog.

Checklist: literals go straight to `Text` / `Button` / `Label`, `#bundle` in frameworks and packages, `LocalizedStringResource` on models, interpolation instead of `+`, case baked in, `format:` for dates and money, leading/trailing, no fixed text frames, `\.locale`, comments on ambiguous and interpolated strings.

### Platform and version floors

None. The file does not say Xcode 15 for String Catalogs, does not say when `LocalizedStringResource` or `Text(_:format:)` shipped, and does not say which Swift or Xcode added `#bundle`. Those floors were not verified here. A router should not invent them from this file.

### Triggers

Route here for: SwiftUI localization, String Catalog, `.xcstrings`, `LocalizedStringKey`, `LocalizedStringResource`, `#bundle` versus `Bundle.module`, `tableName`, translator `comment:`, interpolation versus `+`, `.textCase`, `Text(_:format:)`, `.currency`, `DateFormatter` in a SwiftUI view, `.leading` / `.trailing`, `ViewThatFits` for longer translations, `@Environment(\.locale)`, `String(localized:)` outside a view, RTL layout.

### Exclusions

The one-line verbatim decision can stay in `text-patterns.md`. Attributed editing and Markdown parsing stay in `styled-text-editing.md`. Dynamic Type metrics stay in `accessibility-patterns.md`. Web i18n libraries do not belong here.

### Quality

- Consistent with `text-patterns.md` on literals, variables, and `verbatim`. The strings-file versus catalog wording is the only tension, and the header cross-link is the right handoff.
- Consistent with `accessibility-patterns.md` on text styles and flexible frames. This file adds RTL and `ViewThatFits`. The accessibility file adds `@ScaledMetric` and `relativeTo`.
- `#bundle` is asserted as the preferred macro. Not checked against a toolchain here.
- “Xcode doesn’t create a string catalog automatically” is the file’s claim. Not checked against a current Xcode.
- No broken file target. The pointer to `text-patterns.md` uses the skill-root `references/` prefix, same caveat as the other text files.
- No `#available` because no API here is given a release.

---

## charts.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/charts.md`
Lines: 602
Read fully: yes

### Purpose

This is the Swift Charts implementation guide: `Chart` and `Chart3D`, marks, axes, selection, annotations, `ChartProxy`, styling channels, and animating data when identity is stable. Accessibility behavior, the audio graph, and the WWDC list live in `charts-accessibility.md`. The last line points there by a same-directory name. That file exists.

### Key contents

`import SwiftUI` and `import Charts`. `SKILL.md` requires `import Charts` wherever chart types appear.

`Chart(sales) { item in BarMark(x:y:) }` with `.value("Month", item.month)` and `.value("Revenue", item.revenue)`. Models should be `Identifiable` (`id: UUID` in the sample) or `Chart(sales, id: \.month)`. `.value` labels are reused by axes, legends, and accessibility.

Marks and related numbers:

| Mark | Notes and numbers in the file |
| --- | --- |
| `BarMark` | Stacking `MarkStackingMethod`: `.standard`, `.normalized`, `.center`, `.unstacked` |
| `LineMark` | `.interpolationMethod(.monotone)`. Also `.linear`, `.cardinal`, `.catmullRom`, `.stepStart`, `.stepCenter`, `.stepEnd`. Cardinal and Catmull-Rom take optional tension or alpha |
| `AreaMark` | `stacking: .unstacked`. Bands use `yStart` / `yEnd` |
| `PointMark` | x/y values |
| `RectangleMark` | `xStart`, `xEnd`, `yStart`, `yEnd` |
| `RuleMark` | `RuleMark(y: .value("Goal", 10_000))`, `.foregroundStyle(.red)`, later `StrokeStyle(dash: [5, 3])` |
| `SectorMark` | iOS 17+. `angle`, `innerRadius: .ratio(0.6)`, `angularInset: 2` for a donut |

iOS 18+ plots: `AreaPlot`, `BarPlot`, `LinePlot`, `PointPlot`, `RectanglePlot`, `RulePlot`, `SectorPlot`. Function form:

```swift
LinePlot(x: "x", y: "sin(x)") { x in sin(x) }
.chartXScale(domain: -Double.pi ... Double.pi)
.chartYScale(domain: -1.5 ... 1.5)
```

The sample is inside `if #available(iOS 18, *)`.

iOS 26+ `Chart3D`: 3D `PointMark` (x, y, z), `RectangleMark`, `RuleMark`, and `SurfacePlot`. Sample pose `.chart3DPose(.front)` and `.chart3DCameraProjection(.perspective)`, gated with `#available(iOS 26, *)`. `SurfacePlot(x: "x", y: "height", z: "z") { x, z in sin(x) * cos(z) }` uses the same ±π domains on X and Z. Projection: `.orthographic` is called the default, `.perspective` adds depth. Poses: `.default`, `.front`, `.back`, `.left`, `.right`, or `.chart3DPose(azimuth: .degrees(45), inclination: .degrees(30))`. On visionOS, `Chart3D` supports natural 3D gestures. The file says to always gate `Chart3D` with `#available(iOS 26, *)`.

Axes: `chartXAxis`, `chartYAxis`, `chartXAxisLabel`, `chartYAxisLabel`. Visibility `.automatic`, `.visible`, `.hidden`. `AxisMarks` presets `.automatic`, `.extended`, `.aligned`, `.inset`. Positions `.automatic`, `.leading`, `.trailing`, `.top`, `.bottom`. Values `.automatic`, `.automatic(desiredCount:)`, `.stride(by:)`, `.stride(by:count:)`, or an array. Sample stride `.stride(by: .day)`, `AxisTick(length: .label)`, `AxisValueLabel(format: .dateTime.weekday(.abbreviated))`. Components: `AxisGridLine`, `AxisTick`, `AxisValueLabel`. Collision: `.greedy(minimumSpacing: 8)`, orientations `.automatic`, `.horizontal`, `.vertical`, `.verticalReversed`. Strategies `.automatic`, `.greedy`, `.greedy(priority:minimumSpacing:)`, `.truncate`, `.disabled`.

Scales: `.chartXScale(domain: 0...30)`, `.chartYScale(domain: 0...100)`, one-sided `startDate...endDate`. `chartPlotStyle` background `.gray.opacity(0.08)` and, later, `.thinMaterial`.

Scrollable axes labeled iOS 17+: `.chartScrollableAxes(.horizontal)`, `.chartXVisibleDomain(length: 7)`, `.chartScrollPosition(x: $scrollX)` with `@State private var scrollX = 7`.

Selection, labeled with the iOS 17 features:

| API | Binding |
| --- | --- |
| `chartXSelection(value:)` / `chartYSelection(value:)` | One plottable value, sample `Date?` |
| `chartXSelection(range:)` / `chartYSelection(range:)` | `ClosedRange`, sample `ClosedRange<Int>?` |
| `chartAngleSelection(value:)` | `SectorMark` only. No range overload |

Selection returns the axis value, not the model. Map back yourself. A selected date is drawn as `RuleMark(x:)`.

Annotations: `.annotation(position: .top)` and positions `.overlay`, `.top`, `.bottom`, `.leading`, `.trailing`. Sample `Text(item.revenue.formatted())`.

`chartOverlay` / `chartBackground` labeled iOS 16+. `chartGesture` labeled iOS 17+. Overlay sample uses `DragGesture(minimumDistance: 0)`, `proxy.plotFrame` (comment: iOS 16 uses `proxy.plotAreaFrame`), converts with `geometry[plotFrame]`, and `proxy.value(atX:as: Date.self)`. `ChartProxy` also lists `value(atY:as:)`, `value(at:as:)`, `position(forX:)`, `position(forY:)`, `position(for:)`, `selectXValue`, `selectYValue`, `selectXRange`, `selectYRange`, and `plotSize`. `select*` and `chartGesture` are iOS 17+.

Chart-level modifiers (`chartXAxis`, `chartYScale`, `chartPlotStyle`, selection) go on `Chart`. Mark-level modifiers (`interpolationMethod`, `foregroundStyle(by:)`, `symbol(by:)`, `symbolSize(by:)`) go on the mark.

`foregroundStyle(by: .value("Region", item.region))` builds the legend. Per-mark `.foregroundStyle(.red)` for categories suppresses the legend and hurts accessibility. `chartForegroundStyleScale` takes a dictionary (`"North": .blue` and so on) or `domain:mapping:`. Legend: `.chartLegend(.visible)`, `.hidden`, or `position: .bottom, alignment: .center`.

Compose `LineMark` plus `PointMark`, or `BarMark` plus a dashed `RuleMark`.

Animation: marks animate when identity is stable and the data change is inside `withAnimation(.easeInOut) { chartData = updatedData }`. No duration is given.

Do: semantic `.value` labels, stable identity, `foregroundStyle(by:)` for categories, `RuleMark` for goals, explicit `AxisMarks` when ticks are crowded, scales for stable comparisons, range selection for brushing, `#available` for iOS 17+ including `SectorMark`.
Don’t: chart-wide modifiers on a mark, manual colors for categories, unstable identity, strings for numeric or date axes, stacking unrelated series, forcing every tick label, treating selection as a model object, range selection on an angle.

### Platform and version floors

| Floor in the file | APIs |
| --- | --- |
| iOS 16+ | `Chart`, `BarMark`, `LineMark`, `AreaMark`, `PointMark`, `RectangleMark`, `RuleMark`, axes, scales, `chartOverlay`, `chartBackground`, `plotAreaFrame` |
| iOS 17+ | `SectorMark`, selection, scrollable axes, visible domain, `chartScrollPosition`, `chartGesture`, `plotFrame`, `select*` |
| iOS 18+ | Plot types and function plots |
| iOS 26+ | `Chart3D`, `SurfacePlot`, Z axis, camera and pose |
| visionOS | Natural 3D gestures on `Chart3D`. No version number |

No macOS, watchOS, or tvOS floors. iOS 18 and iOS 26 samples are gated. The iOS 17 selection and scroll samples in the selection section are not wrapped in `#available`. The availability intro shows an `if #available(iOS 17, *)` skeleton without a full chart in both branches.

### Triggers

Route here for: Swift Charts, `import Charts`, `Chart`, `BarMark`, `LineMark`, `AreaMark`, `PointMark`, `RectangleMark`, `RuleMark`, `SectorMark`, pie or donut in SwiftUI, `LinePlot` and other `*Plot` types, `Chart3D`, `SurfacePlot`, `AxisMarks`, `chartXScale`, `chartXSelection`, `chartYSelection`, `chartAngleSelection`, `chartScrollableAxes`, `ChartProxy`, `chartOverlay`, `foregroundStyle(by:)`, `chartForegroundStyleScale`, `symbol(by:)`, chart legend, animating chart data.

### Exclusions

VoiceOver rotor actions, audio graph, and `AXChartDescriptorRepresentable` go to `charts-accessibility.md`. Web chart libraries (Chart.js, Recharts, D3) stay in `ui-ux-pro-max`’s chart domain. Choosing a chart type for a marketing page is that design database. Implementing the SwiftUI mark is this file.

### Quality

- The overlay sample calls `proxy.plotFrame` and only comments that iOS 16 should use `plotAreaFrame`. Ungated, that sample does not compile for an iOS 16 deployment target. The comment is right and the code does not follow it.
- `scrollX` is an `Int` defaulting to 7 while the mark’s x value is `item.day`, whose type is never declared. The sample only type-checks if `day` is `Int`. Not stated.
- `withAnimation(.easeInOut)` has no duration. animation-basics says `.easeInOut` is for appearance changes and shows `duration: 1.0` as too slow for a button. A chart data change is closer to an appearance change, so the curve choice matches that table. It does not match the Emil “UI under 300ms” and “ease-out for enter/exit” rules. The framework default duration is not stated in this file.
- Stacking and interpolation names were not checked against a header in this pass. They match the long-standing Swift Charts surface as commonly documented.
- The closing link `charts-accessibility.md` exists.
- Agrees with `charts-accessibility.md` on the 16 / 17 / 18 / 26 split, on descriptive `.value` labels, on `foregroundStyle(by:)`, and on `import Charts`.

---

## charts-accessibility.md

Path: `skills/ui-ux/ui-ux-swiftui-expert-skill/references/charts-accessibility.md`
Lines: 135
Read fully: yes

### Purpose

This file covers VoiceOver and the audio graph for Swift Charts, then repeats version floors, a scrolling-chart example, and a checklist that overlaps `charts.md`. Use it when the user mentions chart accessibility, not when they are choosing a mark.

### Key contents

Built-in VoiceOver rotor actions:

- Describe Chart: axes and series overview.
- Audio Graph: pitch represents values.
- Chart Detail: explore points.

`.value` labels must be descriptive. Good: `"Date"` and `"Daily Steps"`. Bad: `"X"` and `"Y"`. Those strings feed VoiceOver and the audio graph.

Custom audio graph: conform to `AXChartDescriptorRepresentable`, implement `makeChartDescriptor()`, attach `.accessibilityChartDescriptor(self)`. Empty data returns an `AXChartDescriptor` titled `"Daily Step Count"` with numeric axes ranged `0...1` and empty series. Otherwise: `AXDateDataAxisDescriptor` over `first.date...last.date`, `AXNumericDataAxisDescriptor` for steps from `0` to `Double(steps.map(\.count).max() ?? 0)` with format `"\(Int($0)) steps"`, and one continuous `AXDataSeriesDescriptor` named `"Daily Steps"`.

The composite example is a scrollable bar chart, not an accessibility API: `ClosedRange<Int>?`, `BarMark`, `foregroundStyle(by: .value("Region", week.region))`, `.chartScrollableAxes(.horizontal)`, `.chartXVisibleDomain(length: 8)`, `.chartXSelection(range:)`, `AxisMarks(values: .stride(by: 1))`, label `Text("W\($0.as(Int.self) ?? 0)")`. It says this combines iOS 17+ APIs. `charts.md` uses visible length 7 in its scroll sample. Both are examples, not one shared constant.

Fallback prose: because modifiers such as `.chartXSelection` change the return type, duplicate the whole `Chart`. You cannot conditionally apply the modifier.

Version breakdown:

| Floor | APIs listed here |
| --- | --- |
| iOS 16+ | `Chart`, custom axes, scales, `BarMark`, `LineMark`, `AreaMark`, `PointMark`, `RectangleMark`, `RuleMark`, `ChartProxy`, `chartOverlay`, `chartBackground` |
| iOS 17+ | `SectorMark`, `chartXSelection`, `chartYSelection`, `chartAngleSelection`, `chartScrollableAxes`, visible-domain scrolling, `chartGesture` |
| iOS 18+ | `AreaPlot`, `BarPlot`, `LinePlot`, `PointPlot`, `RectanglePlot`, `RulePlot`, `SectorPlot`, function plotting |
| iOS 26+ | `Chart3D`, `SurfacePlot`, Z-axis marks, 3D camera and pose |

WWDC URLs (not HTTP-checked):

| Session | Title in the file |
| --- | --- |
| WWDC 2022 / 10136 | Hello Swift Charts |
| WWDC 2022 / 10137 | Swift Charts: Raise the bar |
| WWDC 2022 / 110340 | Design an effective chart |
| WWDC 2022 / 110342 | Design app experiences with charts |
| WWDC 2023 / 10037 | Explore pie charts and interactivity in Swift Charts |
| WWDC 2024 / 10155 | Swift Charts: Vectorized and function plots |
| WWDC 2025 / 313 | Bring Swift Charts to the third dimension |

Checklist includes `import Charts`, deployment target versus API, `Identifiable` or `Chart(data, id:)`, correct mark per family, `AxisMarks`, scales, chart-level modifiers, `foregroundStyle(by:)`, value versus range selection, `chartAngleSelection` for `SectorMark`, `#available` for iOS 17, 18, and 26, and descriptive `.value` labels.

### Platform and version floors

iOS 16, 17, 18, and 26 only. No macOS, watchOS, tvOS, or visionOS. `charts.md` adds the visionOS gesture sentence for `Chart3D`. This file does not.

### Triggers

Route here for: Swift Charts VoiceOver, Describe Chart, Audio Graph, Chart Detail, `AXChartDescriptor`, `AXChartDescriptorRepresentable`, `accessibilityChartDescriptor`, `makeChartDescriptor`, chart rotor, sonification of a `LineMark`.

### Exclusions

Building the chart, axes, and selection behavior is `charts.md`. General VoiceOver grouping is `accessibility-patterns.md`. Web chart accessibility (for example “avoid pie”) is `ui-ux-pro-max` data, not this file. This file still teaches `SectorMark` indirectly through the checklist.

### Quality

- The version table matches `charts.md`. No numeric contradiction except the scroll-window length (8 here, 7 in `charts.md`), which is two independent examples.
- “You must duplicate the entire `Chart`” is stronger than Swift requires. An `if #available` inside `@ViewBuilder`, or a chart extracted into a property and then modified on one branch, can branch without pasting the mark builder twice. The file is right that a postfix modifier is awkward to apply conditionally when the availability changes the type you can name. It is not a demonstrated compiler error.
- The descriptor sample has no `import Accessibility` and no `import Charts`. `charts.md` says missing `Charts` is the first thing to check. Whether SwiftUI re-exports `AXChartDescriptor` was not verified.
- The empty-data path uses numeric axes for a date chart. The zero-count path can build a `0...0` y-range. The file does not say whether `AXChartDescriptor` accepts that.
- The composite example is iOS 17 API surface with no `#available`, while the checklist says to gate iOS 17+.
- WWDC links were not fetched. Session numbers match the well-known Swift Charts sessions. Treat 110340, 110342, and 313 as unchecked.
- No link back to `charts.md` by filename. The topic router is the only two-way map.

---

## Cross-file notes inside this slice

Agreements that a router can trust:

- `.animation(_:value:)` includes `value`. animation-basics, the transition samples, and `SKILL.md` agree. `withAnimation` is the explicit path and does not take a value parameter.
- Liquid Glass is opt-in. `SKILL.md` and `liquid-glass.md` use the same sentence.
- `Button` for tappable controls. `SKILL.md` and accessibility-patterns agree. Focus-patterns then explains `.focusable()` for views that are not buttons.
- `@FocusState` is private, and a tap gesture must not also assign it. Focus-patterns and the `SKILL.md` checklist agree.
- `import Charts` before chart types. Both chart files and `SKILL.md` agree.
- Chart floors iOS 16 / 17 / 18 / 26 agree across `charts.md` and `charts-accessibility.md`.
- Descriptive `.value` labels and `foregroundStyle(by:)` agree across both chart files.
- `Text` literals localize, `String` variables do not, `Text(verbatim:)` opts out. text-patterns and localization agree.
- Text styles instead of fixed point sizes. localization and accessibility-patterns agree.
- iOS 26 `@Animatable` / `AnimatableValues` versus older `AnimatablePair`. animation-transitions and animation-advanced agree, and `SKILL.md` names `AnimatableValues`.

Contradictions and holes:

| Issue | Where |
| --- | --- |
| Do-list says put transitions outside the `if`. Samples put `.transition` inside and `.animation` outside | animation-transitions |
| Pre-iOS 17 `BlurModifier` omits `animatableData` while the same file says that omission silently fails | animation-transitions |
| Bare `.spring` / `.smooth` likely iOS 17 presets, labeled only for `.bouncy` | animation-basics, animation-advanced, liquid-glass |
| iOS 17 animation APIs shown without `#available` | animation-advanced, parts of charts |
| `ForEach` `id: \.offset` | liquid-glass segmented control versus `SKILL.md` |
| `ToolbarButton` and `glassEffectWithFallback` likely fail availability checking below iOS 26 | liquid-glass |
| Default glass shape capsule versus helper default `.rect` | liquid-glass |
| `navigationZoomTransition` is not a call site in this slice | liquid-glass versus toolbar-patterns and latest-apis |
| `Localizable.strings` versus String Catalogs | text-patterns versus localization |
| Frame animation taught as the basic good sample, then called expensive | animation-basics |
| No `accessibilityReduceMotion` anywhere in the skill | this slice and a repo search of the skill |
| No `matchedGeometryEffect` anywhere in the skill | repo search |
| `~60 fps` | animation-basics |
| Chart overlay uses `plotFrame` while commenting the iOS 16 API | charts.md |
| “Must duplicate Chart” | charts-accessibility |
| Scroll example length 7 versus 8 | charts.md versus charts-accessibility |
| Accessibility file has no OS floors | accessibility-patterns |
| `@FocusedObject` documented only for `ObservableObject` | focus-patterns versus `SKILL.md` `@Observable` guidance |

---

## Overlap with other repo skills

Folder prefix `ui-ux-motion-emilkowalski/` does not mean the skill is motion. Match the YAML `name`.

### apple-design (`ui-ux-motion-apple-design`)

YAML name: `apple-design`. Web translation of Apple’s fluid-interface talks (chiefly WWDC 2018), using CSS, pointer events, `requestAnimationFrame`, and Motion or Framer Motion. It is not SwiftUI.

Where they agree:

- Motion should start from the current on-screen value and stay interruptible. animation-basics says SwiftUI animations are additive, cancelable, and start from the current render tree. apple-design says the same thing for web springs and calls iOS additive animation the native version of velocity blending.
- Springs are the interactive default. Both reject linear motion for ordinary UI.
- Prefer transform and opacity over layout. apple-design says compositor properties `transform` and `opacity`. animation-basics says `scaleEffect`, `offset`, and `rotationEffect` instead of `frame` and `padding`.
- Materials show hierarchy, and light translucent surfaces should not be stacked until text fails. apple-design approximates that with `backdrop-filter`. liquid-glass says glass cannot sample other glass and needs `GlassEffectContainer`.
- Scroll-edge fade instead of a hard line under floating chrome. apple-design builds it in CSS. liquid-glass says iOS 26 draws it automatically and custom darkening fights it.
- Press scale is in a similar band. animation-basics uses `0.95`. apple-design’s CSS sample is `scale(0.97)` in `100ms`.

Where they conflict:

| Topic | apple-design | swiftui-expert-skill slice |
| --- | --- | --- |
| Spring dialect | Damping ratio and response. Default damping `1.0` (no bounce). Momentum damping about `0.8`. Response `0.3` to `0.4`. Table: move `1.0` / `0.4`, rotation `0.8` / `0.4`, drawer `0.8` / `0.3` | One concrete spring: `response: 0.3`, `dampingFraction: 0.7` on a tap. `dampingFraction` is Apple’s name for the same ratio. `0.7` is bouncier than apple-design’s default and bouncier than its momentum case. No `duration`+`bounce` API |
| Web mapping | Motion `bounce: 0`, `duration: 0.4` for critically damped. `bounce: 0.2`, `duration: 0.4` for a flick | Not used. Bare `.spring` and `.bouncy` presets |
| Bounce policy | Overshoot only when the gesture carried momentum | `.bouncy` for playful feedback. The tap sample is already under-damped |
| Enter/exit path | Same path in and out. Different edges feel disconnected | Asymmetric transition sample inserts with scale+opacity and removes with `.move(edge: .bottom)` |
| Reduced motion | `prefers-reduced-motion`: cross-fade or static, drop springs and parallax, keep opacity and color. Also reduced transparency and more contrast | Not mentioned |
| Rubber-banding | `rubberband(overshoot, dimension, constant = 0.55)` | Not mentioned |
| Velocity handoff | Release velocity into the spring | Not mentioned |
| Glass | CSS `backdrop-filter: blur(20px) saturate(180%)`, white at 0.6 opacity | iOS 26 `glassEffect` only when requested. Fallback `.ultraThinMaterial` |

Router split: SwiftUI source, `#available`, and SwiftUI modifiers go to `swiftui-expert-skill`. A web page that should feel like iOS goes to `apple-design`. If the user asks for a SwiftUI spring “like Apple,” take the API shape from this slice (`.spring(response:dampingFraction:)` or a preset) and do not paste apple-design’s `{ bounce, duration }` object into Swift. Do not paste `damping: 1.0, response: 0.4` into the slice’s only numeric example without noticing that `0.7` is a different feel. Do not satisfy “Liquid Glass” with `backdrop-filter`, and do not satisfy a CSS glass mock with `glassEffect`.

### write-swift (`ui-ux-motion-write-swift`)

YAML name: `write-swift`. Language guide. Toolchain baseline Swift 6.3. The body says it is current through Swift 6.4, with Swift 6.4 items marked. It is not a motion-design skill. The frontmatter does not say “not motion.” The content is modeling, concurrency, generics, and API style.

The only animation overlap is section 6, “Concurrency in SwiftUI”:

- `View` is `@MainActor`, and so is `@State`.
- Some SwiftUI closures are `@Sendable` and run off the main actor (`visualEffect`, `Shape.path(in:)`, `Layout`, `onGeometryChange`). Copy values into the capture list.
- Action callbacks are synchronous so a gesture and its animation share a frame. Put `withAnimation` in the synchronous callback. Open a `Task` only for the work after that.
- Default actor isolation MainActor is the Xcode 26 default for new apps.

`swiftui-expert-skill` teaches what to put inside `withAnimation` and never says it must stay out of a `Task`. They do not disagree. They cover different failures.

Router split: Swift 6 concurrency, isolation, `Sendable`, actors, and “`withAnimation` inside `Task` missed the frame” go to `write-swift`. Springs, transitions, `phaseAnimator`, and Liquid Glass go to `swiftui-expert-skill`. A bug that is both (“the animation never starts and the closure is `@Sendable`”) should load `write-swift` for the isolation rule and this slice for the animation API.

### animate-expo (`ui-ux-motion-animate-expo`)

YAML name: `animate-expo`. React Native and Expo: Reanimated, Gesture Handler, Expo Router, expo-haptics. The description sends web animation to `animate`. It is not SwiftUI.

Agreement: a finger means a spring. Transform rather than layout. Press scale around `0.97` (expo) or `0.95` (this slice). Linear for progress. High-frequency scroll handlers should not animate every frame (this slice’s `-50` threshold and “no `withAnimation` on every offset” is the same idea as “never `setState` from a gesture”).

Conflict:

| Topic | animate-expo | this slice |
| --- | --- | --- |
| Spring parameters | `{ duration: 400, dampingRatio: 1 }` default. Drag `{ duration: 400, dampingRatio: 0.8, velocity }`. Sheet `{ duration: 300, dampingRatio: 0.8, velocity }`. `overshootClamping` when it must not pass an edge | `response: 0.3`, `dampingFraction: 0.7`. No velocity argument. No duration/bounce form |
| What gets a spring | Finger involved → spring. Everything else → timing | `.spring` for most interactive UI, including a tap toggle |
| Easing | Enter/exit ease-out. On-screen move ease-in-out. Never ease-in. Custom beziers | `.easeInOut` for appearance. `.easeOut(duration: 0.2)` only in the scroll-title sample |
| Duration | Press 100–150ms. Toggles 150–200ms. UI under 300ms. Sheet spring feels like ~300ms | Response `0.3` (about the 300ms edge). Rejects `1.0`. No 300ms cap. Keyframe bells run 0.5s |
| Reduced motion | `useReducedMotion()`, `ReduceMotion.System`. Fewer and gentler, keep opacity and color | Absent |
| Haptics | `expo-haptics` on the same frame as the visual | Absent in this slice. `sensoryFeedback` is in `latest-apis.md`, not here |
| Thread | UI runtime worklets. Never `setState` per frame | SwiftUI render tree. No Reanimated |

Router split: `.swift` files and SwiftUI modifiers go to `swiftui-expert-skill`. `Reanimated`, `withSpring`, Expo Router, and `expo-haptics` go to `animate-expo`. Do not translate `dampingRatio` into `dampingFraction` by copying the expo table’s `1` or `0.8` onto the slice’s `0.7` example without saying the feel changed. Do not emit `useSharedValue` for a SwiftUI view.

### animation-vocabulary (`ui-ux-motion-animation-vocabulary`)

YAML name: `animation-vocabulary`. A glossary that names a web motion effect. It does not implement it. The skill tells the model to quote the glossary.

Useful bridges:

| User’s words | Vocabulary term | SwiftUI file if they then want code |
| --- | --- | --- |
| Fade in or out | Fade | `.opacity` transition, or opacity inside `withAnimation` |
| Slide from an edge | Slide in | `.slide`, `.move(edge:)` |
| Grows as it appears | Scale in, Pop in | `.scale`, `.scale.combined(with: .opacity)`. Pop in implies overshoot (`.bouncy` or damping below 1) |
| Bouncy popover | Pop in | animation-basics `.bouncy`, not a CSS keyframe |
| Thumbnail becomes a card | Shared element transition | Not implemented. `matchedGeometryEffect` is absent. Liquid Glass morph is `glassEffectID` only when glass was requested |
| Shape becomes another shape | Morph | Not `matchedGeometryEffect`. Glass morph or a custom `Animatable` shape |
| Same view changes size | Continuity transition, layout animation | Property animation in animation-basics, unless `.id` or `if/else` forces a transition |
| Side-to-side error | Shake / Wiggle | `ShakeModifier` or `phaseAnimator` / `keyframeAnimator` |
| iOS overscroll | Rubber-banding | Not in this slice. apple-design has the web formula |
| Digits rolling | Number ticker | Not in this slice. `contentTransition(.numericText())` is absent |
| Spring, damping, mass | Spring glossary | Naming stays in vocabulary. SwiftUI parameters stay in animation-basics |

Conflict: vocabulary “Keyframes” means CSS 0% / 50% / 100%. `keyframeAnimator` means `KeyframeTrack` and `SpringKeyframe` durations in seconds. Do not answer a CSS keyframe question with `KeyframeTrack`, and do not answer `phaseAnimator` with a CSS percentage stop. Vocabulary “Damping” is the physics word (lower means more bounce). This slice’s `dampingFraction: 0.7` uses that meaning. apple-design and expo call the same idea damping ratio. Vocabulary also lists mass and stiffness, which this slice never uses.

Router split: “what is it called” stays in `animation-vocabulary` and should return the glossary line. “write the SwiftUI” then moves to this slice. If the glossary term has no SwiftUI API in the slice (`matchedGeometryEffect`, rubber-banding, numeric text), say the skill does not cover it instead of inventing a modifier.

### review-animations (`ui-ux-motion-review-animations`)

YAML name: `review-animations`. Frontmatter sets `disable-model-invocation: true`, so it should run only when explicitly invoked. It reviews web motion against Emil’s bar and points at `STANDARDS.md` for numbers. It refuses general code review.

Standards that collide with this slice:

- UI under 300ms. Press 100–160ms, `scale(0.97)`, `160ms ease-out`. Acceptable press scale `0.95`–`0.98`. This slice’s `0.95` is inside that range. Its spring `response: 0.3` and `dampingFraction: 0.7` is not a 160ms ease-out, and it overshoots.
- Springs in STANDARDS: `{ type: "spring", duration: 0.5, bounce: 0.2 }` or `{ mass: 1, stiffness: 100, damping: 10 }`. Bounce kept at 0.1–0.3. That is a third dialect (Motion bounce, or mass/stiffness/damping), different from both apple-design’s damping/response table and this slice’s `response` / `dampingFraction`.
- `prefers-reduced-motion` is gentler, not zero. This slice has no equivalent.
- `ease-in` on UI is a finding. This slice recommends `.easeInOut` for appearance, which is not `ease-in`, and it never bans ease-in by name.
- GPU properties only. Agrees with animation-basics’ performance section. Disagrees with animation-basics’ opening frame samples if those are copied into production.
- Frequency: keyboard and 100-times-a-day actions get no animation. This slice never says that. It does say not to animate every scroll tick.
- Asymmetric enter/exit in the review skill means the user’s deliberate action is slower and the system response is faster. This slice’s asymmetric transitions are different visual effects per direction. Do not treat those as the same rule.

Router split: a CSS, Framer, or WAAPI diff review goes to `review-animations` when the user invoked it. A SwiftUI animation review goes to `swiftui-expert-skill` (animation-basics plus transitions plus advanced). Do not file a SwiftUI `.spring(response: 0.3, dampingFraction: 0.7)` as a STANDARDS violation using the web bounce number, and do not “fix” SwiftUI by emitting `duration: 0.5, bounce: 0.2`.

### ui-ux-pro-max (`skills/ui-ux/ui-ux-pro-max`)

YAML name: `ui-ux-pro-max`. Design-system search over CSV data. Stacks include `swiftui`. The stack blurb says “Views, State, Navigation, Animation.” Default stack if none is named is `html-tailwind`. Chart search recommends web libraries. Style search includes glassmorphism. `ui-reasoning.csv` uses “Liquid Glass” as a luxury visual style with “fluid animations (400–600ms),” which is a marketing style name, not `glassEffect`.

`data/stacks/swiftui.csv` rows that touch this slice:

| Row | Guidance | Relation to this slice |
| --- | --- | --- |
| 33 | `withAnimation { isExpanded.toggle() }` is the good animation | Agrees that state changes use `withAnimation`. Omits the curve. Severity in the CSV is Low |
| 34 | Do column `.animation(.spring())`. Code-good column `.animation(.easeInOut)` with no `value` | Conflicts with `SKILL.md` and animation-basics. The no-value modifier is the deprecated form. Parentheses on `.spring()` also differ from this slice’s bare `.spring` |
| 35 | `@Environment(\.accessibilityReduceMotion)`, high severity | This is the only SwiftUI reduced-motion instruction among the compared files. The expert skill never mentions the property. The CSV row does not say whether to cross-fade or to skip |
| 20 | Good sample uses `.foregroundColor` | styled-text-editing says prefer `foregroundStyle` on `Text` |
| 25 | Stable `ForEach` identity, not indices | Agrees with `SKILL.md`. liquid-glass’s `\.offset` violates both |
| 28 | `@FocusState private` | Agrees with focus-patterns |
| 18 | Padding then background | Same order idea as glass-after-padding. Different modifier |
| 43 | `.font(.body)` rather than a fixed size | Agrees with accessibility-patterns and localization |
| 44 | `Button` for actions | Agrees |
| 48 | MVVM required | `SKILL.md` says not to enforce an architecture |

`data/charts.csv` says pie charts are weak for accessibility and points at Chart.js, Recharts, and D3. This slice teaches `SectorMark` plus VoiceOver and an audio graph. A product decision to avoid pies can come from pro-max. A SwiftUI donut still comes from `charts.md`.

Router split: palette, type pairing, and “which page sections” go to `ui-ux-pro-max`, and its default stack is web. SwiftUI implementation details in this slice override `swiftui.csv` when they disagree, especially `.animation` without `value`, `foregroundColor` versus `foregroundStyle`, and MVVM. Reduced motion is the exception: pro-max remembers `accessibilityReduceMotion` and the expert skill does not, so a SwiftUI motion task should still honor that environment value even though this slice never says how. “Liquid Glass” in a brand or landing-page brief is the pro-max style word unless the user is writing SwiftUI for iOS 26 and asked for the system material.

---

## Does this skill fill the SwiftUI motion gap?

Previously this repo had no SwiftUI motion skill. The Emil folder is web, React Native, or Swift-the-language. `ui-ux-pro-max` has two shallow animation rows and one reduced-motion row.

`swiftui-expert-skill` now covers a real SwiftUI animation surface:

| Capability | Covered in this slice |
| --- | --- |
| `.animation(_:value:)` and the deprecated no-value form | Yes, animation-basics |
| `withAnimation` | Yes, basics, transitions, advanced completions, chart data, glass segmented control |
| Transactions, `disablesAnimations`, custom `TransactionKey` | Yes, animation-advanced. Basics only covers turning animation off |
| Built-in curves, `speed`, `delay`, `repeatCount` | Yes. One numeric spring: response 0.3, dampingFraction 0.7 |
| Transitions, asymmetric, identity, custom `Transition` | Yes |
| `Animatable`, `AnimatablePair`, `@Animatable`, `AnimatableValues` | Yes, with the iOS 26 split |
| `phaseAnimator` / `keyframeAnimator` / `KeyframeTimeline` | Yes, iOS 17+ |
| Completion handlers | Yes, iOS 17+ |
| Transform versus layout, narrow scope | Yes |
| Liquid Glass morph (`glassEffectID`) | Yes, only when requested, iOS 26 |
| Chart mark animation | Yes, one `withAnimation(.easeInOut)` note |

Still missing, so the gap is only partly filled:

- `matchedGeometryEffect` and any other shared-element hero.
- `accessibilityReduceMotion` and reduced transparency.
- `spring(duration:bounce:)`, the `Spring` type, and `interpolatingSpring(mass:stiffness:damping:)`.
- Passing drag velocity into a spring.
- `contentTransition`, `numericText`, `symbolEffect` (symbol effect is in a different reference), `sensoryFeedback` (different reference), `geometryGroup`, `CustomAnimation`.
- A duration budget, a critically damped default, and rubber-banding.
- macOS, watchOS, tvOS, and visionOS floors on almost every animation API.

A router should treat this skill as the SwiftUI animation API guide and treat apple-design as the Apple-feel parameter guide for the web. There is still no skill that states Apple’s damping `1.0` / response `0.4` defaults as SwiftUI code.

---

## Router cheat sheet

| User intent | File |
| --- | --- |
| SwiftUI `.animation` / `withAnimation` / curves / disable animation | `animation-basics.md` |
| `.transition`, identity, `Animatable`, `AnimatablePair` | `animation-transitions.md` |
| `Transaction`, `phaseAnimator`, `keyframeAnimator`, completion, `@Animatable` | `animation-advanced.md` |
| iOS 26 glass, and the user asked for it | `liquid-glass.md` |
| VoiceOver, Dynamic Type, traits, grouping | `accessibility-patterns.md` |
| `@FocusState`, focus engine, menus, search focus | `focus-patterns.md` |
| `Text(verbatim:)` only | `text-patterns.md` |
| Attributed `TextEditor`, Markdown in `Text` | `styled-text-editing.md` |
| Catalogs, `#bundle`, format, RTL | `localization.md` |
| Swift Charts marks, axes, selection | `charts.md` |
| Chart VoiceOver and audio graph | `charts-accessibility.md` |
| Web Apple feel, springs as damping/response, CSS materials | `apple-design` |
| Swift language and `withAnimation` versus `Task` | `write-swift` |
| Reanimated / Expo | `animate-expo` |
| “What is this effect called?” | `animation-vocabulary`, then maybe this slice |
| Web motion code review | `review-animations` (explicit invoke) |
| Design-system search, including a shallow SwiftUI CSV | `ui-ux-pro-max` |

---

## Coverage

| File | Lines | Read fully |
| --- | --- | --- |
| `skills/ui-ux/ui-ux-swiftui-expert-skill/SKILL.md` | 158 | yes (context, not part of the slice count) |
| `references/animation-basics.md` | 284 | yes |
| `references/animation-transitions.md` | 328 | yes |
| `references/animation-advanced.md` | 429 | yes |
| `references/liquid-glass.md` | 441 | yes |
| `references/accessibility-patterns.md` | 215 | yes |
| `references/focus-patterns.md` | 299 | yes |
| `references/text-patterns.md` | 36 | yes |
| `references/styled-text-editing.md` | 198 | yes |
| `references/localization.md` | 194 | yes |
| `references/charts.md` | 602 | yes |
| `references/charts-accessibility.md` | 135 | yes |

Sibling files opened only to check conflicts named by this slice: `toolbar-patterns.md` (zoom transition sample and its availability paragraph), `latest-apis.md` (sensory feedback, `@Animatable`, presentations, rich text). Overlap skills: frontmatter plus the sections that state springs, reduced motion, `withAnimation`, haptics, or the swiftui.csv rows cited above. WWDC URLs were not fetched. No sample was compiled.

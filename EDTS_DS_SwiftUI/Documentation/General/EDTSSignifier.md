# EDTSSignifier

`EDTSSignifier` is a SwiftUI view that displays a text badge, a dot indicator, or a skeleton placeholder, with theme-aware styling.

## Features

- **Three visual modes:**
  - `badge` with a text label
  - `indicator` as a small dot
  - `skeleton` as a loading placeholder
- **Simple mode selection:** switch modes with the `isSkeleton` and `isIndicator` flags.
- **Flexible labels:** use a plain `String` or an `AttributedString`.
- **Backgrounds:** supports both gradient and solid fills.
- **Shape and styling:** capsule or rounded-rectangle shape, with optional border and drop shadow.
- **Theme-aware defaults:** styles adapt to `klikIDM` and `poinku`.
- **Overlay support:** use the `edtsSignifier(_:)` modifier to place a signifier on another view, positioned with `offsetX` and `offsetY`.

---

## Preview

| Feature / Variation | Preview |
| ------------------- | ------- |
| **Signifier — Label (Default)** | ![Default](https://res.cloudinary.com/dacnnk5j4/image/upload/w_100,c_scale,q_auto,f_auto/v1779764955/badge_wdszhr.png) |
| **Signifier — Indicator** | ![Indicator](https://res.cloudinary.com/dacnnk5j4/image/upload/w_100,c_scale,q_auto,f_auto/v1779764955/indicator_zfa8qv.png) |
| **Signifier — Skeleton** | ![Skeleton](https://res.cloudinary.com/dacnnk5j4/image/upload/w_100,c_scale,q_auto,f_auto/v1779764956/skeleton_vzc0hd.gif) |

---

## Installation

Add to your `Podfile`:

```ruby
pod 'EDTS_DS_SwiftUI/Signifier'
```

Then import it wherever you use the component:

```swift
import EDTS_DS_SwiftUI
```

This relies on the design token types already available in the pod (`EDTSColor`, `EDTSFont`) and the shared `EDTSSkeleton` view, which is instantiated directly (`EDTSSkeleton(cornerRadius:)`) to render the loading placeholder.

---

## Basic Usage

### 1. Numeric Badge

```swift
EDTSSignifier(text: "3")
EDTSSignifier(text: "99+")
```

### 2. Dot Indicator

```swift
EDTSSignifier(isIndicator: true)
EDTSSignifier(bgColor: EDTSColor.green30, isIndicator: true)
```

### 3. Skeleton Placeholder

```swift
EDTSSignifier(isSkeleton: true)
EDTSSignifier(isSkeleton: true, isIndicator: true) // sizes as an indicator-shaped skeleton
```

### 4. Overlaying on Another View

```swift
Image(systemName: "bell.fill")
    .resizable()
    .scaledToFit()
    .frame(width: 32, height: 32)
    .foregroundColor(EDTSColor.greyText)
    .edtsSignifier(EDTSSignifier(text: "3", offsetY: 4, offsetX: 2))
```

### 5. Attributed Label

```swift
var attributed: AttributedString {
    var str = AttributedString("NEW")
    str.foregroundColor = .white
    return str
}

EDTSSignifier(text: nil, textAttributed: attributed)
```

`textAttributed` takes precedence over `text` when both are provided (`text` is forced to `nil` internally in that case).

---

## Properties Reference

### Text

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `text` | `String?` | `"0"` | Plain text label of the signifier; ignored if `textAttributed` is set |
| `textAttributed` | `AttributedString?` | `nil` | Rich text label; takes precedence over `text` |
| `textColor` | `Color?` | `EDTSColor.white` | Text color of the label |

### Font

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `fontStyle` | `Font?` | `nil` | Explicit SwiftUI `Font` override; takes precedence over `fontName`/`fontSize`/`fontWeight` and the theme default |
| `fontName` | `String` | `""` | Custom font family name; only takes effect when `fontStyle` is `nil` and either `fontName` or `fontSize` is set |
| `fontSize` | `Double` | `0` | Custom font size; resolves to `16` if left at `0` (only takes effect under the same condition as `fontName` above) |
| `fontWeight` | `String?` | `nil` | Custom font weight keyword, applied via `setupFontWeight(from:)` — **has no effect on its own**: it's only applied when `fontStyle` is `nil` and either `fontName` or `fontSize` is also set, since otherwise the custom font is never built |

> When none of `fontStyle`, `fontName`, `fontSize`, `fontWeight` are customized, the label uses the theme default: `EDTSFont.Poinku.B5.Medium` (poinku) or `EDTSFont.Klik.B4.Semibold` (klikIDM).

### Background

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `bgColor` | `Color?` | `EDTSColor.red30` | Solid fill color of the signifier; used when no gradient start/end is set |
| `bgColorStart` | `Color?` | `nil` | Gradient start color; setting either start or end switches the background to a gradient |
| `bgColorEnd` | `Color?` | `nil` | Gradient end color; setting either start or end switches the background to a gradient |
| `bgColorOrientation` | `Orientation?` | `.horizontal` | Gradient direction: `.horizontal` (leading→trailing) or `.vertical` (top→bottom) |
| `cornerRadius` | `Double?` | `nil` | Corner radius of the signifier |

### Border

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `borderWidth` | `Double` | `0` | Stroke width of the signifier |
| `borderColor` | `Color?` | `EDTSColor.white` (poinku) / `.clear` (klikIDM) | Stroke color, via the `resolvedBorderColor` computed property — used identically by both the badge and indicator views |

### Shadow

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `shadowOpacity` | `Double` | `0` | Opacity of the shadow |
| `shadowOffset` | `CGSize` | `.zero` | Shadow x/y offset |
| `shadowRadius` | `Double` | `0` | Shadow blur radius |
| `shadowColor` | `Color?` | `nil` (resolves to `.clear`) | Shadow color |

### Padding & Position

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `paddingTop` | `Double?` | `nil` → `0` (poinku) / `1` (klikIDM) | Top inset inside the badge, around the label |
| `paddingBottom` | `Double?` | `nil` → `0` (poinku) / `1` (klikIDM) | Bottom inset inside the badge, around the label |
| `paddingLeading` | `Double` | `2` | Leading inset inside the badge |
| `paddingTrailing` | `Double` | `2` | Trailing inset inside the badge |
| `offsetX` | `Double` | `2.5` | Horizontal offset, used by the `edtsSignifier` overlay modifier |
| `offsetY` | `Double` | `4.5` | Vertical offset, used by the `edtsSignifier` overlay modifier |

### Mode Flags

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `isSkeleton` | `Bool` | `false` | Renders an `EDTSSkeleton` placeholder instead of badge/indicator content; takes priority over `isIndicator` |
| `isIndicator` | `Bool` | `false` | Renders a plain filled dot instead of a text badge (no label is shown) |

---

## Sizing

| Mode | klikIDM | poinku |
| ---- | ------- | ------ |
| Badge (`isIndicator == false`) | `16pt` min width/height | `12pt` min width/height |
| Indicator (`isIndicator == true`) | `8pt` fixed width/height | `12pt` fixed width/height |
| Skeleton | matches the size the flags above would produce, with `cornerRadius = resolvedHeight / 2` | same |

---

## Notes

- The badge view uses `.frame(minWidth:minHeight:)` (label can grow the badge horizontally for multi-character text like `"99+"`), while the indicator view uses a fixed `.frame(width:height:)` since it has no label content.
- `EDTSShape` is a small type-erasing wrapper around any SwiftUI `Shape`, letting `resolvedShape` return either a `Capsule` or a `RoundedRectangle` from a single computed property.
- This view has no built-in animation; state changes (e.g. toggling `isSkeleton` or updating `label`) render immediately unless wrapped in an external `withAnimation` by the caller.

---

*For further customization, you can ask UX Engineer or wrap `EDTSSignifier` in a custom `View` to compose additional behavior as required.*

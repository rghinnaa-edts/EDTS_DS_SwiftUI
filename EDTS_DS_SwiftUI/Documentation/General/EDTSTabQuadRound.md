# EDTSTabQuadRound

The `EDTSTabQuadRound` component is a folder-style tab bar — the selected tab and its neighbors curve inward at the bottom so the selected tab looks like it flows into the content below.

## Features

- Binding-driven selection with `selectedId`, so the parent screen always knows the active tab
- Raised selected tab with a soft shadow, and inward-curved neighbors for the "quad round" look
- Smooth selection animation: tabs resize, corners go from square to round (and back), and shadows fade, with no sudden switch
- Optional numeric badge on every tab, hidden automatically when the count is `0`
- Colors, fonts (name, weight, and size), dimensions, and animation duration configurable through `EDTSTabQuadRoundStyle`

## Preview

| **Tab Quad Round** | ![Quad Round](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,h_100/v1798446187/tabquad_uhsssy.gif) |

---

## Installation

Add to your `Podfile`:

```ruby
pod 'EDTS_DS_SwiftUI/TabQuadRound'
```

Then import it wherever you use the component:

```swift
import EDTS_DS_SwiftUI
```

---

## Usage

Every tab bar needs two things:

1. An array of `EDTSTabQuadRoundModel`, each with an `id`, a `title`, and a `badge` count.
2. A `@State` variable of type `String?` bound to `selectedId`.

### Basic

```swift
struct ContentView: View {
    @State private var selectedId: String?

    private let tabs = [
        EDTSTabQuadRoundModel(id: "all", title: "Semua", badge: 0),
        EDTSTabQuadRoundModel(id: "promo", title: "Promo", badge: 3),
        EDTSTabQuadRoundModel(id: "voucher", title: "Voucher", badge: 0)
    ]

    var body: some View {
        EDTSTabQuadRoundView(
            data: tabs,
            selectedId: $selectedId,
            onSelect: { index, id in
                print("Selected tab \(index) with id \(id)")
            }
        )
    }
}
```

### Showing the Selected Content

Switch your content on `selectedId`.

```swift
VStack(spacing: 0) {
    EDTSTabQuadRoundView(data: tabs, selectedId: $selectedId)

    switch selectedId {
    case "promo": PromoList()
    case "voucher": VoucherList()
    default: AllList()
    }
}
```

### Badges

A tab shows a badge when its `badge` is greater than `0`. Update the model to change or remove it.

```swift
EDTSTabQuadRoundModel(id: "promo", title: "Promo", badge: 12)  // shows "12"
EDTSTabQuadRoundModel(id: "all", title: "Semua", badge: 0)     // no badge
```

The badge grows with its number, so larger counts get a wider capsule. Cap the number yourself if you want something like "99+".

### Attributed Title

For rich text in a title, pass `titleAttributed` and leave `title` empty.

```swift
var text = AttributedString("Promo ")
var tag = AttributedString("NEW")
tag.font = .system(size: 10, weight: .bold)
text.append(tag)

EDTSTabQuadRoundModel(id: "promo", title: "", titleAttributed: text, badge: 0)
```

- `title` wins. `titleAttributed` is only shown when `title` is an empty string (`""`). If both are set, the plain `title` is shown.
- The style's font and color apply wherever the attributed text doesn't set its own. A color set inside the attributed text stays the same when the tab is selected, so it won't switch between the active and inactive colors.

### Selecting a Tab from Code

Set `selectedId` yourself. The bar updates, and with four or more tabs it scrolls the new tab to the center.

```swift
Button("Go to Voucher") {
    selectedId = "voucher"
}
```

`onSelect` is not called for changes made from code, only for taps.

### With a Custom Height

The height is the height of the whole bar. The tabs sit at the bottom of it, with the strip color above them.

```swift
EDTSTabQuadRoundView(
    data: tabs,
    selectedId: $selectedId,
    height: 48
)
```

### With Custom Style

```swift
var style = EDTSTabQuadRoundStyle()
style.containerBackgroundColor = EDTSColor.orange40
style.textActiveColor = EDTSColor.orange40
style.badgeActiveColor = EDTSColor.orange40
style.backgroundColor = EDTSColor.orange10

EDTSTabQuadRoundView(
    data: tabs,
    selectedId: $selectedId,
    style: style
)
```

### With Custom Fonts

The title font is shared by the selected and unselected tabs. The badge number has its own font.

```swift
var style = EDTSTabQuadRoundStyle()

// Title: change only what you need; the rest keeps its default
style.fontWeight = .bold
style.fontSize = 16

// Badge number
style.badgeFontSize = 12

// A whole Font takes priority over name, weight, and size
style.fontStyle = .system(size: 14, weight: .semibold)
style.fontSize = 30 // ignored, because fontStyle is set
```

### With a Custom Animation Speed

```swift
var style = EDTSTabQuadRoundStyle()
style.animationDuration = 0.4 // slower; the default is 0.25
```

---

## Public Interface

### `EDTSTabQuadRoundModel`

```swift
public struct EDTSTabQuadRoundModel {
    public var id: String
    public var title: String
    public var titleAttributed: AttributedString?
    public var badge: Int

    public init(
        id: String,
        title: String,
        titleAttributed: AttributedString? = nil,
        badge: Int
    )
}
```

| Property | Type | Description |
|---|---|---|
| `id` | `String` | Unique identifier of the tab. Must be unique within `data`; it is what `selectedId` holds |
| `title` | `String` | Text shown in the tab, limited to one line. When it is not empty, it is shown even if `titleAttributed` is set |
| `titleAttributed` | `AttributedString?` | Rich text for the title. Only shown when `title` is empty. Defaults to `nil` |
| `badge` | `Int` | Number shown in a badge next to the title. `0` or less hides the badge |

---

### `EDTSTabQuadRoundView`

```swift
init(
    data: [EDTSTabQuadRoundModel],
    selectedId: Binding<String?>,
    style: EDTSTabQuadRoundStyle = .init(),
    height: Double = 40,
    onSelect: ((_ index: Int, _ id: String) -> Void)? = nil
)
```

| Parameter | Type | Default | Description |
|---|---|---|---|
| `data` | `[EDTSTabQuadRoundModel]` | — (required) | The tabs |
| `selectedId` | `Binding<String?>` | — (required) | The `id` of the selected tab. The first tab is selected automatically when it is `nil` or not found in `data` |
| `style` | `EDTSTabQuadRoundStyle` | `.init()` | Colors, fonts, dimensions, and animation duration |
| `height` | `Double` | `40` | Height of the whole bar. The tabs are bottom-aligned inside it, so a `height` taller than the selected tab leaves a strip of `containerBackgroundColor` above |
| `onSelect` | `((Int, String) -> Void)?` | `nil` | Called with the tab's index and id every time the user taps a tab. Not called for changes made through `selectedId` |

---

### `EDTSTabQuadRoundStyle`

#### Colors

| Parameter | Type | Default | Description |
|---|---|---|---|
| `backgroundColor` | `Color` | `EDTSColor.blue20` | Background of unselected tabs |
| `backgroundActiveColor` | `Color` | `EDTSColor.white` | Background of the selected tab. It also shows in the inward curves of the neighboring tabs |
| `textColor` | `Color` | `EDTSColor.grey50` | Title color of unselected tabs |
| `textActiveColor` | `Color` | `EDTSColor.blue50` | Title color of the selected tab |
| `badgeColor` | `Color` | `EDTSColor.grey50` | Badge background on unselected tabs |
| `badgeActiveColor` | `Color` | `EDTSColor.blue50` | Badge background on the selected tab |
| `badgeTextColor` | `Color` | `EDTSColor.white` | Badge number color on unselected tabs |
| `badgeTextActiveColor` | `Color` | `EDTSColor.white` | Badge number color on the selected tab |
| `containerBackgroundColor` | `Color` | `EDTSColor.blue50` | Background of the whole bar, behind all tabs |

#### Fonts

For the title and the badge number, the font is chosen in this order:

1. `...Style`, when it is set
2. Otherwise, a custom font built from `...Name` and `...Size`, with `...Weight` applied when set

`FontWeight` is one of `.ultralight`, `.thin`, `.light`, `.regular`, `.medium`, `.semibold`, `.bold`, `.heavy`, or `.black`. A weight may have no visible effect if the font family doesn't include it; in that case, set the name to the font for that weight.

##### Tab title

One font is used for both the selected and the unselected tab.

| Parameter | Type | Default | Description |
|---|---|---|---|
| `fontStyle` | `Font?` | `nil` | A whole font. When set, the three properties below are ignored |
| `fontName` | `String` | `EDTSFont.Klik.B3.Semibold.fontName` | Font name |
| `fontWeight` | `FontWeight?` | `nil` | Weight applied to the font. `nil` keeps the weight of the font name |
| `fontSize` | `Double` | `EDTSFont.Klik.B3.Semibold.fontSize` | Font size |

##### Badge number

| Parameter | Type | Default | Description |
|---|---|---|---|
| `badgeFontStyle` | `Font?` | `nil` | A whole font. When set, the three properties below are ignored |
| `badgeFontName` | `String` | `EDTSFont.Klik.B4.Semibold.fontName` | Font name |
| `badgeFontWeight` | `FontWeight?` | `nil` | Weight applied to the font. `nil` keeps the weight of the font name |
| `badgeFontSize` | `Double` | `EDTSFont.Klik.B4.Semibold.fontSize` | Font size |

#### Dimensions

| Parameter | Type | Default | Description |
|---|---|---|---|
| `selectedWidth` | `Double` | `150` | Width of the selected tab, when the width isn't shared equally (see "Tab Widths") |
| `unselectedWidth` | `Double` | `86` | Width of unselected tabs, when the width isn't shared equally |
| `selectedHeight` | `Double` | `32` | Height of the selected tab |
| `unselectedHeight` | `Double` | `28` | Height of unselected tabs |
| `cornerRadius` | `Double` | `12` | Radius of the tab's rounded corners, outer and inward |
| `badgeSize` | `Double` | `14` | Minimum width and height of the badge capsule |

#### Animation

| Parameter | Type | Default | Description |
|---|---|---|---|
| `animationDuration` | `Double` | `0.25` | Duration in seconds of the selection animation (resize, corners, colors) and of the scroll-to-center |

---

## Behavior

### Tab Widths

The width of each tab depends on how many tabs there are.

| Tabs | Width of each tab | Scrolls |
|---|---|---|
| 1 | `selectedWidth`, aligned to the left | No |
| 2 | Half of the bar each | No |
| 3 | The selected tab is `selectedWidth`; the other two share the remaining width | Yes |
| 4 | The selected tab is `selectedWidth`; the others are `unselectedWidth` | Yes |
| 5 or more | If all tabs fit at `unselectedWidth` (wide screens), the bar's width is shared equally with 20% extra per tab. Otherwise the selected tab is `selectedWidth` and the others are `unselectedWidth` | Yes |

On a phone, five or more tabs always use `selectedWidth` and `unselectedWidth`.

### Shapes

| Tab | Shape |
|---|---|
| Selected | White, rounded top corners, soft shadow, drawn above its neighbors |
| Neighbor of the selected tab | The bottom corner facing the selected tab is rounded inward, so the selected tab's color shows in the curve |
| Other tabs | Square, with a faint shade along the bottom edge |
| Two tabs | The outer top corner of the unselected tab is rounded too |

### Selection & Scrolling

| Situation | What happens |
|---|---|
| `selectedId` is `nil` or not in `data` | The first tab is selected. This is checked when the view appears and whenever the list of ids changes |
| User taps a tab | `selectedId` updates, the tabs resize, and `onSelect` is called, even if the tab was already selected |
| `selectedId` changes from code | The tabs resize. `onSelect` is not called |
| Four or more tabs | The selected tab is scrolled to the horizontal center of the bar |
| Three tabs | The row scrolls, but the selected tab isn't re-centered |
| One or two tabs | The row doesn't scroll |
| User drags past the first or last tab | The list stops at the edge. It doesn't bounce, so the container never shows a gap |

The selected tab is also exposed to VoiceOver with the selected trait.

---

## Animation Behavior

All durations use `style.animationDuration` (0.25s by default). The animation type itself can't be configured.

| Phase | Trigger | Animation | Duration | Notes |
|---|---|---|---|---|
| Tab resize | `selectedId` changes | Ease in-out | `animationDuration` | The selected tab grows and the previous one shrinks. Applies to taps and to changes from code |
| Corner shape | `selectedId` changes | Ease in-out | `animationDuration` | Each corner goes smoothly between square and round, so a tab never jumps from one shape to the other |
| Shadows | `selectedId` changes | Ease in-out | `animationDuration` | The selected tab's shadow and the unselected tab's bottom shade fade in and out |
| Colors | `selectedId` changes | Ease in-out | `animationDuration` | Backgrounds, title, and badge colors fade to the new state |
| Scroll to center | `selectedId` changes with four or more tabs | Ease in-out | `animationDuration` | The selected tab is scrolled to the center of the bar |

The title font is the same for both states, so the title doesn't change size or weight when a tab is selected.

---

*For further customization, contact the UX Engineering team.*

# EDTSSearchField

The `EDTSSearchField` component is a single-line search input — it shows a search icon, a text field, and a clear button, and can animate its placeholder to hint at what the user can search for.

## Features

- Search icon and clear button that can both be replaced with your own images. The clear button fades and scales in while the field is focused and has text
- Border that changes color while the field is focused, with an optional active background
- Six placeholder animations: typing, sliding, and rolling, each with an optional fixed prefix
- `onSubmit` callback for the keyboard's search key
- Colors, font (name, weight, and size), icons, and dimensions configurable through `EDTSSearchFieldStyle`

## Preview

| Placeholder Type | Preview |
| ------------------- | ------- |
| Default | ![Default](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1794902158/WhatsApp_Image_2026-11-17_at_14.54.27_qnngxn.jpg) |
| Append | ![Append](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1794902260/WhatsApp_GIF_2026-11-17_at_14.57.18_mpcjrc.gif) |
| Append Prefix | ![Append Prefix](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1794902480/WhatsApp_GIF_2026-11-17_at_14.59.01_hmycvg.gif) |
| Slide Top Bottom | ![Slide Top Bottom](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1794902442/WhatsApp_GIF_2026-11-17_at_15.00.03_tbydxk.gif) |
| Slide Top Bottom Prefix | ![Slide Top Bottom Prefix](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1794902592/WhatsApp_GIF_2026-11-17_at_15.02.13_oefyue.gif) |
| Roll | ![Roll](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1797319212/roll_textfield_oh6j9e.gif) |
| Roll Prefix | ![Roll Prefix](https://res.cloudinary.com/dr6cm6n5f/image/upload/h_80,c_scale/v1797319212/roll_prefix_textfield_eodt0i.gif) |

---

## Installation

Add to your `Podfile`:

```ruby
pod 'EDTS_DS_SwiftUI/SearchField'
```

Then import it wherever you use the component:

```swift
import EDTS_DS_SwiftUI
```

---

## Usage

Every search field needs a `@State` variable of type `String` bound to `text`.

### Basic

```swift
struct ContentView: View {
    @State private var query = ""

    var body: some View {
        EDTSSearchField(
            text: $query,
            placeholder: "Cari produk"
        )
        .padding(.horizontal, 16)
    }
}
```

The field fills the width it is given and has no outer margin, so add your own padding.

### Searching on Submit

`onSubmit` is called when the user taps the keyboard's search key.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "Cari produk",
    onSubmit: { search(for: query) }
)
```

### Searching as the User Types

Observe the bound text.

```swift
EDTSSearchField(text: $query, placeholder: "Cari produk")
    .onChange(of: query) { newValue in
        search(for: newValue)
    }
```

### Custom Icons

By default the field shows the design system's search icon on the left, and the design system's `ic_error` icon as the clear button. Pass an `Image` to replace either one.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "Cari produk",
    iconLeading: Image(systemName: "magnifyingglass"),
    iconTrailing: Image(systemName: "xmark"),
    onIconLeadingTap: { openScanner() }
)
```

- Icons are tinted with the style colors, so the image's own colors are ignored: `iconTintColor` for the leading icon and `btnClearColor` for the clear button.
- `iconTrailing` replaces the clear button's image. The button still empties the text and is still only shown while the field is focused and has text.
- The leading icon is only tappable when you pass `onIconLeadingTap`.

### Animated Placeholder

Pass a `placeholderAnimation` to animate the placeholder while the field is empty.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "Cari produk",
    placeholderAnimation: EDTSSearchFieldAnimation(type: .append)
)
```

| Type | Result |
|---|---|
| `.append` | The placeholder is typed one letter at a time: "C", "Ca", "Car", "Cari"… |
| `.appendPrefix` | A `prefix` stays in place, and the placeholder after it is typed out with a cursor: "Cari pro\|" |
| `.slideTopBottom` | Each letter slides in from the top, one after another |
| `.slideTopBottomPrefix` | A `prefix` stays in place, and the letters of the placeholder after it slide in from the top |
| `.rollTopBottom` | The whole placeholder rolls out downward and rolls back in from the top, again and again |
| `.rollTopBottomPrefix` | A `prefix` stays in place, and the placeholder after it rolls out downward and back in from the top |

Change the pace with `speed`:

```swift
EDTSSearchFieldAnimation(type: .append, speed: 0.15)
```

For the typing and sliding types, `speed` is the time between two letters. For the rolling types, one roll takes `speed` × 4 seconds.

#### Fixed Prefix

With `.appendPrefix`, `.slideTopBottomPrefix`, or `.rollTopBottomPrefix`, the word you pass as `prefix` always stays visible, and only the `placeholder` is animated after it. The prefix and the placeholder are separated by a space.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "produk",
    placeholderAnimation: EDTSSearchFieldAnimation(type: .appendPrefix, prefix: "Cari")
)
```

This shows "Cari |", then "Cari p|", "Cari pr|", and so on until "Cari produk|".

Change the cursor with `cursorSymbol`:

```swift
EDTSSearchFieldAnimation(type: .appendPrefix, cursorSymbol: "_", prefix: "Cari")
```

To have the letters slide in instead of being typed, use `.slideTopBottomPrefix`. It has no cursor.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "produk",
    placeholderAnimation: EDTSSearchFieldAnimation(type: .slideTopBottomPrefix, prefix: "Cari")
)
```

To roll the placeholder instead, use `.rollTopBottomPrefix`. Here "Cari" stays still and only "produk" rolls. It has no cursor.

```swift
EDTSSearchField(
    text: $query,
    placeholder: "produk",
    placeholderAnimation: EDTSSearchFieldAnimation(type: .rollTopBottomPrefix, prefix: "Cari")
)
```

- The animation runs only while the field is empty. It stops as soon as the user types, and starts over if they clear the field.
- With the typing and sliding types, when the whole placeholder is shown it holds for 2 seconds and then starts again.
- With the rolling types, the placeholder rests for 2 seconds between rolls.

### Clearing from Code

Set the bound text to an empty string. The clear button does the same when tapped.

```swift
Button("Reset") {
    query = ""
}
```

### With Custom Style

```swift
var style = EDTSSearchFieldStyle()
style.bgColor = EDTSColor.grey10
style.bgActiveColor = EDTSColor.white
style.borderColor = EDTSColor.grey20
style.borderActiveColor = EDTSColor.orange40
style.iconTintColor = EDTSColor.orange40
style.cornerRadius = 20

EDTSSearchField(
    text: $query,
    placeholder: "Cari produk",
    style: style
)
```

### With Custom Font

The text the user types and the placeholder share one font, so changing it changes both.

```swift
var style = EDTSSearchFieldStyle()

// Change only what you need; the rest keeps its default
style.fontWeight = .medium
style.fontSize = 16

// A whole Font takes priority over name, weight, and size
style.fontStyle = .system(size: 18, weight: .medium)
style.fontSize = 30 // ignored, because fontStyle is set

EDTSSearchField(text: $query, placeholder: "Cari produk", style: style)
```

---

## Public Interface

### `EDTSSearchField`

```swift
init(
    text: Binding<String>,
    placeholder: String = "Search",
    placeholderAnimation: EDTSSearchFieldAnimation? = nil,
    iconLeading: Image? = nil,
    iconTrailing: Image? = nil,
    style: EDTSSearchFieldStyle = .init(),
    onIconLeadingTap: (() -> Void)? = nil,
    onSubmit: (() -> Void)? = nil
)
```

| Parameter | Type | Default | Description |
|---|---|---|---|
| `text` | `Binding<String>` | — (required) | The text in the field |
| `placeholder` | `String` | `"Search"` | Hint shown while the field is empty. With a prefix type, this is the animated part that follows `prefix`. It is also the field's accessibility label |
| `placeholderAnimation` | `EDTSSearchFieldAnimation?` | `nil` | Animates the placeholder while the field is empty. `nil` shows it as plain text |
| `iconLeading` | `Image?` | `nil` | Icon before the text. `nil` shows the design system's search icon (`ic_search`) |
| `iconTrailing` | `Image?` | `nil` | Image of the clear button. `nil` shows the design system's `ic_error` icon. The button still clears the text |
| `style` | `EDTSSearchFieldStyle` | `.init()` | Colors, font, and dimensions |
| `onIconLeadingTap` | `(() -> Void)?` | `nil` | Called when the leading icon is tapped. The icon is only tappable when this is set |
| `onSubmit` | `(() -> Void)?` | `nil` | Called when the user taps the keyboard's search key |

---

### `EDTSSearchFieldAnimation`

```swift
init(
    type: EDTSPlaceholderAnimationType,
    speed: TimeInterval = 0.1,
    cursorSymbol: String = "|",
    prefix: String = ""
)
```

| Parameter | Type | Default | Description |
|---|---|---|---|
| `type` | `EDTSPlaceholderAnimationType` | — (required) | One of the six animation types listed below |
| `speed` | `TimeInterval` | `0.1` | Typing and sliding types: seconds between two letters. Rolling types: one roll takes `speed` × 4 seconds. Values below `0.01` are treated as `0.01` |
| `cursorSymbol` | `String` | `"\|"` | Symbol shown after the typed part. Only used by `.appendPrefix` |
| `prefix` | `String` | `""` | Text that stays in place before the animated placeholder, separated from it by a space. Only used by `.appendPrefix`, `.slideTopBottomPrefix`, and `.rollTopBottomPrefix` |

---

### `EDTSSearchFieldStyle`

#### Colors

| Parameter | Type | Default | Description |
|---|---|---|---|
| `textColor` | `Color` | `.primary` | Color of the text the user types |
| `placeholderColor` | `Color` | System placeholder color | Color of the placeholder |
| `bgColor` | `Color` | `EDTSColor.white` | Background of the field |
| `bgActiveColor` | `Color` | `Color.clear` | Background of the field while it is focused |
| `borderColor` | `Color` | `EDTSColor.grey30` | Border color |
| `borderActiveColor` | `Color` | `EDTSColor.blue10` | Border color while the field is focused |
| `iconTintColor` | `Color` | `EDTSColor.grey60` | Tint of the leading icon |
| `btnClearColor` | `Color` | `EDTSColor.grey40` | Tint of the clear button |

#### Font

The text the user types and the placeholder use the same font. The font is chosen in this order:

1. `fontStyle`, when it is set
2. Otherwise, a custom font built from `fontName` and `fontSize`, with `fontWeight` applied when set

`FontWeight` is one of `.ultralight`, `.thin`, `.light`, `.regular`, `.medium`, `.semibold`, `.bold`, `.heavy`, or `.black`. A weight may have no visible effect if the font family doesn't include it; in that case, set `fontName` to the font for that weight.

| Parameter | Type | Default | Description |
|---|---|---|---|
| `fontStyle` | `Font?` | `nil` | A whole font. When set, the three properties below are ignored |
| `fontName` | `String` | `EDTSFont.Klik.B3.Regular.fontName` | Font name |
| `fontWeight` | `FontWeight?` | `nil` | Weight applied to the font. `nil` keeps the weight of the font name |
| `fontSize` | `Double` | `EDTSFont.Klik.B3.Regular.fontSize` | Font size |

#### Dimensions

| Parameter | Type | Default | Description |
|---|---|---|---|
| `borderWidth` | `Double` | `1` | Border thickness |
| `iconSize` | `Double` | `24` | Width and height of the leading icon |
| `btnClearSize` | `Double` | `20` | Width and height of the clear button |
| `contentSpacing` | `Double` | `8` | Space between the leading icon, the text, and the clear button |
| `height` | `Double` | `36` | Minimum height of the field |
| `cornerRadius` | `Double` | `8` | Corner radius of the field |
| `paddingTop` | `Double` | `8` | Space between the border and the content, at the top |
| `paddingBottom` | `Double` | `8` | Space between the border and the content, at the bottom |
| `paddingLeading` | `Double` | `8` | Space between the border and the content, at the start |
| `paddingTrailing` | `Double` | `8` | Space between the border and the content, at the end |

The field is as tall as its content plus `paddingTop` and `paddingBottom`, but never shorter than `height`. With the defaults that is 40pt (24pt icon plus 8pt above and below). Set `paddingTop` and `paddingBottom` to `6` to get 36pt.

The clear button's space (`btnClearSize` plus `contentSpacing`) stays reserved while the button is hidden, so the text area keeps the same width.

---

### `EDTSPlaceholderAnimationType`

| Case | Description |
|---|---|
| `.append` | The placeholder is typed one letter at a time |
| `.appendPrefix` | Like `.append`, but `prefix` stays in place before the typed part, and `cursorSymbol` follows it |
| `.slideTopBottom` | Each letter slides in from the top |
| `.slideTopBottomPrefix` | Like `.slideTopBottom`, but `prefix` stays in place before the sliding letters |
| `.rollTopBottom` | The whole placeholder rolls out downward and back in from the top, repeatedly |
| `.rollTopBottomPrefix` | Like `.rollTopBottom`, but `prefix` stays in place before the rolling placeholder |

---

## Behavior

| Situation | What happens |
|---|---|
| User taps anywhere on the field | The text field is focused and the keyboard opens |
| Field is focused | The border changes to `borderActiveColor` and the background to `bgActiveColor` |
| Field is focused and has text | The clear button fades and scales in. Tapping it empties `text`, with no press effect |
| Text is emptied or the field loses focus | The clear button fades and scales out |
| Field is empty | The placeholder is shown, animated if `placeholderAnimation` is set |
| User types | The placeholder and its animation stop |
| User clears the field | The placeholder comes back and its animation starts over |
| Leading icon is tapped | `onIconLeadingTap` is called, if set. Without it the icon is not tappable |
| User taps the keyboard's search key | `onSubmit` is called |
| `placeholder` or `placeholderAnimation` changes | The animation restarts from the beginning |

The placeholder is the field's accessibility label (with `.appendPrefix`, `.slideTopBottomPrefix`, or `.rollTopBottomPrefix` the `prefix` is read first), and the clear button is announced as "Clear text". The clear button is hidden from VoiceOver while it is not shown.

---

## Animation Behavior

These animations are fixed and can't be configured, apart from the speed of the placeholder animations.

| Phase | Trigger | Animation | Duration | Notes |
|---|---|---|---|---|
| Clear button | The button is shown or hidden | Ease in-out | 0.2s | Fades (opacity 0 to 1) and scales (50% to 100%), and reverses when hiding |
| Letter reveal | The field is empty and the type is `.append`, `.appendPrefix`, `.slideTopBottom`, or `.slideTopBottomPrefix` | Step by step | `speed` per letter | Each letter is added after `speed` seconds. With a prefix type, the `prefix` stays and only the letters after it are added |
| Hold | All letters are shown | — | 2s | The full placeholder stays before the animation starts over |
| Letter slide | `.slideTopBottom` or `.slideTopBottomPrefix` reveals a letter | Ease out | 0.2s | The letter moves 8pt down into place while fading in |
| Roll | The field is empty and the type is `.rollTopBottom` or `.rollTopBottomPrefix` | Ease in-out | `speed` × 4 (0.4s by default) | The placeholder moves out downward while fading, and the same text moves in from the top while fading. With `.rollTopBottomPrefix` the `prefix` stays still |
| Rest | Between two rolls | — | 2s | The placeholder stays still before the next roll |

---

*For further customization, wrap `EDTSSearchField` in your own view, or contact the UX Engineering team.*

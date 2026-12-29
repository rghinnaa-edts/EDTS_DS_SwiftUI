# EDTSRadioGroup

`EDTSRadioGroup` is a SwiftUI container that renders a list of [`EDTSRadioButton`](https://github.com/rghinnaa-edts/EDTS_DS/blob/main/EDTS_DS_SwiftUI/Documentation/EDTSRadioButton.md) items and manages single selection for you.

## Features

- **Flexible data sources:** build the group from title and description pairs (`[[String]]`), or `[[AttributedString]]`.
- **Single selection:** manage selection through a single `Binding<Int?>`, where `nil` means no selection.
- **Three layouts:**
  - `vertical`
  - `horizontal`
  - `spanGrid(Int)` for a fixed-column grid
- **Configurable spacing and padding:** adjust horizontal and vertical spacing independently, and optionally override the outer padding on each edge.
- **Radio button customization:** use the `configureRadioButton(_:)` modifier to style every radio button in the group (colors, fonts, state, etc.) without rebuilding them manually.

---

## Preview

| Feature / Variation | Preview |
| ------------------- | ------- |
| **RadioGroup — Vertical** | ![RadioGroup Vertical](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1777343370/radio_group_vertical_pfgwax.gif) |
| **RadioGroup — Horizontal** | ![RadioGroup Horizontal](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1777343370/radio_group_horizontal_lukzi3.gif) |
| **RadioGroup — Span Grid** | ![RadioGroup Span Grid](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1777343370/radio_group_span_grid_bdmv8u.gif) |

---

## Basic Usage

### Title and Description

Each item is a `[title, description]` array. The description is optional.

```swift
struct ContentView: View {
    @State private var selected: Int? = 0

    var body: some View {
        EDTSRadioGroup(
            data: [
                ["Regular", "3-5 business days"],
                ["Express", "1-2 business days"],
                ["Same day", "Delivered today"]
            ],
            selectedIndex: $selected,
            displayMode: .vertical
        )
    }
}
```

### Attributed Text

```swift
EDTSRadioGroup(
    dataAttributed: [
        [AttributedString("Regular"), AttributedString("3-5 business days")],
        [AttributedString("Express"), AttributedString("1-2 business days")]
    ],
    selectedIndex: $selected
)
```

### Display Modes

```swift
// Horizontally scrolling single row
EDTSRadioGroup(data: items, selectedIndex: $selected, displayMode: .horizontal)

// 2-column grid
EDTSRadioGroup(data: items, selectedIndex: $selected, displayMode: .spanGrid(2))
```

### Customize Radio Button Appearance Inside Group

```swift
EDTSRadioGroup(data: items, selectedIndex: $selected, displayMode: .spanGrid(3))
    .configureRadioButton { radioButton in
        radioButton.titleFontWeight = "light"
        radioButton.titleColorActive = .blue
        radioButton.iconBgColorActive = .blue
    }
```

### No Initial Selection

```swift
@State private var selected: Int? = nil
```

---

## Initializers

| Initializer | Description |
| ----------- | ----------- |
| `init(data:selectedIndex:displayMode:horizontalSpacing:verticalSpacing:paddingTop:paddingBottom:paddingLeading:paddingTrailing:)` | Items as `[[String]]` (`[title, description]` per item) |
| `init(dataAttributed:selectedIndex:displayMode:horizontalSpacing:verticalSpacing:paddingTop:paddingBottom:paddingLeading:paddingTrailing:)` | Items as `[[AttributedString]]` (`[title, description]` per item) |

---

## Display Modes

| Mode | Description |
| ---- | ----------- |
| `.vertical` | Single-column vertical list (default) |
| `.horizontal` | Horizontally scrolling single-row list |
| `.spanGrid(Int)` | Multi-column grid with the specified number of columns |

**Example:**
```swift
displayMode: .spanGrid(2)  // 2-column grid
```

### `EDTSSelectionDisplayMode` Enum

```swift
public enum EDTSSelectionDisplayMode: Equatable {
    case vertical
    case horizontal
    case spanGrid(Int)
}
```

| Case | Scroll Direction | Columns | Description |
| ---- | ---------------- | ------- | ----------- |
| `.vertical` | Vertical | 1 | Single-column stacked list |
| `.horizontal` | Horizontal | 1 | Single-row horizontally scrollable list |
| `.spanGrid(Int)` | Vertical | N | Multi-column grid. Values below `1` are treated as `1` |

---

## Properties Reference

### Data Properties

| Property Name | Type | Default | Description |
| ------------- | ---- | ------- | ----------- |
| `data` | `[[String]]` | Required (or `[]`) | `[title, description]` string arrays, one per radio item. Set through `init(data:...)`. |
| `dataAttributed` | `[[AttributedString]]` | Required (or `[]`) | `[title, description]` attributed string arrays. Set through `init(dataAttributed:...)`. |
| `selectedIndex` | `Binding<Int?>` | Required | Index of the currently selected item. `nil` means no selection |
| `displayMode` | `EDTSSelectionDisplayMode` | `.vertical` | Layout mode (`.vertical`, `.horizontal`, `.spanGrid(Int)`) |

### Layout Properties

| Property Name | Type | Default | Description |
| ------------- | ---- | ------- | ----------- |
| `horizontalSpacing` | `CGFloat` | `8` | Horizontal spacing between items (used by `.horizontal` and `.spanGrid`) |
| `verticalSpacing` | `CGFloat` | `8` | Vertical spacing between rows (used by `.vertical` and `.spanGrid`) |
| `paddingTop` | `CGFloat?` | `nil` | Top padding around the group content. When `nil`, it uses the automatic ripple bleed |
| `paddingBottom` | `CGFloat?` | `nil` | Bottom padding around the group content. When `nil`, it uses the automatic ripple bleed |
| `paddingLeading` | `CGFloat?` | `nil` | Leading padding around the group content. When `nil`, it uses the automatic ripple bleed |
| `paddingTrailing` | `CGFloat?` | `nil` | Trailing padding around the group content. When `nil`, it uses the automatic ripple bleed |

---

## Public Functions

| Function | Description |
| -------- | ----------- |
| `configureRadioButton(_ configure: @escaping (inout EDTSRadioButton) -> Void) -> EDTSRadioGroup` | Customizes every [`EDTSRadioButton`](https://github.com/rghinnaa-edts/EDTS_DS/blob/main/EDTS_DS_SwiftUI/Documentation/EDTSRadioButton.md) rendered inside the group. Returns a new `EDTSRadioGroup`, so call it directly on the group |

> **Note:** The group sets `isActive` and `onTapRadioButton` on every button **after** your configuration closure runs. Values you set for those two properties inside `configureRadioButton` are overwritten. Title and description text cannot be changed here either, because they come from the group's data. The closure is also called once on a default `EDTSRadioButton()` "probe" to read `boxSize` (default `20` if unset) for the automatic padding, so keep it free of side effects.

---

## Selection Behavior

| Behavior | Description |
| -------- | ----------- |
| Single selection | Only the item whose index equals `selectedIndex` is active |
| Tap on an item | Sets `selectedIndex` to that item's index |
| Tap on the selected item | No change (a radio button is not deselected by tapping it again) |
| Clearing the selection | Set `selectedIndex = nil` from your code |

---

## Data Row Format

| Row contents | Result |
| ------------ | ------ |
| `["Title", "Description"]` | Title and description |
| `["Title"]` | Title only. The description is hidden (the radio button's default placeholder text is **not** used) |
| `[]` | No title and no description |

---

## Notes

- Items are identified by their index, so reordering `data` changes which row is considered selected
- The group applies one configuration to all radio buttons. It has no per-item disabled state. Setting `radioButton.radioButtonState = .disabled` in `configureRadioButton` disables every item
- **Automatic padding (ripple bleed):** to keep the radio button ripple from being clipped by the `ScrollView`, the group pads its content by `boxSize × (1.8 − 1) / 2` on each edge (`8` for the default box size of `20`). Set `paddingTop`, `paddingBottom`, `paddingLeading`, or `paddingTrailing` to override any edge.

---

*For further customization, you can ask UX Engineer or wrap `EDTSRadioGroup` in your own view, or add additional functionality as required.*

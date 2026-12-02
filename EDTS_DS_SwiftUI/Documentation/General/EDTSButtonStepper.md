# EDTSButtonStepper

The `EDTSButtonStepper` component is a compact quantity control used to add, remove, or set an item count inline, built for **SwiftUI**.

## Features

- Four types: `stepper`, `icon`, `number`, and `collapsible`
- Two color variants: `blue` and `white`
- Two-way `quantity` binding with a configurable step size (`quantityMultiple`)
- Collapsible type that expands from a single plus button into a full stepper, with an optional `isExpanded` binding for external control
- Disabled state for the whole control, plus a separate `isPlusDisabled` for the plus button only
- Per-element color overrides, border, and corner radius through `EDTSButtonStepperColors`
- Rolling number animation on quantity change (iOS 17+, skipped when *Reduce Motion* is on)

---

## Preview

| Type | Variant `Blue` | Variant `White` |
|----------|-----|-----|
| `Icon` | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_100/v1772091335/icon-blue_f742s3.jpg)  | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_100/v1772091335/icon-white_lojajh.jpg) |
| `Number` | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_100/v1772091335/number-blue_svztcl.jpg) | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_100/v1772091335/number-white_thgfzy.jpg) |
| `Stepper` | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_200/v1772091338/stepper-blue_zp0eyq.gif) | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_200/v1772091338/stepper-white_vyu4b0.gif) |
| `Collapsible` | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_200/v1772167459/collapsible-blue_gcthuf.gif) | ![Button Stepper Preview](https://res.cloudinary.com/dr6cm6n5f/image/upload/c_scale,w_200/v1772167459/collapsible-white_hbvjak.gif) |

---

## Installation

Add to your `Podfile`:

```ruby
pod 'EDTS_DS_SwiftUI/ButtonStepper'
```

Then import it wherever you use the component:

```swift
import EDTS_DS_SwiftUI
```

This relies on the design token types already available in the pod (`EDTSColor`) and the `ic_plus` and `ic_minus` assets in the design-system bundle (`Bundle.edtsDS`).

---

## Usage

### Basic

```swift
@State private var qty = 0

EDTSButtonStepper(quantity: $qty)
```

### White Variant

```swift
EDTSButtonStepper(quantity: $qty, variant: .white)
```

### Icon

```swift
EDTSButtonStepper(
    quantity: $qty,
    type: .icon,
    onSingleTap: { print("tapped") }
)
```

### Number

```swift
EDTSButtonStepper(
    quantity: $qty,
    variant: .white,
    type: .number,
    onSingleTap: { print("tapped") }
)
```

### Collapsible

```swift
EDTSButtonStepper(
    quantity: $qty,
    type: .collapsible,
    onCollapsibleChange: { isShown in print("expanded:", isShown) }
)
```

Tapping the collapsed button sets the quantity to `1` if it is `0`, then expands. Tapping minus at quantity `1` (or less) collapses it again.

### Collapse From Outside

```swift
@State private var qty = 0
@State private var expanded = false

EDTSButtonStepper(quantity: $qty, type: .collapsible, isExpanded: $expanded)

// later, for example when the user taps elsewhere:
expanded = false
```

### Step Size

```swift
EDTSButtonStepper(quantity: $qty, quantityMultiple: 5)
```

### Quantity Callbacks

```swift
EDTSButtonStepper(
    quantity: $qty,
    onMinus: { newQty in print("minus ->", newQty) },
    onPlus: { newQty in print("plus ->", newQty) }
)
```

### Disabled

```swift
// Whole control
EDTSButtonStepper(quantity: $qty, isDisabled: true)

// Plus button only (for example, stock limit reached)
EDTSButtonStepper(quantity: $qty, isPlusDisabled: true)
```

### With Custom Colors

```swift
EDTSButtonStepper(
    quantity: $qty,
    variant: .white,
    colors: EDTSButtonStepperColors(
        plus: EDTSColor.white,
        plusBackground: EDTSColor.green50
    )
)
```

### With Border and Corner Radius

```swift
EDTSButtonStepper(
    quantity: $qty,
    variant: .white,
    colors: EDTSButtonStepperColors(
        border: EDTSColor.grey40,
        borderWidth: 2,
        cornerRadius: 8
    )
)
```

---

## Public Interface

`EDTSButtonStepper` is configured entirely through its initializer.

### Content

| Parameter | Type | Default | Description |
|---|---|---|---|
| `quantity` | `Binding<Int>` | — (required) | Two-way binding to the current quantity |
| `variant` | `StepperVariant` | `.blue` | Color variant: `.blue` or `.white` |
| `type` | `StepperType` | `.stepper` | Layout: `.stepper`, `.icon`, `.number`, or `.collapsible` |
| `quantityMultiple` | `Int` | `1` | Step size for plus and minus. Values below `1` are treated as `1` |

### State

| Parameter | Type | Default | Description |
|---|---|---|---|
| `isDisabled` | `Bool` | `false` | Shows the disabled colors and blocks plus, the collapsed button, and the `.icon` / `.number` button. Minus still works |
| `isPlusDisabled` | `Bool` | `false` | Disables only the plus button |
| `isExpanded` | `Binding<Bool>?` | `nil` | `.collapsible` only. Write `false` to collapse from outside, or read it to observe expansion. When `nil`, the view keeps its own state |

### Callbacks

| Parameter | Type | Default | Description |
|---|---|---|---|
| `onMinus` | `((Int) -> Void)?` | `nil` | Called after minus with the new quantity |
| `onPlus` | `((Int) -> Void)?` | `nil` | Called after plus with the new quantity |
| `onCollapsibleChange` | `((Bool) -> Void)?` | `nil` | `.collapsible` only. `true` when it expands, `false` when it collapses |
| `onSingleTap` | `(() -> Void)?` | `nil` | Called when the `.icon` or `.number` button is tapped |

### Types

#### `StepperType`

| Value | Size | Description |
|---|---|---|
| `.stepper` | `90 x 32` | Minus button, quantity label, and plus button |
| `.icon` | `32 x 32` | A single round button with a plus icon |
| `.number` | `32 x 32` | A single round button showing the current quantity |
| `.collapsible` | `32 x 32` collapsed, `90 x 32` expanded | Starts as a plus button and expands to the left into a full stepper. The view always reserves `90` pt of width, aligned to the trailing edge |

#### `StepperVariant`

| Value | Description |
|---|---|
| `.blue` | Blue container with a white minus and a white plus circle. No border |
| `.white` | White container with a `1` pt border, a grey minus, and a blue plus circle |

### Colors (`EDTSButtonStepperColors`)

Pass through the `colors` parameter. Every field is optional, and a `nil` field falls back to the default for the current variant, type, and state. Custom values never override the disabled look.

| Field | Type | Description |
|---|---|---|
| `textQuantity` | `Color?` | Quantity label color (`.stepper` and expanded `.collapsible`) |
| `background` | `Color?` | Container background (`.stepper` and expanded `.collapsible`) |
| `minus` | `Color?` | Minus icon color |
| `minusBackground` | `Color?` | Minus circle background |
| `plus` | `Color?` | Plus icon color |
| `plusBackground` | `Color?` | Plus circle background |
| `icon` | `Color?` | Plus icon color of `.icon` and the collapsed `.collapsible` button |
| `iconBackground` | `Color?` | Background of `.icon` and the collapsed `.collapsible` button |
| `number` | `Color?` | Text color of `.number` |
| `numberBackground` | `Color?` | Background of `.number` |
| `border` | `Color?` | Border color. Takes priority over the default border colors below |
| `borderWidth` | `CGFloat?` | Border width. Default `0` for `.blue`, `1` for `.white` |
| `cornerRadius` | `CGFloat?` | Container corner radius. Default `16`, which makes a capsule at the `32` pt height |

### Default Colors

| Element | `.blue` | `.white` |
|---|---|---|
| Container background | `blue50` | `white` |
| Quantity text | `white` | `grey70` |
| Minus circle | `blue50` | `white` |
| Minus icon | `white` | `grey60` |
| Plus circle | `white` | `blue50` |
| Plus icon | `blue50` | `white` |
| `.icon` / `.number` / collapsed background | `blue50` | `white` |
| `.icon` / `.number` / collapsed icon or number | `white` | `blue50` |
| Border color | `blue50` | `grey30` |

Special cases:

- The minus icon uses the `disabled` color when the quantity is `0`, in both variants.
- `.icon` and `.number` always use `blue50` as the border color.
- `.collapsible` with `.white` uses the icon color as the border color (`blue50` by default), in both the collapsed and expanded states.

### Disabled Colors (`isDisabled`)

| Element | `.blue` | `.white` |
|---|---|---|
| Container background | `disabled` | `white` |
| Quantity text | `white` | `grey30` |
| Minus circle / icon | `disabled` / `white` | `white` / `disabled` |
| Plus circle / icon | `disabled` / `white` | `disabled` / `white` |
| `.icon` / `.number` / collapsed background | `disabled` | `disabled` |
| `.icon` / `.number` / collapsed icon or number | `white` | `white` |
| Border (`.icon`, `.number`) | none | none |

`isPlusDisabled` alone only changes the plus button to the `disabled` circle with a white icon.

### Layout

| Element | Size |
|---|---|
| Container height | `32` |
| Stepper width | `90` |
| Plus / minus circle | `24 x 24` |
| Plus / minus icon | `16 x 16` |
| Horizontal inset | `4` |
| Quantity label | Fills the space between the buttons, `14` pt semibold |

### Behavior

- **Plus:** adds `quantityMultiple`, then calls `onPlus`. Does nothing when `isDisabled` or `isPlusDisabled` is `true`.
- **Minus:** does nothing at quantity `0`. Otherwise subtracts `quantityMultiple` (clamped to a minimum of `0`), then calls `onMinus`.
- **Collapsible:** minus at quantity `1` or less collapses the stepper and calls `onCollapsibleChange(false)`.
- **Accessibility:** the buttons are labeled "Decrease quantity" and "Increase quantity", and the label exposes the quantity as its value.

---

*For further customization, wrap `EDTSButtonStepper` in your own view, or contact the UX Engineering team.*

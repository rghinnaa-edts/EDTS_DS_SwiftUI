# EDTSButtonStepper

The `EDTSButtonStepper` component is a compact quantity control used to add, remove, or set an item count inline, built for **SwiftUI**.

## Features

- Four types: `stepper`, `icon`, `number`, and `collapsible`
- Two color variants: `blue` and `white`
- Two-way `quantity` binding with a configurable step size (`quantityMultiple`)
- Collapsible type that expands from a single plus button into a full stepper, with an optional `isExpanded` binding for external control
- Disabled state for the whole control, plus a separate `isPlusDisabled` for the plus button only
- Per-element color overrides, including disabled colors, border, and corner radius through `EDTSButtonStepperColors`
- Custom font (style, name, weight, and size) and custom minus and plus icons
- Custom width and height: set one and the other follows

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

### With Custom Disabled Colors

```swift
EDTSButtonStepper(
    quantity: $qty,
    isDisabled: true,
    colors: EDTSButtonStepperColors(
        disabledIcon: EDTSColor.grey60,
        disabledText: EDTSColor.grey60,
        disabledBackground: EDTSColor.grey30
    )
)
```

`disabledBackground` colors the capsule and both button circles, so the circles blend into the capsule.

### With Custom Font

```swift
EDTSButtonStepper(
    quantity: $qty,
    fontName: EDTSFont.Klik.B3.Semibold.fontName,
    fontSize: 16
)

// A whole Font takes priority over name, weight, and size
EDTSButtonStepper(quantity: $qty, fontStyle: .system(size: 16, weight: .bold))
```

### With Custom Icons

```swift
EDTSButtonStepper(
    quantity: $qty,
    minusIcon: Image(systemName: "trash"),
    plusIcon: Image(systemName: "plus")
)
```

Icons are tinted with the stepper's colors, so the image's own colors are ignored. `plusIcon` is also used by the `.icon` type and the collapsed `.collapsible` button.

### With Custom Size

```swift
EDTSButtonStepper(quantity: $qty, height: 48)
EDTSButtonStepper(quantity: $qty, width: 180)
EDTSButtonStepper(quantity: $qty, width: 140, height: 40)
EDTSButtonStepper(quantity: $qty, type: .icon, height: 40)
```

See "Size" below for the rules.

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
| `isDisabled` | `Bool` | `false` | Shows the disabled colors and blocks minus, plus, the collapsed button, and the `.icon` / `.number` button |
| `isPlusDisabled` | `Bool` | `false` | Disables only the plus button |
| `isExpanded` | `Binding<Bool>?` | `nil` | `.collapsible` only. Write `false` to collapse from outside, or read it to observe expansion. When `nil`, the view keeps its own state |

### Appearance

| Parameter | Type | Default | Description |
|---|---|---|---|
| `colors` | `EDTSButtonStepperColors` | `.init()` | Color, border, and corner radius overrides |
| `fontStyle` | `Font?` | `nil` | A whole font. When set, `fontName`, `fontWeight`, and `fontSize` are ignored |
| `fontName` | `String?` | `nil` | Custom font name. `nil` uses the system font |
| `fontWeight` | `FontWeight?` | `nil` | Font weight. `nil` means semibold for the system font, or the weight of `fontName` |
| `fontSize` | `Double?` | `nil` | Font size. `nil` uses `14`, scaled with the control's size |
| `minusIcon` | `Image?` | `nil` | Minus icon. `nil` uses `ic_minus` |
| `plusIcon` | `Image?` | `nil` | Plus icon. `nil` uses `ic_plus` |
| `width` | `Double?` | `nil` | Width of the control. See "Size" |
| `height` | `Double?` | `nil` | Height of the control. See "Size" |

### Callbacks

| Parameter | Type | Default | Description |
|---|---|---|---|
| `onMinus` | `((Int) -> Void)?` | `nil` | Called after minus with the new quantity |
| `onPlus` | `((Int) -> Void)?` | `nil` | Called after plus with the new quantity |
| `onCollapsibleChange` | `((Bool) -> Void)?` | `nil` | `.collapsible` only. `true` when it expands, `false` when it collapses |
| `onSingleTap` | `(() -> Void)?` | `nil` | Called when the `.icon` or `.number` button is tapped |

### Types

#### `StepperType`

| Value | Default size | Description |
|---|---|---|
| `.stepper` | `90 x 32` | Minus button, quantity label, and plus button |
| `.icon` | `32 x 32` | A single round button with a plus icon |
| `.number` | `32 x 32` | A single round button showing the current quantity |
| `.collapsible` | `32 x 32` collapsed, `90 x 32` expanded | Starts as a plus button and expands to the left into a full stepper. The view always reserves the expanded width, aligned to the trailing edge |

#### `StepperVariant`

| Value | Description |
|---|---|
| `.blue` | Blue container with a white minus and a white plus circle. No border |
| `.white` | White container with a `1` pt border, a grey minus, and a blue plus circle |

### Colors (`EDTSButtonStepperColors`)

Pass through the `colors` parameter. Every field is optional, and a `nil` field falls back to the default for the current variant, type, and state. When `isDisabled` is `true`, the icon, text, and background colors come only from the `disabled...` fields or their defaults.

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
| `borderWidth` | `Double?` | Border width. Default `0` for `.blue`, `1` for `.white` |
| `cornerRadius` | `Double?` | Container corner radius. Defaults to half the height, which makes a capsule |
| `disabledIcon` | `Color?` | Minus and plus icons when disabled, including `.icon` and the collapsed button |
| `disabledText` | `Color?` | Quantity and `.number` text when disabled |
| `disabledBackground` | `Color?` | Capsule and button circle backgrounds when disabled |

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

These are the defaults. Override them with `disabledIcon`, `disabledText`, and `disabledBackground`.

| Element | `.blue` | `.white` |
|---|---|---|
| Container background | `disabled` | `white` |
| Quantity text | `white` | `grey30` |
| Minus circle / icon | `disabled` / `white` | `white` / `disabled` |
| Plus circle / icon | `disabled` / `white` | `disabled` / `white` |
| `.icon` / `.number` / collapsed background | `disabled` | `disabled` |
| `.icon` / `.number` / collapsed icon or number | `white` | `white` |
| Border (`.icon`, `.number`) | none | none |

With `.collapsible` and `.white`, the border follows the icon color, so it is white by default when disabled, or `disabledIcon` when set.

`isPlusDisabled` alone only changes the plus button to the `disabled` circle with a white icon. The `disabled...` fields don't apply to it.

### Size

| What you set | `.stepper` / `.collapsible` | `.icon` / `.number` |
|---|---|---|
| Nothing | `90 x 32` | `32 x 32` |
| `height` only | Width is `height x 90 / 32` | Square, `height x height` |
| `width` only | Height is `width x 32 / 90` | Square, `width x width` |
| Both | Both values. Width is never less than height | Both values |

The collapsed `.collapsible` button is a square as tall as the stepper.

### Layout

These are the sizes at the default height of `32`. They scale with the height (for `.icon` and `.number`, with the shorter side).

| Element | Size |
|---|---|
| Plus / minus circle | `24 x 24` |
| Plus / minus icon | `16 x 16` |
| Horizontal inset | `4` |
| Quantity label | Fills the space between the buttons, `14` pt semibold |

A `fontSize` or `fontStyle` you set does not scale. A long quantity stays on one line and shrinks to as little as half its size.

### Behavior

- **Plus:** adds `quantityMultiple`, then calls `onPlus`. Does nothing when `isDisabled` or `isPlusDisabled` is `true`.
- **Minus:** does nothing at quantity `0` or when `isDisabled` is `true`. Otherwise subtracts `quantityMultiple` (clamped to a minimum of `0`), then calls `onMinus`.
- **Collapsible:** minus at quantity `1` or less collapses the stepper and calls `onCollapsibleChange(false)`. With `quantityMultiple` above `1`, going from a larger number to `0` leaves it expanded.

---

## Animation Behavior

These animations are fixed. With *Reduce Motion* on, the changes are instant.

| Phase | Trigger | Animation | Duration | Notes |
|---|---|---|---|---|
| Expand | The collapsible button opens | Ease in-out | 0.25s | The capsule widens to the left while the plus icon cross-fades into the stepper |
| Collapse | The collapsible button closes | Ease in-out | 0.25s | The number and minus hide at once, then the capsule shrinks into the plus icon |
| Quantity change | The quantity changes (iOS 17+) | Ease out | 0.25s | The digits roll |
| Press | The `.icon`, `.number`, or collapsed button is held | — | — | The button dims to 50% |

Changing the `isExpanded` binding from outside animates the same way.

---

*For further customization, wrap `EDTSButtonStepper` in your own view, or contact the UX Engineering team.*

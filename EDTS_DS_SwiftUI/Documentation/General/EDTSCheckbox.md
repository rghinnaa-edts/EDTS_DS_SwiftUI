# EDTSCheckbox

`EDTSCheckbox` is a SwiftUI checkbox with an optional title and description, checked and indeterminate types, and customizable active and inactive styling.

## Features

- **Two checkbox types:**
  - `checked`
  - `indeterminated`
- **Two states:** `default` and `disabled`.
- **Title and description:** both are optional text.
- **Custom icons:** optionally replace the default check or minus icon.
- **Active and inactive styling:** set how the checkbox looks in each case.
- **Configurable borders and padding:** adjust them to fit your layout.
- **Tap handling:** respond to taps through `onTapCheckbox`.

---

## Preview

| Feature / Variation | Preview |
| ------------------- | ------- |
| **Default — Inactive (Checked)** | ![Checkbox Default Inactive Checked](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077901/checkbox_active_uncheck_ur62qy.gif) |
| **Default — Active (Checked)** | ![Checkbox Default Active Checked](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077899/checkbox_active_checked_arwqrs.png) |
| **Default — Active (Indeterminate)** | ![Checkbox Default Active Indeterminate](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077900/checkbox_active_indeterminated_osnuut.png) |
| **Disabled — Inactive** | ![Checkbox Disabled Inactive](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077898/checkbox_disabled_uncheck_qimqjb.png) |
| **Disabled — Active (Checked)** | ![Checkbox Disabled Active](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077903/checkbox_disabled_checked_qyyuch.png) |
| **Disabled — Active (Indeterminate)** | ![Checkbox Disabled Active](https://res.cloudinary.com/dacnnk5j4/image/upload/w_300,c_scale,q_auto,f_auto/v1781077902/checkbox_disabled_indeterminated_ywcvbt.png) |

---

## Installation

Add to your `Podfile`:

```ruby
pod 'EDTS_DS_SwiftUI/Checkbox'
```

Then import it wherever you use the component:

```swift
import EDTS_DS_SwiftUI
```

This relies on the design token types already available in the pod (`EDTSColor`, `EDTSFont`) and the checkbox icon assets (`ic_check` and `ic_minus`) when no custom icon is supplied.

---

## Basic Usage

### 1. Basic Checkbox

```swift
struct ExampleView: View {
    @State private var isChecked = false

    var body: some View {
        EDTSCheckbox(
            title: "Title checkboxes",
            desc: "Body text goes here",
            isActive: isChecked,
            onTapCheckbox: { isChecked.toggle() }
        )
    }
}
```

### 2. Checked Checkbox

```swift
EDTSCheckbox(
    title: "Checked",
    desc: "Body text goes here",
    isActive: true,
    onTapCheckbox: {
        print("Checkbox tapped")
    }
)
```

### 3. Indeterminate Checkbox

```swift
EDTSCheckbox(
    checkboxType: .indeterminated,
    title: "Indeterminate",
    desc: "Body text goes here",
    isActive: true,
    onTapCheckbox: {
        print("Checkbox tapped")
    }
)
```

The `checkboxType` controls the icon shown inside the checkbox: `.checked` uses `ic_check`, while `.indeterminated` uses `ic_minus`, unless a custom `icon` is provided.

### 4. Disabled Checkbox

```swift
EDTSCheckbox(
    checkboxState: .disabled,
    title: "Disabled checked",
    desc: "Body text goes here",
    isActive: true
)
```

When `checkboxState` is `.disabled`, the press gesture does not invoke `onTapCheckbox`.

### 5. Custom Icon

```swift
EDTSCheckbox(
    title: "Custom icon",
    desc: "Body text goes here",
    icon: Image(systemName: "checkmark"),
    isActive: true
)
```

When `icon` is provided, it takes precedence over the icon resolved from `checkboxType`.

### 6. Attributed Title and Description

```swift
var titleAttributed: AttributedString {
    var str = AttributedString("Terms & Conditions")
    str.underlineStyle = .single
    return str
}

var descAttributed: AttributedString {
    var str = AttributedString("Additional information")
    str.foregroundColor = .gray
    return str
}

EDTSCheckbox(
    title: nil,
    titleAttributed: titleAttributed,
    desc: nil,
    descAttributed: descAttributed
)
```

When `titleAttributed` is non-`nil`, it takes precedence and `title` is forced to `nil` internally. The same behavior applies to `descAttributed` and `desc`.

---

## Enums

```swift
public enum EDTSCheckboxState: String {
    case `default` = "default"
    case disabled = "disabled"
}

public enum EDTSCheckboxType: String {
    case checked = "checked"
    case indeterminated = "indeterminated"
}
```

`EDTSCheckboxState` controls whether the checkbox is interactive or disabled.

`EDTSCheckboxType` controls the checkbox icon used by default:
- `.checked` → `ic_check`
- `.indeterminated` → `ic_minus`

---

## Properties Reference

### General

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `checkboxState` | `EDTSCheckboxState` | `.default` | Checkbox interaction state: `.default` or `.disabled` |
| `checkboxType` | `EDTSCheckboxType` | `.checked` | Checkbox icon type: `.checked` or `.indeterminated` |
| `isActive` | `Bool` | `false` | Controls whether the checkbox uses active or inactive colors |
| `onTapCheckbox` | `(() -> Void)?` | `nil` | Closure invoked when an enabled checkbox receives a completed tap |

### Title

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `title` | `String?` | `"Title Here"` | Plain text title; ignored if `titleAttributed` is set |
| `titleAttributed` | `AttributedString?` | `nil` | Rich text title; takes precedence over `title` |
| `titleColorActive` | `Color?` | theme default | Title color when `isActive == true` |
| `titleColorInactive` | `Color?` | theme default | Title color when `isActive == false` |

### Description

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `desc` | `String?` | `"Body text"` | Plain text description; ignored if `descAttributed` is set |
| `descAttributed` | `AttributedString?` | `nil` | Rich text description; takes precedence over `desc` |
| `descColorActive` | `Color?` | theme default | Description color when `isActive == true` |
| `descColorInactive` | `Color?` | theme default | Description color when `isActive == false` |

### Font

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `titleFontStyle` | `Font?` | `nil` | Explicit SwiftUI `Font` override for the title; takes precedence over `titleFontName`/`titleFontSize`/`titleFontWeight` and the theme default |
| `titleFontName` | `String` | `""` | Custom title font family name |
| `titleFontSize` | `Double` | `0` | Custom title font size |
| `titleFontWeight` | `String?` | `nil` | Custom title font weight keyword, applied via `setupFontWeight(from:)` |
| `descFontStyle` | `Font?` | `nil` | Explicit SwiftUI `Font` override for the description; takes precedence over `descFontName`/`descFontSize`/`descFontWeight` and the theme default |
| `descFontName` | `String` | `""` | Custom description font family name |
| `descFontSize` | `Double` | `0` | Custom description font size |
| `descFontWeight` | `String?` | `nil` | Custom description font weight keyword, applied via `setupFontWeight(from:)` — same `descFontName`-ignores-weight and weight-alone-activates-custom-font caveats as `titleFontWeight` above |

When no custom title font is supplied, the title uses `EDTSFont.Poinku.B2.Medium` for `poinku` or `EDTSFont.Klik.B2.Medium` for `klikIDM`.

When no custom description font is supplied, the description uses `EDTSFont.Poinku.B3.Light` for `poinku` or `EDTSFont.Klik.B3.Regular` for `klikIDM`.
### Icon

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `icon` | `Image?` | `nil` | Custom icon rendered inside the checkbox |
| `iconTintColorActive` | `Color?` | theme default | Icon tint when `isActive == true` |
| `iconTintColorInactive` | `Color?` | theme default | Icon tint when `isActive == false` |
| `iconSize` | `Double` | `16` | Width/height of the icon glyph |
| `iconPadding` | `Double` | `2` | Padding between the icon glyph and the edge of the checkbox box (used to derive `boxSize` when `boxSize` is left unset) |

The default icon resolution is:
- `.checked` → `Image("ic_check")`
- `.indeterminated` → `Image("ic_minus")`

The icon is rendered as a template image and resized to `iconSize × iconSize` (default `16pt × 16pt`).

### Box

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `boxBgColorActive` | `Color?` | theme default | Checkbox box background when `isActive == true` |
| `boxBgColorInactive` | `Color?` | theme default | Checkbox box background when `isActive == false` |
| `boxCornerRadius` | `Double?` | `nil` → resolves to `4` | Corner radius of the checkbox box |
| `boxSize` | `Double?` | `nil` → resolves to `iconSize + (iconPadding * 2)` (default `20`) | Width/height of the checkbox box |

### Layout

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `spacing` | `Double?` | `nil` → resolves to `8` | Spacing between the checkbox box and the title/description content |
| `textSpacing` | `Double?` | `nil` → resolves to `4` | Vertical spacing between title and description |
| `paddingTop` | `Double` | `0` | Top content padding |
| `paddingBottom` | `Double` | `0` | Bottom content padding |
| `paddingLeading` | `Double?` | `nil` → resolves to `2` | Leading content padding |
| `paddingTrailing` | `Double` | `0` | Trailing content padding |

### Border

| Property Name | Type | Default | Description |
| -------------- | ---- | ------- | ----------- |
| `borderWidth` | `Double?` | `nil` → resolves to `1` | Checkbox border width |
| `borderColorActive` | `Color?` | theme default | Border color when `isActive == true` |
| `borderColorInactive` | `Color?` | theme default | Border color when `isActive == false` |

---

## Theme Defaults

### Default State — Inactive / Active

| Token | klikIDM inactive | klikIDM active | poinku inactive | poinku active |
| ----- | ---------------- | -------------- | -------------- | ------------- |
| Title | `EDTSColor.grey60` | `EDTSColor.grey60` | `EDTSColor.grey70` | `EDTSColor.grey70` |
| Description | `EDTSColor.grey50` | `EDTSColor.grey50` | `EDTSColor.grey60` | `EDTSColor.grey60` |
| Box background | `EDTSColor.white` | `EDTSColor.blue50` | `EDTSColor.white` | `EDTSColor.blue30` |
| Icon tint | `EDTSColor.white` | `EDTSColor.white` | `EDTSColor.white` | `EDTSColor.white` |
| Border | `EDTSColor.grey30` | `EDTSColor.blue50` | `EDTSColor.grey30` | `EDTSColor.blue30` |

### Disabled State — Inactive / Active

| Token | klikIDM inactive | klikIDM active | poinku inactive | poinku active |
| ----- | ---------------- | -------------- | -------------- | ------------- |
| Title | `EDTSColor.grey40` | `EDTSColor.grey40` | `EDTSColor.grey50` | `EDTSColor.grey50` |
| Description | `EDTSColor.grey30` | `EDTSColor.grey30` | `EDTSColor.grey30` | `EDTSColor.grey30` |
| Box background | `EDTSColor.grey20` | `EDTSColor.grey20` | `EDTSColor.grey20` | `EDTSColor.grey20` |
| Icon tint | `EDTSColor.grey20` | `EDTSColor.grey40` | `EDTSColor.grey20` | `EDTSColor.grey30` |
| Border | `EDTSColor.grey30` | `EDTSColor.grey30` | `EDTSColor.grey30` | `EDTSColor.grey30` |

---

## Animation

| Aspect | Value |
| ------ | ----- |
| Ripple | `.circularRippleEffect(size: resolvedIconContainerSize * 1.8, color: EDTSColor.black.opacity(0.12))` on the checkbox box, manually driven by a `$isRipplePressed` binding toggled from the press gesture (not the modifier's own built-in tap handling). With default sizing (`iconSize: 16`, `iconPadding: 2` → `resolvedIconContainerSize: 20`) this evaluates to `36pt`, but it scales if `boxSize`/`iconSize`/`iconPadding` are customized |
| Active-state animation | `.easeInOut(duration: 0.25)` when `isActive` changes — applied only to the icon box (background, border); title and description color changes are not animated |

---

*For further customization, you can ask UX Engineer or wrap `EDTSCheckbox` in a custom `View` to compose additional behavior as required.*

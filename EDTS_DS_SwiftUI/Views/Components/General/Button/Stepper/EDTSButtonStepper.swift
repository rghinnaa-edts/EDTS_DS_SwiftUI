//
//  EDTSButtonStepper.swift
//  EDTS_DS_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 01/12/26.
//

import SwiftUI

// MARK: - Public Enum

public enum StepperVariant: String {
    case blue
    case white
}

public enum StepperType: String {
    case stepper
    case icon
    case number
    case collapsible
}

public struct EDTSButtonStepperColors {
    public var textQuantity: Color?
    public var background: Color?
    public var minus: Color?
    public var minusBackground: Color?
    public var plus: Color?
    public var plusBackground: Color?
    public var icon: Color?
    public var iconBackground: Color?
    public var number: Color?
    public var numberBackground: Color?
    public var border: Color?
    public var borderWidth: Double?
    public var cornerRadius: Double?
    public var disabledIcon: Color?
    public var disabledText: Color?
    public var disabledBackground: Color?

    public init(
        textQuantity: Color? = nil,
        background: Color? = nil,
        minus: Color? = nil,
        minusBackground: Color? = nil,
        plus: Color? = nil,
        plusBackground: Color? = nil,
        icon: Color? = nil,
        iconBackground: Color? = nil,
        number: Color? = nil,
        numberBackground: Color? = nil,
        border: Color? = nil,
        borderWidth: Double? = nil,
        cornerRadius: Double? = nil,
        disabledIcon: Color? = nil,
        disabledText: Color? = nil,
        disabledBackground: Color? = nil
    ) {
        self.textQuantity = textQuantity
        self.background = background
        self.minus = minus
        self.minusBackground = minusBackground
        self.plus = plus
        self.plusBackground = plusBackground
        self.icon = icon
        self.iconBackground = iconBackground
        self.number = number
        self.numberBackground = numberBackground
        self.border = border
        self.borderWidth = borderWidth
        self.cornerRadius = cornerRadius
        self.disabledIcon = disabledIcon
        self.disabledText = disabledText
        self.disabledBackground = disabledBackground
    }
}

// MARK: - Button style

// Dims only while pressed, so disabled colors are shown exactly as set.
private struct StepperPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

// MARK: - View

public struct EDTSButtonStepper: View {

    private enum Metrics {
        static let height: Double = 32
        static let stepperWidth: Double = 90
        static let buttonSize: Double = 24
        static let iconSize: Double = 16
        static let inset: Double = 4
        static let fontSize: Double = 14
    }

    @Binding private var quantity: Int
    
    private let colors: EDTSButtonStepperColors
    private let variant: StepperVariant
    private let type: StepperType
    private let quantityMultiple: Int
    private let isDisabled: Bool
    private let isPlusDisabled: Bool

    private let fontStyle: Font?
    private let fontName: String?
    private let fontWeight: FontWeight?
    private let fontSize: Double?
    private let minusIcon: Image?
    private let plusIcon: Image?
    private let customWidth: Double?
    private let customHeight: Double?

    private let externalExpanded: Binding<Bool>?
    private let onMinus: ((Int) -> Void)?
    private let onPlus: ((Int) -> Void)?
    private let onCollapsibleChange: ((Bool) -> Void)?
    private let onSingleTap: (() -> Void)?

    @State private var internalExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // MARK: - Size

    private var stepperHeight: Double {
        customHeight
            ?? customWidth.map { $0 * Metrics.height / Metrics.stepperWidth }
            ?? Metrics.height
    }

    private var stepperWidth: Double {
        let width = customWidth ?? stepperHeight * Metrics.stepperWidth / Metrics.height
        return max(width, stepperHeight)
    }

    private var singleWidth: Double { customWidth ?? customHeight ?? Metrics.height }
    private var singleHeight: Double { customHeight ?? customWidth ?? Metrics.height }

    private var scale: Double {
        (isSingleType ? min(singleWidth, singleHeight) : stepperHeight) / Metrics.height
    }

    private var buttonSize: Double { Metrics.buttonSize * scale }
    private var iconSize: Double { Metrics.iconSize * scale }
    private var inset: Double { Metrics.inset * scale }

    // MARK: - Font & icons

    private var resolvedFont: Font {
        if let fontStyle { return fontStyle }

        let size = fontSize ?? Metrics.fontSize * scale
        let weight = fontWeight.map { setupFontWeight(from: $0.rawValue) }

        guard let fontName else {
            return .system(size: size, weight: weight ?? .semibold)
        }
        let custom = Font.custom(fontName, size: size)
        guard let weight else { return custom }
        return custom.weight(weight)
    }

    private var resolvedMinusIcon: Image { minusIcon ?? Image("ic_minus", bundle: .edtsDS) }
    private var resolvedPlusIcon: Image { plusIcon ?? Image("ic_plus", bundle: .edtsDS) }
    
    // MARK: - Colors

    private var isBlue: Bool { variant == .blue }

    private var quantityTextColor: Color {
        if isDisabled { return colors.disabledText ?? (isBlue ? EDTSColor.white : EDTSColor.grey30) }
        if let custom = colors.textQuantity { return custom }
        return isBlue ? EDTSColor.white : EDTSColor.grey70
    }

    private var backgroundColor: Color {
        if isDisabled { return colors.disabledBackground ?? (isBlue ? EDTSColor.disabled : EDTSColor.white) }
        if let custom = colors.background { return custom }
        return isBlue ? EDTSColor.blue50 : EDTSColor.white
    }

    private var minusBackgroundColor: Color {
        if isDisabled { return colors.disabledBackground ?? (isBlue ? EDTSColor.disabled : EDTSColor.white) }
        if let custom = colors.minusBackground { return custom }
        return isBlue ? EDTSColor.blue50 : EDTSColor.white
    }

    private var minusColor: Color {
        if isDisabled { return colors.disabledIcon ?? (isBlue ? EDTSColor.white : EDTSColor.disabled) }
        if let custom = colors.minus { return custom }
        if quantity == 0 { return EDTSColor.disabled }
        return isBlue ? EDTSColor.white : EDTSColor.grey60
    }

    private var plusBackgroundColor: Color {
        if isDisabled { return colors.disabledBackground ?? EDTSColor.disabled }
        if isPlusDisabled { return EDTSColor.disabled }
        if let custom = colors.plusBackground { return custom }
        return isBlue ? EDTSColor.white : EDTSColor.blue50
    }

    private var plusColor: Color {
        if isDisabled { return colors.disabledIcon ?? EDTSColor.white }
        if isPlusDisabled { return EDTSColor.white }
        if let custom = colors.plus { return custom }
        return isBlue ? EDTSColor.blue50 : EDTSColor.white
    }

    private var iconColor: Color {
        if isDisabled { return colors.disabledIcon ?? EDTSColor.white }
        if let custom = colors.icon { return custom }
        return isBlue ? EDTSColor.white : EDTSColor.blue50
    }

    private var numberColor: Color {
        if isDisabled { return colors.disabledText ?? EDTSColor.white }
        if let custom = colors.number { return custom }
        return isBlue ? EDTSColor.white : EDTSColor.blue50
    }

    private var singleBackgroundColor: Color {
        if isDisabled { return colors.disabledBackground ?? EDTSColor.disabled }
        let custom = (type == .number) ? colors.numberBackground : colors.iconBackground
        if let custom { return custom }
        return isBlue ? EDTSColor.blue50 : EDTSColor.white
    }
    
    // MARK: - Shape & border

    private var containerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: colors.cornerRadius ?? (isSingleType ? singleHeight : stepperHeight) / 2,
                         style: .continuous)
    }

    private var containerBorder: some View {
        containerShape.strokeBorder(borderColor, lineWidth: borderWidth)
    }

    private var isSingleType: Bool { type == .icon || type == .number }

    private var borderWidth: Double {
        if isDisabled {
            return isSingleType ? 0 : (colors.borderWidth ?? defaultBorderWidth)
        }
        return colors.borderWidth ?? defaultBorderWidth
    }

    private var defaultBorderWidth: Double { variant == .blue ? 0 : 1 }

    private var borderColor: Color {
        if let custom = colors.border { return custom }
        if type == .collapsible && variant == .white { return iconColor }
        if isSingleType { return EDTSColor.blue50 }
        return variant == .blue ? EDTSColor.blue50 : EDTSColor.grey30
    }
    
    private var isExpanded: Bool {
        externalExpanded?.wrappedValue ?? internalExpanded
    }

    private var hidesQuantity: Bool { type == .collapsible && !isExpanded }

    private var quantityFade: Animation? {
        isExpanded && !reduceMotion ? .easeInOut(duration: 0.25) : nil
    }
    
    // MARK: - Body

    public init(
        quantity: Binding<Int>,
        variant: StepperVariant = .blue,
        type: StepperType = .stepper,
        quantityMultiple: Int = 1,
        isDisabled: Bool = false,
        isPlusDisabled: Bool = false,
        colors: EDTSButtonStepperColors = .init(),
        fontStyle: Font? = nil,
        fontName: String? = nil,
        fontWeight: FontWeight? = nil,
        fontSize: Double? = nil,
        minusIcon: Image? = nil,
        plusIcon: Image? = nil,
        width: Double? = nil,
        height: Double? = nil,
        isExpanded: Binding<Bool>? = nil,
        onMinus: ((Int) -> Void)? = nil,
        onPlus: ((Int) -> Void)? = nil,
        onCollapsibleChange: ((Bool) -> Void)? = nil,
        onSingleTap: (() -> Void)? = nil
    ) {
        self._quantity = quantity
        self.variant = variant
        self.type = type
        self.quantityMultiple = max(1, quantityMultiple)
        self.isDisabled = isDisabled
        self.isPlusDisabled = isPlusDisabled
        self.colors = colors
        self.fontStyle = fontStyle
        self.fontName = fontName
        self.fontWeight = fontWeight
        self.fontSize = fontSize
        self.minusIcon = minusIcon
        self.plusIcon = plusIcon
        self.customWidth = width
        self.customHeight = height
        self.externalExpanded = isExpanded
        self.onMinus = onMinus
        self.onPlus = onPlus
        self.onCollapsibleChange = onCollapsibleChange
        self.onSingleTap = onSingleTap
    }

    public var body: some View {
        switch type {
        case .stepper:
            stepperBody
        case .icon, .number:
            singleBody
        case .collapsible:
            collapsibleBody
        }
    }

    // MARK: - Layouts

    private var stepperBody: some View {
        stepperContent
            .frame(width: stepperWidth, height: stepperHeight)
            .background(containerShape.fill(backgroundColor))
            .overlay(containerBorder)
    }

    private var singleBody: some View {
        Button {
            onSingleTap?()
        } label: {
            singleContent
                .frame(width: singleWidth, height: singleHeight)
                .background(containerShape.fill(singleBackgroundColor))
                .overlay(containerBorder)
        }
        .buttonStyle(StepperPressStyle())
        .disabled(isDisabled)
    }

    private var collapsibleBody: some View {
        ZStack(alignment: .trailing) {
            stepperContent
                .frame(width: stepperWidth, height: stepperHeight)
                .opacity(isExpanded ? 1 : 0)
                .allowsHitTesting(isExpanded)
                .accessibilityHidden(!isExpanded)

            Button(action: expandTapped) {
                iconImage
                    .frame(width: stepperHeight, height: stepperHeight)
                    .contentShape(Rectangle())
            }
            .buttonStyle(StepperPressStyle())
            .disabled(isDisabled)
            .opacity(isExpanded ? 0 : 1)
            .allowsHitTesting(!isExpanded)
            .accessibilityHidden(isExpanded)
        }
        .frame(width: isExpanded ? stepperWidth : stepperHeight,
               height: stepperHeight,
               alignment: .trailing)
        .background(containerShape.fill(isExpanded ? backgroundColor : singleBackgroundColor))
        .clipShape(containerShape)
        .overlay(containerBorder)
        .frame(width: stepperWidth, height: stepperHeight, alignment: .trailing)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: isExpanded)
    }
    
    // MARK: - Content

    private var stepperContent: some View {
        HStack(spacing: 0) {
            minusButton
                .opacity(hidesQuantity ? 0 : 1)
                .animation(quantityFade, value: isExpanded)

            Text("\(quantity)")
                .font(resolvedFont)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundColor(quantityTextColor)
                .frame(maxWidth: .infinity)
                .modifier(RollingNumber(value: quantity, reduceMotion: reduceMotion))
                .accessibilityLabel("Quantity")
                .accessibilityValue("\(quantity)")
                .opacity(hidesQuantity ? 0 : 1)
                .animation(quantityFade, value: isExpanded)

            plusButton
        }
        .padding(.horizontal, inset)
    }

    @ViewBuilder
    private var singleContent: some View {
        if type == .number {
            Text("\(quantity)")
                .font(resolvedFont)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundColor(numberColor)
                .modifier(RollingNumber(value: quantity, reduceMotion: reduceMotion))
        } else {
            iconImage
        }
    }

    private var iconImage: some View {
        resolvedPlusIcon
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: iconSize, height: iconSize)
            .foregroundColor(iconColor)
    }

    private var minusButton: some View {
        Button(action: minusTapped) {
            resolvedMinusIcon
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .foregroundColor(minusColor)
                .frame(width: buttonSize, height: buttonSize)
                .background(Circle().fill(minusBackgroundColor))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!isDisabled)
        .accessibilityLabel("Decrease quantity")
    }

    private var plusButton: some View {
        Button(action: plusTapped) {
            ZStack {
                Circle()
                    .fill(plusBackgroundColor)
                    .zIndex(0)

                resolvedPlusIcon
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundColor(plusColor)
                    .zIndex(1)
            }
            .frame(width: buttonSize, height: buttonSize)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!(isDisabled || isPlusDisabled))
        .accessibilityLabel("Increase quantity")
    }

    // MARK: - Actions

    private func setExpanded(_ value: Bool) {
        guard value != isExpanded else { return }
        let change = {
            if let externalExpanded {
                externalExpanded.wrappedValue = value
            } else {
                internalExpanded = value
            }
        }
        if reduceMotion {
            change()
        } else {
            withAnimation(.easeInOut(duration: 0.25), change)
        }
    }

    private func expandTapped() {
        guard type == .collapsible, !isExpanded else { return }
        if quantity == 0 { quantity = 1 }
        setExpanded(true)
        onCollapsibleChange?(true)
    }

    private func minusTapped() {
        guard !isDisabled, quantity > 0 else { return }
        let previous = quantity
        quantity = max(0, quantity - quantityMultiple)
        onMinus?(quantity)

        if type == .collapsible && previous <= 1 {
            setExpanded(false)
            onCollapsibleChange?(false)
        }
    }

    private func plusTapped() {
        guard !isDisabled, !isPlusDisabled else { return }
        quantity += quantityMultiple
        onPlus?(quantity)
    }
}

// MARK: - Animation

private struct RollingNumber: ViewModifier {
    let value: Int
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *), !reduceMotion {
            content
                .contentTransition(.numericText(value: Double(value)))
                .animation(.easeOut(duration: 0.25), value: value)
        } else {
            content
        }
    }
}

// MARK: - Preview

#Preview("Stepper variants") {
    struct Demo: View {
        @State private var a = 0
        @State private var b = 3
        @State private var c = 2
        @State private var d = 0
        @State private var e = 5
        @State private var expanded = false

        var body: some View {
            VStack(alignment: .trailing, spacing: 16) {
                EDTSButtonStepper(quantity: $a, variant: .blue)
                EDTSButtonStepper(quantity: $b, variant: .white)
                EDTSButtonStepper(quantity: $c, variant: .blue, isPlusDisabled: true)
                EDTSButtonStepper(quantity: $d, variant: .blue, type: .collapsible, isExpanded: $expanded)
                EDTSButtonStepper(quantity: $d, variant: .white, type: .collapsible)
                HStack {
                    EDTSButtonStepper(quantity: $e, variant: .blue, type: .icon)
                    EDTSButtonStepper(quantity: $e, variant: .white, type: .number)
                }
                EDTSButtonStepper(quantity: $e, isDisabled: true)
                EDTSButtonStepper(quantity: $a, height: 48)
                EDTSButtonStepper(quantity: $b,
                                  fontSize: 16,
                                  minusIcon: Image(systemName: "trash"),
                                  plusIcon: Image(systemName: "plus"),
                                  width: 140)
            }
            .padding()
        }
    }
    return Demo()
}

#Preview("Stepper disabled colors") {
    struct Demo: View {
        @State private var quantity = 2

        private let colors = EDTSButtonStepperColors(
            disabledIcon: EDTSColor.grey60,
            disabledText: EDTSColor.grey60,
            disabledBackground: EDTSColor.grey30
        )

        var body: some View {
            VStack(alignment: .trailing, spacing: 16) {
                EDTSButtonStepper(quantity: $quantity, isDisabled: true, colors: colors)
                EDTSButtonStepper(quantity: $quantity, variant: .white, isDisabled: true, colors: colors)
                EDTSButtonStepper(quantity: $quantity, type: .collapsible, isDisabled: true, colors: colors)
                HStack {
                    EDTSButtonStepper(quantity: $quantity, type: .icon, isDisabled: true, colors: colors)
                    EDTSButtonStepper(quantity: $quantity, type: .number, isDisabled: true, colors: colors)
                }
            }
            .padding()
        }
    }
    return Demo()
}

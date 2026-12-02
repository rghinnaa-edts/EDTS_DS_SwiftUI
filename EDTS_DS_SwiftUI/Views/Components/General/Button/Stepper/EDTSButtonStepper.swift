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
    public var borderWidth: CGFloat?
    public var cornerRadius: CGFloat?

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
        borderWidth: CGFloat? = nil,
        cornerRadius: CGFloat? = nil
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
    }
}

// MARK: - Palette

private enum Palette {
    static let white = EDTSColor.white
    static let blue50 = EDTSColor.blue50
    static let grey30 = EDTSColor.grey30
    static let grey60 = EDTSColor.grey60
    static let grey70 = EDTSColor.grey70
    static let disabled = EDTSColor.disabled
}

// MARK: - View

public struct EDTSButtonStepper: View {

    private enum Metrics {
        static let height: CGFloat = 32
        static let stepperWidth: CGFloat = 90
        static let buttonSize: CGFloat = 24
        static let iconSize: CGFloat = 16
        static let inset: CGFloat = 4
    }

    @Binding private var quantity: Int

    private let variant: StepperVariant
    private let type: StepperType
    private let quantityMultiple: Int
    private let isDisabled: Bool
    private let isPlusDisabled: Bool
    private let colors: EDTSButtonStepperColors

    private let externalExpanded: Binding<Bool>?
    private let onMinus: ((Int) -> Void)?
    private let onPlus: ((Int) -> Void)?
    private let onCollapsibleChange: ((Bool) -> Void)?
    private let onSingleTap: (() -> Void)?

    @State private var internalExpanded = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        quantity: Binding<Int>,
        variant: StepperVariant = .blue,
        type: StepperType = .stepper,
        quantityMultiple: Int = 1,
        isDisabled: Bool = false,
        isPlusDisabled: Bool = false,
        colors: EDTSButtonStepperColors = .init(),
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
            .frame(width: Metrics.stepperWidth, height: Metrics.height)
            .background(containerShape.fill(backgroundColor))
            .overlay(containerBorder)
    }

    private var singleBody: some View {
        Button {
            onSingleTap?()
        } label: {
            singleContent
                .frame(width: Metrics.height, height: Metrics.height)
                .background(containerShape.fill(singleBackgroundColor))
                .overlay(containerBorder)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }

    private var collapsibleBody: some View {
        ZStack(alignment: .trailing) {
            containerShape
                .fill(isExpanded ? backgroundColor : singleBackgroundColor)
                .overlay(containerBorder)
                .frame(width: isExpanded ? Metrics.stepperWidth : Metrics.height,
                       height: Metrics.height)

            if isExpanded {
                stepperContent
                    .frame(width: Metrics.stepperWidth, height: Metrics.height)
                    .transition(.opacity)
            } else {
                Button(action: expandTapped) {
                    iconImage
                        .frame(width: Metrics.height, height: Metrics.height)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                .transition(.opacity)
            }
        }
        .frame(width: Metrics.stepperWidth, height: Metrics.height, alignment: .trailing)
    }

    // MARK: - Content

    private var stepperContent: some View {
        HStack(spacing: 0) {
            minusButton

            Text("\(quantity)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(quantityTextColor)
                .frame(maxWidth: .infinity)
                .modifier(RollingNumber(value: quantity, reduceMotion: reduceMotion))
                .accessibilityLabel("Quantity")
                .accessibilityValue("\(quantity)")

            plusButton
        }
        .padding(.horizontal, Metrics.inset)
    }

    @ViewBuilder
    private var singleContent: some View {
        if type == .number {
            Text("\(quantity)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(numberColor)
                .modifier(RollingNumber(value: quantity, reduceMotion: reduceMotion))
        } else {
            iconImage
        }
    }

    private var iconImage: some View {
        Image("ic_plus", bundle: .edtsDS)
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: Metrics.iconSize, height: Metrics.iconSize)
            .foregroundColor(iconColor)
    }

    private var minusButton: some View {
        Button(action: minusTapped) {
            Image("ic_minus", bundle: .edtsDS)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: Metrics.iconSize, height: Metrics.iconSize)
                .foregroundColor(minusColor)
                .frame(width: Metrics.buttonSize, height: Metrics.buttonSize)
                .background(Circle().fill(minusBackgroundColor))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Decrease quantity")
    }

    private var plusButton: some View {
        Button(action: plusTapped) {
            ZStack {
                Circle()
                    .fill(plusBackgroundColor)
                    .zIndex(0)

                Image("ic_plus", bundle: .edtsDS)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Metrics.iconSize, height: Metrics.iconSize)
                    .foregroundColor(plusColor)
                    .zIndex(1)
            }
            .frame(width: Metrics.buttonSize, height: Metrics.buttonSize)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(!(isDisabled || isPlusDisabled))
        .accessibilityLabel("Increase quantity")
    }

    // MARK: - Shape & border

    private var containerShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: colors.cornerRadius ?? Metrics.height / 2,
                         style: .continuous)
    }

    private var containerBorder: some View {
        containerShape.strokeBorder(borderColor, lineWidth: borderWidth)
    }

    private var isSingleType: Bool { type == .icon || type == .number }

    private var borderWidth: CGFloat {
        if isDisabled {
            return isSingleType ? 0 : (colors.borderWidth ?? defaultBorderWidth)
        }
        return colors.borderWidth ?? defaultBorderWidth
    }

    private var defaultBorderWidth: CGFloat { variant == .blue ? 0 : 1 }

    private var borderColor: Color {
        if let custom = colors.border { return custom }
        if type == .collapsible && variant == .white { return iconColor }
        if isSingleType { return Palette.blue50 }
        return variant == .blue ? Palette.blue50 : Palette.grey30
    }

    // MARK: - Colors

    private var isBlue: Bool { variant == .blue }

    private var quantityTextColor: Color {
        if isDisabled { return isBlue ? Palette.white : Palette.grey30 }
        if let custom = colors.textQuantity { return custom }
        return isBlue ? Palette.white : Palette.grey70
    }

    private var backgroundColor: Color {
        if isDisabled { return isBlue ? Palette.disabled : Palette.white }
        if let custom = colors.background { return custom }
        return isBlue ? Palette.blue50 : Palette.white
    }

    private var minusBackgroundColor: Color {
        if isDisabled { return isBlue ? Palette.disabled : Palette.white }
        if let custom = colors.minusBackground { return custom }
        return isBlue ? Palette.blue50 : Palette.white
    }

    private var minusColor: Color {
        if isDisabled { return isBlue ? Palette.white : Palette.disabled }
        if let custom = colors.minus { return custom }
        if quantity == 0 { return Palette.disabled }
        return isBlue ? Palette.white : Palette.grey60
    }

    private var plusBackgroundColor: Color {
        if isDisabled || isPlusDisabled { return Palette.disabled }
        if let custom = colors.plusBackground { return custom }
        return isBlue ? Palette.white : Palette.blue50
    }

    private var plusColor: Color {
        if isDisabled || isPlusDisabled { return Palette.white }
        if let custom = colors.plus { return custom }
        return isBlue ? Palette.blue50 : Palette.white
    }

    private var iconColor: Color {
        if isDisabled { return Palette.white }
        if let custom = colors.icon { return custom }
        return isBlue ? Palette.white : Palette.blue50
    }

    private var numberColor: Color {
        if isDisabled { return Palette.white }
        if let custom = colors.number { return custom }
        return isBlue ? Palette.white : Palette.blue50
    }

    private var singleBackgroundColor: Color {
        if isDisabled { return Palette.disabled }
        let custom = (type == .number) ? colors.numberBackground : colors.iconBackground
        if let custom { return custom }
        return isBlue ? Palette.blue50 : Palette.white
    }

    // MARK: - Actions

    private var isExpanded: Bool {
        externalExpanded?.wrappedValue ?? internalExpanded
    }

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
        guard quantity > 0 else { return }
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
            }
            .padding()
        }
    }
    return Demo()
}

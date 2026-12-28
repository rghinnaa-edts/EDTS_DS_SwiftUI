//
//  EDTSSearchField.swift
//  EDTS_DS_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 17/11/26.
//

import SwiftUI

// MARK: - Placeholder animation

public nonisolated enum EDTSPlaceholderAnimationType: Equatable, Sendable {
    case append
    case appendPrefix
    case slideTopBottom
    case slideTopBottomPrefix
    case rollTopBottom
    case rollTopBottomPrefix
}

public nonisolated struct EDTSSearchFieldAnimation: Equatable, Sendable {
    public var type: EDTSPlaceholderAnimationType
    public var speed: TimeInterval
    public var cursorSymbol: String
    public var prefix: String

    public init(type: EDTSPlaceholderAnimationType,
                speed: TimeInterval = 0.1,
                cursorSymbol: String = "|",
                prefix: String = "") {
        self.type = type
        self.speed = speed
        self.cursorSymbol = cursorSymbol
        self.prefix = prefix
    }
}

// MARK: - Style

public struct EDTSSearchFieldStyle {
    public var textColor: Color = .primary
    public var placeholderColor: Color = Color(uiColor: .placeholderText)
    public var fontStyle: Font?
    public var fontName: String = EDTSFont.Klik.B3.Regular.fontName
    public var fontWeight: FontWeight?
    public var fontSize: Double = EDTSFont.Klik.B3.Regular.fontSize
    public var bgColor: Color = EDTSColor.white
    public var bgActiveColor: Color = Color.clear
    public var borderWidth: Double = 1
    public var borderColor: Color = EDTSColor.grey30
    public var borderActiveColor: Color = EDTSColor.blue10
    public var iconSize: Double = 24
    public var iconTintColor: Color = EDTSColor.grey60
    public var btnClearColor: Color = EDTSColor.grey40
    public var btnClearSize: Double = 20
    public var contentSpacing: Double = 8
    public var height: Double = 36
    public var cornerRadius: Double = 8
    public var paddingTop: Double = 8
    public var paddingLeading: Double = 8
    public var paddingTrailing: Double = 8
    public var paddingBottom: Double = 8

    public init() {}

    var resolvedFont: Font {
        if let fontStyle { return fontStyle }

        let custom = Font.custom(fontName, size: fontSize)
        guard let fontWeight else { return custom }
        return custom.weight(setupFontWeight(from: fontWeight.rawValue))
    }
}

// MARK: Clear button style

private struct EDTSSearchFieldNoFeedbackButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}

// MARK: - Search Field

public struct EDTSSearchField: View {

    // MARK: Variables
    
    @Binding public var text: String
    public var placeholder: String
    public var placeholderAnimation: EDTSSearchFieldAnimation?
    public var iconLeading: Image?
    public var iconTrailing: Image?
    public var style: EDTSSearchFieldStyle
    public var onIconLeadingTap: (() -> Void)?
    public var onSubmit: (() -> Void)?

    @FocusState private var isFocused: Bool
    @State private var revealedCount: Int = 0
    @State private var rollCycle: Int = 0

    public init(
        text: Binding<String>,
        placeholder: String = "Search",
        placeholderAnimation: EDTSSearchFieldAnimation? = nil,
        iconLeading: Image? = nil,
        iconTrailing: Image? = nil,
        style: EDTSSearchFieldStyle = .init(),
        onIconLeadingTap: (() -> Void)? = nil,
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.placeholderAnimation = placeholderAnimation
        self.iconLeading = iconLeading
        self.iconTrailing = iconTrailing
        self.style = style
        self.onIconLeadingTap = onIconLeadingTap
        self.onSubmit = onSubmit
    }

    // MARK: Derived state

    private var fieldState: EDTSFieldState {
        isFocused ? .focus : .default
    }

    // MARK: Body

    public var body: some View {
        HStack(spacing: style.contentSpacing) {
            iconView(iconLeading ?? Image("ic_search", bundle: .edtsDS),
                     size: style.iconSize,
                     color: style.iconTintColor,
                     action: onIconLeadingTap)

            ZStack(alignment: .leading) {
                placeholderView
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                TextField("", text: $text)
                    .font(style.resolvedFont)
                    .foregroundColor(style.textColor)
                    .focused($isFocused)
                    .submitLabel(.search)
                    .onSubmit { onSubmit?() }
                    .accessibilityLabel(accessibilityPlaceholder)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            clearButton
        }
        .padding(EdgeInsets(top: style.paddingTop,
                            leading: style.paddingLeading,
                            bottom: style.paddingBottom,
                            trailing: style.paddingTrailing))
        .frame(minHeight: style.height)
        .background(
            RoundedRectangle(cornerRadius: style.cornerRadius)
                .fill(fieldState == .focus ? style.bgActiveColor : style.bgColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: style.cornerRadius)
                .stroke(fieldState == .focus ? style.borderActiveColor : style.borderColor,
                        lineWidth: style.borderWidth)
        )
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
        .task(id: AnimationKey(placeholder: placeholder,
                               animation: placeholderAnimation,
                               isActive: text.isEmpty)) {
            await runPlaceholderAnimation()
        }
    }
    
    // MARK: Clear Button
    
    private var showsClearButton: Bool {
        isFocused && !text.isEmpty
    }

    private var clearButton: some View {
        Button(action: { text = "" }) {
            (iconTrailing ?? Image("ic_error", bundle: .edtsDS))
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: style.btnClearSize, height: style.btnClearSize)
                .foregroundColor(style.btnClearColor)
        }
        .buttonStyle(EDTSSearchFieldNoFeedbackButtonStyle())
        .scaleEffect(showsClearButton ? 1 : 0.5)
        .opacity(showsClearButton ? 1 : 0)
        .allowsHitTesting(showsClearButton)
        .accessibilityLabel("Clear text")
        .accessibilityHidden(!showsClearButton)
        .animation(.easeInOut(duration: 0.2), value: showsClearButton)
    }

    // MARK: Icons

    @ViewBuilder
    private func iconView(_ image: Image,
                          size: Double,
                          color: Color,
                          action: (() -> Void)?) -> some View {
        let icon = image
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundColor(color)

        if let action {
            Button(action: action) { icon }
                .buttonStyle(.plain)
        } else {
            icon
        }
    }

    // MARK: Placeholder

    private var accessibilityPlaceholder: String {
        guard let animation = placeholderAnimation,
              animation.type == .appendPrefix
                || animation.type == .slideTopBottomPrefix
                || animation.type == .rollTopBottomPrefix,
              !animation.prefix.isEmpty else { return placeholder }
        return animation.prefix + " " + placeholder
    }

    @ViewBuilder
    private var placeholderView: some View {
        if text.isEmpty {
            if let animation = placeholderAnimation {
                animatedPlaceholder(animation)
            } else {
                Text(placeholder)
                    .font(style.resolvedFont)
                    .foregroundColor(style.placeholderColor)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private func animatedPlaceholder(_ animation: EDTSSearchFieldAnimation) -> some View {
        switch animation.type {
        case .append:
            Text(String(placeholder.prefix(revealedCount)))
                .font(style.resolvedFont)
                .foregroundColor(style.placeholderColor)
                .lineLimit(1)

        case .appendPrefix:
            let lead = animation.prefix.isEmpty ? "" : animation.prefix + " "
            Text(lead + String(placeholder.prefix(revealedCount)) + animation.cursorSymbol)
                .font(style.resolvedFont)
                .foregroundColor(style.placeholderColor)
                .lineLimit(1)

        case .slideTopBottom:
            HStack(spacing: 0) {
                ForEach(Array(placeholder.enumerated()), id: \.offset) { index, character in
                    let isRevealed = index < revealedCount
                    Text(String(character))
                        .font(style.resolvedFont)
                        .foregroundColor(style.placeholderColor)
                        .offset(y: isRevealed ? 0 : -8)
                        .opacity(isRevealed ? 1 : 0)
                }
            }
            .lineLimit(1)
            .animation(.easeOut(duration: 0.2), value: revealedCount)

        case .slideTopBottomPrefix:
            HStack(spacing: 0) {
                if !animation.prefix.isEmpty {
                    Text(animation.prefix + " ")
                        .font(style.resolvedFont)
                        .foregroundColor(style.placeholderColor)
                }

                ForEach(Array(placeholder.enumerated()), id: \.offset) { index, character in
                    let isRevealed = index < revealedCount
                    Text(String(character))
                        .font(style.resolvedFont)
                        .foregroundColor(style.placeholderColor)
                        .offset(y: isRevealed ? 0 : -8)
                        .opacity(isRevealed ? 1 : 0)
                }
            }
            .lineLimit(1)
            .animation(.easeOut(duration: 0.2), value: revealedCount)

        case .rollTopBottom:
            rollingPlaceholder

        case .rollTopBottomPrefix:
            HStack(spacing: 0) {
                if !animation.prefix.isEmpty {
                    Text(animation.prefix + " ")
                        .font(style.resolvedFont)
                        .foregroundColor(style.placeholderColor)
                        .lineLimit(1)
                }

                rollingPlaceholder
            }
        }
    }

    private var rollingPlaceholder: some View {
        ZStack(alignment: .leading) {
            Text(placeholder)
                .font(style.resolvedFont)
                .foregroundColor(style.placeholderColor)
                .lineLimit(1)
                .id(rollCycle)
                .transition(.asymmetric(
                    insertion: .move(edge: .top).combined(with: .opacity),
                    removal: .move(edge: .bottom).combined(with: .opacity)
                ))
        }
        .clipped()
    }

    // MARK: Animation

    @MainActor
    private func runPlaceholderAnimation() async {
        guard let animation = placeholderAnimation, text.isEmpty else {
            revealedCount = placeholder.count
            return
        }

        if animation.type == .rollTopBottom || animation.type == .rollTopBottomPrefix {
            await runRollingAnimation(speed: animation.speed)
            return
        }

        let total = placeholder.count
        let stepSeconds: Double = max(animation.speed, 0.01)
        let stepNanoseconds: UInt64 = UInt64(stepSeconds * 1_000_000_000)

        while !Task.isCancelled {
            for index in 0...total {
                revealedCount = index
                try? await Task.sleep(nanoseconds: stepNanoseconds)
                if Task.isCancelled { return }
            }

            try? await Task.sleep(nanoseconds: 2_000_000_000)
        }
    }

    @MainActor
    private func runRollingAnimation(speed: TimeInterval) async {
        let duration: Double = max(speed, 0.01) * 4
        let durationNanoseconds: UInt64 = UInt64(duration * 1_000_000_000)

        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            if Task.isCancelled { return }

            withAnimation(.easeInOut(duration: duration)) {
                rollCycle += 1
            }
            try? await Task.sleep(nanoseconds: durationNanoseconds)
        }
    }

    private nonisolated struct AnimationKey: Equatable, Sendable {
        let placeholder: String
        let animation: EDTSSearchFieldAnimation?
        let isActive: Bool
    }
}

// MARK: - Preview

#if DEBUG
private struct EDTSSearchFieldPreviewHost: View {
    @State private var plain = ""
    @State private var append = ""
    @State private var prefix = ""
    @State private var slide = ""
    @State private var slidePrefix = ""
    @State private var roll = ""
    @State private var rollPrefix = ""

    var body: some View {
        VStack(spacing: 16) {
            EDTSSearchField(
                text: $plain,
                placeholder: "Cari produk",
                iconLeading: Image(systemName: "magnifyingglass"),
                iconTrailing: Image(systemName: "xmark")
            )

            EDTSSearchField(
                text: $append,
                placeholder: "Cari produk",
                placeholderAnimation: .init(type: .append)
            )

            EDTSSearchField(
                text: $prefix,
                placeholder: "promo",
                placeholderAnimation: .init(type: .appendPrefix, prefix: "Cari")
            )

            EDTSSearchField(
                text: $slide,
                placeholder: "Cari voucher",
                placeholderAnimation: .init(type: .slideTopBottom, speed: 0.08),
                onSubmit: { print("Submit", slide) }
            )

            EDTSSearchField(
                text: $slidePrefix,
                placeholder: "voucher",
                placeholderAnimation: .init(type: .slideTopBottomPrefix, speed: 0.08, prefix: "Cari")
            )

            EDTSSearchField(
                text: $roll,
                placeholder: "Cari produk",
                placeholderAnimation: .init(type: .rollTopBottom)
            )

            EDTSSearchField(
                text: $rollPrefix,
                placeholder: "promo",
                placeholderAnimation: .init(type: .rollTopBottomPrefix, prefix: "Cari")
            )
        }
        .padding()
    }
}

#Preview {
    EDTSSearchFieldPreviewHost()
}
#endif

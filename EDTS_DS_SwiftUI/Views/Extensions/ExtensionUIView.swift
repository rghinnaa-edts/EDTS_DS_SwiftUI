//
//  ExtensionView+SwiftUI.swift
//  EDTS_DS_SwiftUI
//
//  Original created by Rizka Ghinna Auliya on 10/08/26.
//

import SwiftUI

extension View {
    // MARK: - Gradient Background
    
    public func gradientBackground(
        _ gradient: [Color],
        orientation: Orientation = .horizontal,
        cornerRadius: CGFloat = 0,
        corners: UIRectCorner = .allCorners,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil
    ) -> some View {
        modifier(
            GradientBackgroundModifier(
                gradient: gradient,
                orientation: orientation,
                cornerRadius: cornerRadius,
                corners: corners,
                borderWidth: borderWidth,
                borderColor: borderColor
            )
        )
    }

    // MARK: - Circular clip

    public func applyCircular() -> some View {
        clipShape(Circle())
    }

    // MARK: - Grayscale

    public func applyGrayscale(_ isGrayscale: Bool) -> some View {
        grayscale(isGrayscale ? 1.0 : 0.0)
    }
    
    // MARK: - Ripple Animation
    
    public func rippleEffect(
        color: Color = Color.black.opacity(0.12),
        cornerRadius: CGFloat = 0,
        onTap: (() -> Void)? = nil
    ) -> some View {
        modifier(RippleModifier(color: color, cornerRadius: cornerRadius, onTap: onTap))
    }
    
    // MARK: - Circular Ripple Animation
    
    public func circularRippleEffect(
        size: CGFloat = 32,
        color: Color = Color.black.opacity(0.22),
        centerX: CGFloat? = nil,
        isEnabled: Bool = true,
        onTap: (() -> Void)? = nil
    ) -> some View {
        modifier(CircularRippleButtonModifier(size: size, color: color, centerX: centerX, isEnabled: isEnabled, onTap: onTap))
    }
    
    // MARK: - On Change Extension for lower iOS version
    
    @ViewBuilder
    public func edtsOnChange<V: Equatable>(of value: V, perform action: @escaping (V) -> Void) -> some View {
        if #available(iOS 17.0, *) {
            self.onChange(of: value, initial: true) { _, newValue in action(newValue) }
        } else {
            self.onChange(of: value) { action($0) }
                .onAppear { action(value) }
        }
    }
    
    // MARK: - Coupon Shape Background
    
    public func couponBackground(
        notchRadius: CGFloat = 8,
        notchPosition: CGFloat,
        cornerRadius: CGFloat = 12,
        fill: Color = Color(.systemBackground)
    ) -> some View {
        let shape = CouponShape(notchRadius: notchRadius, notchPosition: notchPosition, cornerRadius: cornerRadius)
        return self
            .background(shape.fill(fill))
            .clipShape(shape)
    }
    
    //MARK: Circular Shadow
    @ViewBuilder
    func edtsCircularShadow(_ shadow: EDTSRingShadow?) -> some View {
        if let shadow, shadow.opacity > 0 {
            self.shadow(
                color: (shadow.color ?? EDTSColor.black).opacity(shadow.opacity),
                radius: shadow.radius,
                x: shadow.offset.width,
                y: shadow.offset.height
            )
        } else {
            self
        }
    }
}

// MARK: - Enum

public enum Orientation: String {
    case horizontal = "horizontal"
    case vertical = "vertical"
    case diagonalUp = "diagonalup"
    case diagonalDown = "diagonaldown"
}

public enum Position {
    case top
    case bottom
    case leading
    case trailing
}

public enum EDTSIntermittentAnimationType {
    case stretch
    case fixed
    case doubleArc
}

public enum EDTSGradientOrientation {
    case horizontal
    case vertical
    case diagonalUp
    case diagonalDown
    
    var unitPoints: (start: UnitPoint, end: UnitPoint) {
        switch self {
        case .horizontal: return (UnitPoint(x: 0, y: 0.5), UnitPoint(x: 1, y: 0.5))
        case .vertical:   return (UnitPoint(x: 0.5, y: 0), UnitPoint(x: 0.5, y: 1))
        case .diagonalUp: return Self.diagonal(angleDegrees: 10)
        case .diagonalDown:
            let p = Self.diagonal(angleDegrees: 170)
            return (p.end, p.start)
        }
    }

    private static func diagonal(angleDegrees: CGFloat) -> (start: UnitPoint, end: UnitPoint) {
        let r = angleDegrees * .pi / 180
        let dx = cos(r), dy = -sin(r)
        let scale = min(0.5 / max(abs(dx), 0.0001), 0.5 / max(abs(dy), 0.0001))
        return (UnitPoint(x: 0.5 - dx * scale, y: 0.5 - dy * scale),
                UnitPoint(x: 0.5 + dx * scale, y: 0.5 + dy * scale))
    }
}

public enum EDTSSelectionState: String {
    case `default` = "default"
    case disabled = "disabled"
}

public enum EDTSSelectionDisplayMode: Equatable {
    case vertical
    case horizontal
    case spanGrid(Int)
}

public enum EDTSRingFill {
    case solid(Color)
    case gradient(start: Color, end: Color, orientation: EDTSGradientOrientation = .horizontal)
    
    var shapeStyle: AnyShapeStyle {
        switch self {
        case .solid(let color):
            return AnyShapeStyle(color)
        case .gradient(let start, let end, let orientation):
            let p = orientation.unitPoints
            return AnyShapeStyle(LinearGradient(colors: [start, end], startPoint: p.start, endPoint: p.end))
        }
    }
}

public enum BtnState: String {
    case `default` = "default"
    case danger = "danger"
    case disabled = "disabled"
}

public enum BtnType: String {
    case primary = "primary"
    case secondary = "secondary"
    case tertiary = "tertiary"
}

public enum BtnSize: String {
    case small = "small"
    case medium = "medium"
    case large = "large"
}

public enum BtnIconAlignment: String {
    case centered = "centered"
    case horizontal = "horizontal"
    case vertical = "vertical"
}

public nonisolated enum EDTSFieldState: String, Equatable, Sendable {
    case `default` = "default"
    case focus = "focus"
    case error = "error"
    case disabled = "disabled"
}

// MARK: - Rounded Corner Shape (per-corner radius, mirrors UIRectCorner)

public struct RoundedCorner: Shape {
    public var radius: CGFloat = 0
    public var corners: UIRectCorner = .allCorners

    public init(radius: CGFloat = 0, corners: UIRectCorner = .allCorners) {
        self.radius = radius
        self.corners = corners
    }

    public func path(in rect: CGRect) -> Path {
        let bezierPath = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(bezierPath.cgPath)
    }
}

// MARK: - Custom Shape for per-corner radius

public struct UnevenRoundedShape: Shape {
    var topLeft: CGFloat
    var topRight: CGFloat
    var bottomLeft: CGFloat
    var bottomRight: CGFloat

    public func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        let maxRadius = min(w, h) / 2
        let tl = min(topLeft, maxRadius)
        let tr = min(topRight, maxRadius)
        let bl = min(bottomLeft, maxRadius)
        let br = min(bottomRight, maxRadius)

        var path = Path()

        path.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        path.addArc(
            center: CGPoint(x: rect.maxX - tr, y: rect.minY + tr),
            radius: tr,
            startAngle: .degrees(-90),
            endAngle: .degrees(0),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        path.addArc(
            center: CGPoint(x: rect.maxX - br, y: rect.maxY - br),
            radius: br,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        path.addArc(
            center: CGPoint(x: rect.minX + bl, y: rect.maxY - bl),
            radius: bl,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        path.addArc(
            center: CGPoint(x: rect.minX + tl, y: rect.minY + tl),
            radius: tl,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.closeSubpath()

        return path
    }
}

// MARK: - Gradient Background

public struct GradientBackgroundModifier: ViewModifier {
    let gradient: [Color]
    var orientation: Orientation = .horizontal
    var cornerRadius: CGFloat = 0
    var corners: UIRectCorner = .allCorners
    var borderWidth: CGFloat = 0
    var borderColor: Color? = nil

    private var startPoint: UnitPoint {
        orientation == .horizontal ? .leading : .top
    }
    private var endPoint: UnitPoint {
        orientation == .horizontal ? .trailing : .bottom
    }

    public func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(colors: gradient, startPoint: startPoint, endPoint: endPoint)
                    .clipShape(RoundedCorner(radius: cornerRadius, corners: corners))
            )
            .overlay(
                Group {
                    if borderWidth > 0, let borderColor {
                        RoundedCorner(radius: cornerRadius, corners: corners)
                            .stroke(borderColor, lineWidth: borderWidth)
                    }
                }
            )
    }
}

extension View {
    
    public func gradientBackground(
        _ gradient: [Color],
        orientation: Orientation = .horizontal,
        cornerRadius: CGFloat = 0,
        corners: UIRectCorner = .allCorners,
        borderWidth: CGFloat = 0,
        borderColor: Color? = nil
    ) -> some View {
        modifier(
            GradientBackgroundModifier(
                gradient: gradient,
                orientation: orientation,
                cornerRadius: cornerRadius,
                corners: corners,
                borderWidth: borderWidth,
                borderColor: borderColor
            )
        )
    }

    // MARK: - Circular clip

    public func applyCircular() -> some View {
        clipShape(Circle())
    }

    // MARK: - Grayscale

    public func applyGrayscale(_ isGrayscale: Bool) -> some View {
        grayscale(isGrayscale ? 1.0 : 0.0)
    }
    
    public func rippleEffect(
        color: Color = Color.black.opacity(0.12),
        cornerRadius: CGFloat = 0,
        onTap: (() -> Void)? = nil
    ) -> some View {
        modifier(RippleModifier(color: color, cornerRadius: cornerRadius, onTap: onTap))
    }
    
    public func circularRippleEffect(
        size: CGFloat = 32,
        color: Color = Color.black.opacity(0.22),
        trigger: Binding<Bool>? = nil
    ) -> some View {
        modifier(CircularRippleModifier(size: size, color: color, trigger: trigger))
    }
}

// MARK: - Ripple Animation

private struct RippleInstance: Identifiable {
    let id = UUID()
    let point: CGPoint
    let maxRadius: CGFloat
}

public struct RippleModifier: ViewModifier {
    var color: Color = Color.black.opacity(0.12)
    var cornerRadius: CGFloat = 0
    var onTap: (() -> Void)? = nil

    public func body(content: Content) -> some View {
        Button {
            onTap?()
        } label: {
            content.contentShape(Rectangle())
        }
        .buttonStyle(RipplePressStyle(color: color, cornerRadius: cornerRadius))
    }
}

private struct RipplePressStyle: ButtonStyle {
    let color: Color
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        RippleButtonBody(configuration: configuration, color: color, cornerRadius: cornerRadius)
    }
}

private struct RippleButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let color: Color
    let cornerRadius: CGFloat

    @State private var ripples: [RippleInstance] = []
    @State private var containerSize: CGSize = .zero
    @State private var activeRippleID: UUID?
    @State private var releasedRippleIDs: Set<UUID> = []
    @State private var rippleStartTime: Date?

    private let growDuration: Double = 0.40

    var body: some View {
        configuration.label
            .overlay(
                GeometryReader { geo in
                    ZStack {
                        ForEach(ripples) { ripple in
                            RippleShapeView(
                                color: color,
                                maxRadius: ripple.maxRadius,
                                isReleased: releasedRippleIDs.contains(ripple.id),
                                onFadeOutComplete: {
                                    ripples.removeAll { $0.id == ripple.id }
                                    releasedRippleIDs.remove(ripple.id)
                                }
                            )
                            .position(ripple.point)
                        }
                    }
                    .onAppear { containerSize = geo.size }
                    .onChange(of: geo.size) { containerSize = $0 }
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                .allowsHitTesting(false)
            )
            .onChange(of: configuration.isPressed) { pressed in
                if pressed { addRipple() } else { releaseRipple() }
            }
    }

    private func addRipple() {
        let center = CGPoint(x: containerSize.width / 2, y: containerSize.height / 2)
        let radius = hypot(containerSize.width / 2, containerSize.height / 2)
        let ripple = RippleInstance(point: center, maxRadius: radius)
        ripples.append(ripple)
        activeRippleID = ripple.id
        rippleStartTime = Date()
    }

    private func releaseRipple() {
        guard let id = activeRippleID else { return }
        let elapsed = Date().timeIntervalSince(rippleStartTime ?? Date())
        let remaining = max(growDuration - elapsed, 0)
        DispatchQueue.main.asyncAfter(deadline: .now() + remaining) {
            releasedRippleIDs.insert(id)
        }
        activeRippleID = nil
    }
}

private struct RippleShapeView: View {
    let color: Color
    let maxRadius: CGFloat
    let isReleased: Bool
    let onFadeOutComplete: () -> Void

    @State private var scale: CGFloat = 0.01
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 2, height: 2)
            .scaleEffect(scale)
            .opacity(opacity)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: 0.10)) {
                    opacity = 1
                }
                withAnimation(.easeOut(duration: 0.40)) {
                    scale = max(maxRadius, 0.02)
                }
            }
            .onChange(of: isReleased) { released in
                guard released else { return }
                withAnimation(.easeOut(duration: 0.22)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    onFadeOutComplete()
                }
            }
    }
}

// MARK: - Circular Ripple Animation

private struct CircularRippleInstance: Identifiable {
    let id = UUID()
}

private struct CircularRippleShapeView: View {
    let color: Color
    let size: CGFloat
    let isReleased: Bool
    let onFadeOutComplete: () -> Void

    @State private var scale: CGFloat = 0.01
    @State private var opacity: Double = 0

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .scaleEffect(scale)
            .opacity(opacity)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: 0.10)) {
                    opacity = 1
                }
                withAnimation(.easeOut(duration: 0.40)) {
                    scale = 1
                }
            }
            .onChange(of: isReleased) { released in
                guard released else { return }
                withAnimation(.easeOut(duration: 0.22)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    onFadeOutComplete()
                }
            }
    }
}

public struct CircularRipplePressStyle: ButtonStyle {
    let size: CGFloat
    let color: Color
    let centerX: CGFloat?
    let isEnabled: Bool

    public init(
        size: CGFloat = 32,
        color: Color = Color.black.opacity(0.22),
        centerX: CGFloat? = nil,
        isEnabled: Bool = true
    ) {
        self.size = size
        self.color = color
        self.centerX = centerX
        self.isEnabled = isEnabled
    }

    public func makeBody(configuration: Configuration) -> some View {
        CircularRippleButtonBody(
            configuration: configuration,
            size: size,
            color: color,
            centerX: centerX,
            isEnabled: isEnabled
        )
    }
}

private struct CircularRippleButtonBody: View {
    let configuration: ButtonStyle.Configuration
    let size: CGFloat
    let color: Color
    let centerX: CGFloat?
    let isEnabled: Bool

    @State private var ripples: [CircularRippleInstance] = []
    @State private var activeRippleID: UUID?
    @State private var releasedRippleIDs: Set<UUID> = []
    @State private var rippleStartTime: Date?

    private let growDuration: Double = 0.40

    var body: some View {
        configuration.label
            .background(
                GeometryReader { geo in
                    ZStack {
                        ForEach(ripples) { ripple in
                            CircularRippleShapeView(
                                color: color,
                                size: size,
                                isReleased: releasedRippleIDs.contains(ripple.id),
                                onFadeOutComplete: {
                                    ripples.removeAll { $0.id == ripple.id }
                                    releasedRippleIDs.remove(ripple.id)
                                }
                            )
                            .position(x: centerX ?? geo.size.width / 2, y: geo.size.height / 2)
                        }
                    }
                    .frame(width: geo.size.width, height: geo.size.height)
                }
                .allowsHitTesting(false)
            )
            .onChange(of: configuration.isPressed) { pressed in
                guard isEnabled else { return }
                if pressed { addRipple() } else { releaseRipple() }
            }
    }

    private func addRipple() {
        let ripple = CircularRippleInstance()
        ripples.append(ripple)
        activeRippleID = ripple.id
        rippleStartTime = Date()
    }

    private func releaseRipple() {
        guard let id = activeRippleID else { return }
        let elapsed = Date().timeIntervalSince(rippleStartTime ?? Date())
        let remaining = max(growDuration - elapsed, 0)
        DispatchQueue.main.asyncAfter(deadline: .now() + remaining) {
            releasedRippleIDs.insert(id)
        }
        activeRippleID = nil
    }
}

public struct CircularRippleButtonModifier: ViewModifier {
    var size: CGFloat
    var color: Color
    var centerX: CGFloat?
    var isEnabled: Bool
    var onTap: (() -> Void)?

    public func body(content: Content) -> some View {
        Button {
            guard isEnabled else { return }
            onTap?()
        } label: {
            content
        }
        .buttonStyle(
            CircularRipplePressStyle(
                size: size,
                color: color,
                centerX: centerX,
                isEnabled: isEnabled
            )
        )
    }
}

// MARK: - Coupon Shape Background

public struct CouponShape: Shape {
    public var notchRadius: CGFloat
    public var notchPosition: CGFloat
    public var cornerRadius: CGFloat

    public init(notchRadius: CGFloat = 8, notchPosition: CGFloat, cornerRadius: CGFloat = 12) {
        self.notchRadius = notchRadius
        self.notchPosition = notchPosition
        self.cornerRadius = cornerRadius
    }

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height

        path.move(to: CGPoint(x: 0, y: cornerRadius))

        path.addArc(
            center: CGPoint(x: cornerRadius, y: cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: width - cornerRadius, y: 0))

        path.addArc(
            center: CGPoint(x: width - cornerRadius, y: cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(270),
            endAngle: .degrees(0),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: width, y: notchPosition - notchRadius))

        path.addArc(
            center: CGPoint(x: width, y: notchPosition),
            radius: notchRadius,
            startAngle: .degrees(270),
            endAngle: .degrees(90),
            clockwise: true
        )

        path.addLine(to: CGPoint(x: width, y: height - cornerRadius))

        path.addArc(
            center: CGPoint(x: width - cornerRadius, y: height - cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: cornerRadius, y: height))

        path.addArc(
            center: CGPoint(x: cornerRadius, y: height - cornerRadius),
            radius: cornerRadius,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        path.addLine(to: CGPoint(x: 0, y: notchPosition + notchRadius))

        path.addArc(
            center: CGPoint(x: 0, y: notchPosition),
            radius: notchRadius,
            startAngle: .degrees(90),
            endAngle: .degrees(270),
            clockwise: true
        )

        path.addLine(to: CGPoint(x: 0, y: cornerRadius))

        path.closeSubpath()
        return path
    }
}

//MARK: Setup Background
public func edtsResolveFill(
    solid: Color?, start: Color?, end: Color?,
    orientation: EDTSGradientOrientation?, fallback: EDTSRingFill
) -> EDTSRingFill {
    if start != nil || end != nil {
        return .gradient(start: start ?? .clear, end: end ?? .clear, orientation: orientation ?? .horizontal)
    }
    if let solid { return .solid(solid) }
    return fallback
}

extension View {
    @ViewBuilder
    func edtsScrollDisabled(_ disabled: Bool) -> some View {
        if #available(iOS 16.0, *) {
            self.scrollDisabled(disabled)
        } else if disabled {
            self.highPriorityGesture(DragGesture())
        } else {
            self
        }
    }
    
    @ViewBuilder
    func edtsOnChange<Value: Equatable>(
        of value: Value,
        perform action: @escaping (_ newValue: Value) -> Void
    ) -> some View {
        if #available(iOS 17.0, *) {
            self.onChange(of: value) { _, newValue in
                action(newValue)
            }
        } else {
            self.onChange(of: value, perform: action)
        }
    }
}

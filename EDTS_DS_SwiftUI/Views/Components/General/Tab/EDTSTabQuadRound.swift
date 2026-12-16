//
//  EDTSTabQuadRound.swift
//  EDTS_DS_SwiftUI
//
//  Created by Rizka Ghinna Auliya on 16/11/26.
//


import SwiftUI

// MARK: - Model

public struct EDTSTabQuadRoundModel {
    public var id: String
    public var title: String
    /// Optional rich text. Only shown when `title` is empty; `title` wins when both are set.
    public var titleAttributed: AttributedString?
    public var badge: Int

    public init(id: String,
                title: String,
                titleAttributed: AttributedString? = nil,
                badge: Int) {
        self.id = id
        self.title = title
        self.titleAttributed = titleAttributed
        self.badge = badge
    }
}

// MARK: - Style

public struct EDTSTabQuadRoundStyle {
    public var backgroundColor: Color = EDTSColor.blue20
    public var backgroundActiveColor: Color = EDTSColor.white
    public var textColor: Color = EDTSColor.grey50
    public var textActiveColor: Color = EDTSColor.blue50
    public var badgeColor: Color = EDTSColor.grey50
    public var badgeActiveColor: Color = EDTSColor.blue50
    public var badgeTextColor: Color = EDTSColor.white
    public var badgeTextActiveColor: Color = EDTSColor.white
    public var containerBackgroundColor: Color = EDTSColor.blue50

    public var fontStyle: Font?
    public var fontName: String = EDTSFont.Klik.B3.Semibold.fontName
    public var fontWeight: FontWeight?
    public var fontSize: Double = EDTSFont.Klik.B3.Semibold.fontSize

    public var badgeFontStyle: Font?
    public var badgeFontName: String = EDTSFont.Klik.B4.Semibold.fontName
    public var badgeFontWeight: FontWeight?
    public var badgeFontSize: Double = EDTSFont.Klik.B4.Semibold.fontSize

    public var selectedWidth: Double = 150
    public var unselectedWidth: Double = 86
    public var selectedHeight: Double = 32
    public var unselectedHeight: Double = 28
    public var cornerRadius: Double = 12
    public var badgeSize: Double = 14
    public var animationDuration: Double = 0.25

    public init() {}

    // MARK: Resolved fonts

    var resolvedFont: Font {
        resolveFont(fontStyle,
                    name: fontName,
                    weight: fontWeight,
                    size: fontSize)
    }

    var resolvedBadgeFont: Font {
        resolveFont(badgeFontStyle,
                    name: badgeFontName,
                    weight: badgeFontWeight,
                    size: badgeFontSize)
    }

    private func resolveFont(_ font: Font?, name: String, weight: FontWeight?, size: Double) -> Font {
        if let font { return font }

        let custom = Font.custom(name, size: size)
        guard let weight else { return custom }
        return custom.weight(setupFontWeight(from: weight.rawValue))
    }
}

// MARK: - Corner shape

private nonisolated struct EDTSTabCorners: OptionSet, Sendable {
    let rawValue: Int
    static let topLeft = EDTSTabCorners(rawValue: 1 << 0)
    static let topRight = EDTSTabCorners(rawValue: 1 << 1)
    static let bottomLeft = EDTSTabCorners(rawValue: 1 << 2)
    static let bottomRight = EDTSTabCorners(rawValue: 1 << 3)
}

private struct EDTSTabCornerShape: Shape {
    var topLeft: Double
    var topRight: Double
    var bottomLeft: Double
    var bottomRight: Double

    init(corners: EDTSTabCorners, radius: Double) {
        self.topLeft = corners.contains(.topLeft) ? radius : 0
        self.topRight = corners.contains(.topRight) ? radius : 0
        self.bottomLeft = corners.contains(.bottomLeft) ? radius : 0
        self.bottomRight = corners.contains(.bottomRight) ? radius : 0
    }

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>,
                                       AnimatablePair<Double, Double>> {
        get {
            AnimatablePair(AnimatablePair(topLeft, topRight),
                           AnimatablePair(bottomLeft, bottomRight))
        }
        set {
            topLeft = newValue.first.first
            topRight = newValue.first.second
            bottomLeft = newValue.second.first
            bottomRight = newValue.second.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let maxRadius = max(min(rect.width / 2, rect.height / 2), 0)
        let tl = min(max(topLeft, 0), maxRadius)
        let tr = min(max(topRight, 0), maxRadius)
        let bl = min(max(bottomLeft, 0), maxRadius)
        let br = min(max(bottomRight, 0), maxRadius)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + tl, y: rect.minY))

        path.addLine(to: CGPoint(x: rect.maxX - tr, y: rect.minY))
        if tr > 0 {
            path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY),
                        tangent2End: CGPoint(x: rect.maxX, y: rect.minY + tr),
                        radius: tr)
        }

        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - br))
        if br > 0 {
            path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.maxY),
                        tangent2End: CGPoint(x: rect.maxX - br, y: rect.maxY),
                        radius: br)
        }

        path.addLine(to: CGPoint(x: rect.minX + bl, y: rect.maxY))
        if bl > 0 {
            path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.maxY),
                        tangent2End: CGPoint(x: rect.minX, y: rect.maxY - bl),
                        radius: bl)
        }

        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + tl))
        if tl > 0 {
            path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY),
                        tangent2End: CGPoint(x: rect.minX + tl, y: rect.minY),
                        radius: tl)
        }

        path.closeSubpath()
        return path
    }
}

// MARK: - Cell

private struct EDTSTabQuadRoundCellView: View {
    let item: EDTSTabQuadRoundModel
    let isSelected: Bool
    let isBeforeSelected: Bool
    let isAfterSelected: Bool
    let isFirst: Bool
    let isLast: Bool
    let totalCount: Int
    let style: EDTSTabQuadRoundStyle

    private var tabHeight: Double {
        isSelected ? style.selectedHeight : style.unselectedHeight
    }

    private var tabCorners: EDTSTabCorners {
        if isSelected {
            return [.topLeft, .topRight]
        } else if isBeforeSelected {
            return totalCount == 2 ? [.bottomRight, .topLeft] : [.bottomRight]
        } else if isAfterSelected {
            return totalCount == 2 ? [.bottomLeft, .topRight] : [.bottomLeft]
        }
        return []
    }

    private var backdropCorners: EDTSTabCorners {
        if totalCount == 2 {
            if isFirst { return [.topLeft] }
            if isLast { return [.topRight] }
            return []
        }
        if isFirst && isLast { return [.topLeft, .topRight] }
        if isFirst { return [.topLeft] }
        if isLast { return [.topRight] }
        return []
    }

    private var backdropColor: Color {
        (isBeforeSelected || isAfterSelected) ? style.backgroundActiveColor : style.backgroundColor
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            EDTSTabCornerShape(corners: backdropCorners, radius: style.cornerRadius)
                .fill(backdropColor)
                .frame(height: style.unselectedHeight)

            // Shadow behind the selected tab. Always in the tree and faded in/out,
            // so it doesn't pop in and out when the selection changes.
            EDTSTabCornerShape(corners: [.topLeft, .topRight], radius: style.cornerRadius)
                .fill(style.backgroundActiveColor)
                .shadow(color: EDTSColor.black.opacity(0.15), radius: 2, x: 0, y: 0)
                .frame(height: max(tabHeight - style.cornerRadius, 0))
                .frame(height: tabHeight, alignment: .top)
                .opacity(isSelected ? 1 : 0)

            tab
        }
        .animation(.easeInOut(duration: style.animationDuration), value: isSelected)
        .animation(.easeInOut(duration: style.animationDuration), value: isBeforeSelected)
        .animation(.easeInOut(duration: style.animationDuration), value: isAfterSelected)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var tab: some View {
        let shape = EDTSTabCornerShape(corners: tabCorners, radius: style.cornerRadius)

        return ZStack {
            shape.fill(isSelected ? style.backgroundActiveColor : style.backgroundColor)

            // Inner bottom shadow. Always in the tree and faded in/out.
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.85),
                    .init(color: EDTSColor.black.opacity(0.05), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(shape)
            .opacity(isSelected ? 0 : 1)

            content
        }
        .frame(height: tabHeight)
    }

    private var content: some View {
        HStack(spacing: 4) {
            Group {
                if item.title.isEmpty, let titleAttributed = item.titleAttributed {
                    Text(titleAttributed)
                } else {
                    Text(item.title)
                }
            }
                .font(style.resolvedFont)
                .foregroundColor(isSelected ? style.textActiveColor : style.textColor)
                .lineLimit(1)

            if item.badge > 0 {
                Text("\(item.badge)")
                    .font(style.resolvedBadgeFont)
                    .foregroundColor(isSelected ? style.badgeTextActiveColor : style.badgeTextColor)
                    .padding(.horizontal, 3)
                    .frame(minWidth: style.badgeSize, minHeight: style.badgeSize)
                    .background(
                        Capsule().fill(isSelected ? style.badgeActiveColor : style.badgeColor)
                    )
                    .fixedSize()
            }
        }
        .padding(.horizontal, 8)
    }
}

// MARK: - No bounce

private struct EDTSNoBounceScrollView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            var current: UIView? = uiView
            while let view = current {
                if let scrollView = view as? UIScrollView {
                    scrollView.bounces = false
                    scrollView.alwaysBounceHorizontal = false
                    scrollView.alwaysBounceVertical = false
                    return
                }
                current = view.superview
            }
        }
    }
}

// MARK: - Tab View

public struct EDTSTabQuadRoundView: View {

    public var data: [EDTSTabQuadRoundModel]
    @Binding public var selectedId: String?
    public var style: EDTSTabQuadRoundStyle
    public var height: Double
    public var onSelect: ((_ index: Int, _ id: String) -> Void)?

    public init(
        data: [EDTSTabQuadRoundModel],
        selectedId: Binding<String?>,
        style: EDTSTabQuadRoundStyle = .init(),
        height: Double = 40,
        onSelect: ((_ index: Int, _ id: String) -> Void)? = nil
    ) {
        self.data = data
        self._selectedId = selectedId
        self.style = style
        self.height = height
        self.onSelect = onSelect
    }

    public var body: some View {
        GeometryReader { geo in
            content(containerWidth: geo.size.width)
        }
        .frame(height: height)
        .background(style.containerBackgroundColor)
        .onAppear(perform: selectDefaultTabIfNeeded)
        .edtsOnChange(of: data.map(\.id)) { _ in selectDefaultTabIfNeeded() }
    }

    // MARK: Layout

    @ViewBuilder
    private func content(containerWidth: Double) -> some View {
        let metrics = WidthMetrics(count: data.count,
                                   containerWidth: containerWidth,
                                   style: style)

        if data.count > 2 {
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    tabs(metrics: metrics)
                        .background(EDTSNoBounceScrollView())
                }
                .edtsOnChange(of: selectedId) { id in
                    guard data.count > 3, let id else { return }
                    withAnimation(.easeInOut(duration: style.animationDuration)) {
                        proxy.scrollTo(id, anchor: .center)
                    }
                }
            }
        } else {
            tabs(metrics: metrics)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func tabs(metrics: WidthMetrics) -> some View {
        let selectedIndex = data.firstIndex(where: { $0.id == selectedId }) ?? 0

        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(data.enumerated()), id: \.element.id) { index, item in
                let isSelected = index == selectedIndex

                EDTSTabQuadRoundCellView(
                    item: item,
                    isSelected: isSelected,
                    isBeforeSelected: index == selectedIndex - 1,
                    isAfterSelected: index == selectedIndex + 1,
                    isFirst: index == 0,
                    isLast: index == data.count - 1,
                    totalCount: data.count,
                    style: style
                )
                .frame(width: metrics.width(isSelected: isSelected),
                       height: height,
                       alignment: .bottom)
                .contentShape(Rectangle())
                .onTapGesture { select(index: index) }
                .zIndex(isSelected ? 1 : 0)
                .id(item.id)
            }
        }
        .animation(.easeInOut(duration: style.animationDuration), value: selectedId)
    }

    // MARK: Selection

    private func selectDefaultTabIfNeeded() {
        guard let first = data.first else { return }
        if selectedId == nil || !data.contains(where: { $0.id == selectedId }) {
            selectedId = first.id
        }
    }

    private func select(index: Int) {
        guard data.indices.contains(index) else { return }
        let id = data[index].id
        selectedId = id
        onSelect?(index, id)
    }
}

// MARK: - Width rules

private struct WidthMetrics {
    let count: Int
    let containerWidth: Double
    let style: EDTSTabQuadRoundStyle

    private let paddingFactor: Double = 1.2

    private var useEqualWidth: Bool {
        switch count {
        case 1, 3, 4: return false
        case 2: return true
        default: return Double(count) * style.unselectedWidth <= containerWidth
        }
    }

    private var equalWidth: Double {
        guard count > 0 else { return 0 }
        let base = containerWidth / Double(count)
        return count <= 2 ? base : base * paddingFactor
    }

    func width(isSelected: Bool) -> Double {
        if count == 1 { return style.selectedWidth }

        if count == 3 {
            return isSelected
                ? style.selectedWidth
                : max((containerWidth - style.selectedWidth) / 2, 0)
        }

        if useEqualWidth { return equalWidth }

        return isSelected ? style.selectedWidth : style.unselectedWidth
    }
}

// MARK: - Preview

#if DEBUG
private struct EDTSTabQuadRoundPreviewHost: View {
    let count: Int
    @State private var selectedId: String? = nil

    private var items: [EDTSTabQuadRoundModel] {
        let titles = ["Promo", "Voucher", "Hadiah", "Riwayat", "Lainnya", "Info"]
        return (0..<count).map { i in
            EDTSTabQuadRoundModel(id: "\(i)", title: titles[i % titles.count], badge: i == 1 ? 3 : 0)
        }
    }

    var body: some View {
        EDTSTabQuadRoundView(
            data: items,
            selectedId: $selectedId,
            onSelect: { index, id in print("Selected", index, id) }
        )
    }
}

#Preview("2 tabs") { EDTSTabQuadRoundPreviewHost(count: 2) }
#Preview("3 tabs") { EDTSTabQuadRoundPreviewHost(count: 3) }
#Preview("6 tabs") { EDTSTabQuadRoundPreviewHost(count: 6) }
#endif

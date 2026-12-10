//
//  UserListStatusPicker.swift
//  Hako
//  With adapted code from https://stackoverflow.com/a/79158800 for scrollview fading effect
//  ClearSegmentedPicker design adapted from https://www.sabesh.space/blog/engineering/clear-segmented-picker
//  With massive help from Claude
//
//  Created by Gao Tianrun on 17/1/26.
//

import SwiftUI
import UIKit.UIGestureRecognizerSubclass

struct UserListStatusPicker: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.screenSize) private var screenSize
    @Binding private var selection: StatusEnum
    @State private var fade = EdgeFade()
    @State private var didInitialScroll = false
    @State private var scrollPosition = ScrollPosition()
    @State private var scrollMetrics = ScrollMetricsBox()
    private let options: [StatusEnum]
    private let isLoading: Bool
    private let fadeLength: CGFloat = 50

    private struct EdgeFade: Equatable {
        var leading: CGFloat = 0
        var trailing: CGFloat = 0
    }

    private struct ScrollMetrics: Equatable {
        var offset: CGFloat = 0
        var contentWidth: CGFloat = 0
        var containerWidth: CGFloat = 0

        var maxOffset: CGFloat { max(contentWidth - containerWidth, 0) }
        var isReady: Bool { contentWidth > 0 && containerWidth > 0 }
    }

    // A class so per-frame scroll updates don't re-render the view.
    private final class ScrollMetricsBox {
        var value = ScrollMetrics()
    }

    init(selection: Binding<StatusEnum>, options: [StatusEnum], isLoading: Bool) {
        self._selection = selection
        self.options = options
        self.isLoading = isLoading
    }

    private var cornerRadius: CGFloat {
        if #available(iOS 26.0, *) {
            return 20
        } else {
            return 10
        }
    }

    private var horizontalPadding: CGFloat {
        if #available(iOS 26.0, *) {
            return 20
        } else {
            return 12
        }
    }

    private func autoScroll(by delta: CGFloat) {
        let metrics = scrollMetrics.value
        scrollPosition.scrollTo(x: min(max(metrics.offset + delta, 0), metrics.maxOffset))
    }

    private func scrollToSelection(_ proxy: ScrollViewProxy) {
        proxy.scrollTo(selection, anchor: .center)
    }

    private var clearFadeMask: some View {
        HStack(spacing: 0) {
            LinearGradient(colors: [.clear, .black], startPoint: .leading, endPoint: .trailing)
                .frame(width: fade.leading)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing)
                .frame(width: fade.trailing)
        }
    }

    @available(iOS 26.0, *)
    private var glassScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                ClearSegmentedPicker(selection: $selection, options: options, onAutoScroll: autoScroll(by:))
                    .disabled(isLoading)
            }
            .background(Color(.systemGray4).opacity(colorScheme == .light ? 0.4 : 0.7), in: RoundedRectangle(cornerRadius: cornerRadius))
            .padding(.horizontal, 6)
            .scrollPosition($scrollPosition)
            .scrollClipDisabled()
            .scrollIndicators(.never)
            .onScrollGeometryChange(for: ScrollMetrics.self) { geometry in
                ScrollMetrics(
                    offset: geometry.contentOffset.x,
                    contentWidth: geometry.contentSize.width,
                    containerWidth: geometry.containerSize.width
                )
            } action: { _, metrics in
                scrollMetrics.value = metrics

                let newFade = EdgeFade(
                    leading: min(max(metrics.offset, 0), fadeLength),
                    trailing: min(max(metrics.maxOffset - metrics.offset, 0), fadeLength)
                )
                if fade != newFade { fade = newFade }

                if metrics.isReady, !didInitialScroll {
                    didInitialScroll = true
                    Task { @MainActor in scrollToSelection(proxy) }
                }
            }
            .mask {
                clearFadeMask.padding(.vertical, -20)
            }
            .onChange(of: selection) {
                withAnimation { scrollToSelection(proxy) }
            }
            .sensoryFeedback(.impact(weight: .light), trigger: selection)
        }
    }

    private var legacyScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                ZStack {
                    // Hidden labels give ScrollViewReader ids to scroll to without going into UIKit.
                    HStack {
                        ForEach(options, id: \.self) { option in
                            Text(option.rawValue)
                        }
                    }
                    .hidden()
                    ScrollableSegmentedControl(selection: $selection, options: options)
                        .disabled(isLoading)
                }
            }
            .scrollIndicators(.never)
            .background(Color(.systemGray4).opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .padding(.horizontal, horizontalPadding)
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentSize.width > 0 && geometry.containerSize.width > 0
            } action: { _, isReady in
                guard isReady, !didInitialScroll else { return }
                didInitialScroll = true
                Task { @MainActor in scrollToSelection(proxy) }
            }
            .onChange(of: selection) {
                withAnimation { scrollToSelection(proxy) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .sensoryFeedback(.impact(weight: .light), trigger: selection)
        }
    }

    @ViewBuilder
    private var legacyBackground: some View {
        if #available(iOS 26.0, *) {
            RoundedRectangle(cornerRadius: 20)
                .foregroundStyle((colorScheme == .light ? Color.white : Color.black).opacity(0.6))
                .glassEffect(.regular)
                .padding(.horizontal, 15)
        } else {
            RoundedRectangle(cornerRadius: 10)
                .foregroundStyle((colorScheme == .light ? Color.white : Color.black).opacity(0.9))
                .padding(.horizontal, 7)
        }
    }

    private var legacyPicker: some View {
        ZStack {
            legacyBackground
            legacyScrollView
        }
        .frame(height: 42)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .padding(5)
    }

    var body: some View {
        if screenSize.width > 650 { // width of ScrollableSegmentedControl
            TabPicker(selection: $selection, options: options.map { ($0.toString(), $0) })
                .disabled(isLoading)
        } else if #available(iOS 26.2, *), horizontalSizeClass == .compact {
            glassScrollView
        } else {
            legacyPicker
        }
    }
}

class NoDragGestureSegmentedControl: UISegmentedControl {
    override init(items: [Any]?) {
        super.init(items: items)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        backgroundColor = .clear
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let imageViews = subviews.compactMap { $0 as? UIImageView }.prefix(numberOfSegments)
        imageViews.forEach { $0.isHidden = true }
    }
}

struct ScrollableSegmentedControl: UIViewRepresentable {
    @Binding var selection: StatusEnum
    var options: [StatusEnum]

    func makeUIView(context: Context) -> NoDragGestureSegmentedControl {
        let control = NoDragGestureSegmentedControl(items: options.map { $0.toString() })
        control.selectedSegmentIndex = options.firstIndex(of: selection) ?? 0
        control.addTarget(context.coordinator, action: #selector(Coordinator.updateSelectedSegment(sender:)), for: .valueChanged)
        return control
    }

    func updateUIView(_ uiView: NoDragGestureSegmentedControl, context: Context) {
        uiView.selectedSegmentIndex = options.firstIndex(of: selection) ?? 0
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIView, context: Context) -> CGSize? {
        uiView.sizeThatFits(CGSize(width: proposal.width ?? .infinity, height: proposal.height ?? .infinity))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject {
        var parent: ScrollableSegmentedControl

        init(_ parent: ScrollableSegmentedControl) {
            self.parent = parent
        }

        @objc func updateSelectedSegment(sender: UISegmentedControl) {
            parent.selection = parent.options[sender.selectedSegmentIndex]
        }
    }
}

// Runs the glassLens Metal shader (GlassLens.metal) over the labels. SwiftUI doesn't interpolate
// shader arguments, so rect and strength are animatable here to follow the indicator's springs.
private struct LensRefraction: ViewModifier, Animatable {
    var rect: CGRect
    var strength: CGFloat
    var pad: CGFloat

    var animatableData: AnimatablePair<CGRect.AnimatableData, CGFloat> {
        get { AnimatablePair(rect.animatableData, strength) }
        set {
            rect.animatableData = newValue.first
            strength = newValue.second
        }
    }

    func body(content: Content) -> some View {
        content.layerEffect(
            ShaderLibrary.glassLens(
                .float4(rect.minX + pad, rect.minY + pad, rect.width, rect.height),
                .float(strength)
            ),
            maxSampleOffset: CGSize(width: 30, height: 30)
        )
    }
}

private final class PressureRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
    weak var referenceView: UIView?
    var hitFrame: CGRect?
    var onBegan: ((CGFloat) -> Void)?
    var onChanged: ((CGFloat) -> Void)?
    var onEnded: (() -> Void)?

    private var tracked: UITouch?
    private var smoothed: CGFloat = 1
    private var lastReported: CGFloat = 1

    override init(target: Any?, action: Selector?) {
        super.init(target: target, action: action)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        delegate = self
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        true
    }

    private func isOnIndicator(_ touch: UITouch) -> Bool {
        guard let view = referenceView, let window = view.window, let frame = hitFrame else { return false }
        guard frame.contains(touch.location(in: view)) else { return false }
        // Ignore touches on something covering the picker from another presentation (e.g. a sheet).
        var root: UIView = view
        while let parent = root.superview, parent !== window { root = parent }
        guard let hit = window.hitTest(touch.location(in: window), with: nil) else { return false }
        return hit.isDescendant(of: root)
    }

    // Only hardware that measures force (Apple Pencil, 3D Touch iPhones) reports a proportional value; everything else reports 1.
    private func pressure(for touch: UITouch) -> CGFloat {
        let hasForce = touch.type == .pencil || referenceView?.traitCollection.forceTouchCapability == .available
        guard hasForce, touch.maximumPossibleForce > 0 else { return 1 }
        return min(touch.force / touch.maximumPossibleForce, 1)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard tracked == nil else { return }
        guard let touch = touches.first, isOnIndicator(touch) else {
            state = .failed
            return
        }
        tracked = touch
        let initial = pressure(for: touch)
        smoothed = initial
        lastReported = initial
        onBegan?(initial)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let touch = tracked, touches.contains(touch) else { return }
        smoothed += (pressure(for: touch) - smoothed) * 0.35
        if abs(smoothed - lastReported) > 0.02 {
            lastReported = smoothed
            onChanged?(smoothed)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        finish(touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        finish(touches)
    }

    private func finish(_ touches: Set<UITouch>) {
        guard let touch = tracked, touches.contains(touch) else { return }
        tracked = nil
        onEnded?()
        state = .failed
    }

    override func reset() {
        if tracked != nil {
            tracked = nil
            onEnded?()
        }
    }
}

private final class PressureObserverView: UIView {
    let recognizer = PressureRecognizer(target: nil, action: nil)

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        recognizer.referenceView = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Lives on the window so it hears every touch, including ones SwiftUI's gestures are still deciding on.
    override func didMoveToWindow() {
        super.didMoveToWindow()
        recognizer.view?.removeGestureRecognizer(recognizer)
        window?.addGestureRecognizer(recognizer)
    }

    deinit {
        recognizer.view?.removeGestureRecognizer(recognizer)
    }
}

private struct PressureObserver: UIViewRepresentable {
    var hitFrame: CGRect?
    var onBegan: (CGFloat) -> Void
    var onChanged: (CGFloat) -> Void
    var onEnded: () -> Void

    func makeUIView(context: Context) -> PressureObserverView {
        PressureObserverView()
    }

    func updateUIView(_ view: PressureObserverView, context: Context) {
        let recognizer = view.recognizer
        recognizer.hitFrame = hitFrame
        recognizer.onBegan = onBegan
        recognizer.onChanged = onChanged
        recognizer.onEnded = onEnded
    }
}

@available(iOS 26.0, *)
struct ClearSegmentedPicker: View {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var colorScheme
    @Binding var selection: StatusEnum
    let options: [StatusEnum]
    var onAutoScroll: ((CGFloat) -> Void)?

    @State private var frames: [StatusEnum: CGRect] = [:]
    @State private var dragOffset: CGFloat = 0
    @State private var originX: CGFloat = 0
    @State private var viewportWidth: CGFloat = 0
    @State private var isDragging = false
    @State private var isPressed = false
    @State private var pressure: CGFloat = 0
    @State private var hasMoved = false
    @State private var grabOffset: CGFloat = 0
    @State private var fingerX: CGFloat = 0
    @State private var edgeVelocity: CGFloat = 0

    private let space = "ClearSegmentedPicker"
    private let spring = Animation.spring(response: 0.3, dampingFraction: 0.7)
    private let pressAnimation = Animation.spring(response: 0.18, dampingFraction: 0.75)
    private let edgeZone: CGFloat = 40
    private let maxAutoScrollSpeed: CGFloat = 12
    private let expandedScale = CGSize(width: 1.3, height: 1.65)
    private let minExpansion: CGFloat = 0.6
    private let lensPad: CGFloat = 16
    private let dragGlassOpacity: CGFloat = 0.25

    private var isActive: Bool { isPressed || isDragging }

    // 0 when idle, then minExpansion rising to 1 with pressure. Also drives the lens strength.
    private var expansion: CGFloat {
        guard isActive else { return 0 }
        let effectivePressure = isPressed ? pressure : 1
        return minExpansion + (1 - minExpansion) * effectivePressure
    }

    private var indicatorFrame: CGRect? {
        guard let frame = frames[selection] else { return nil }
        guard dragOffset != 0 else { return frame }
        let center = frame.midX + dragOffset
        let width = interpolatedWidth(at: center) ?? frame.width
        return CGRect(x: center - width / 2, y: frame.minY, width: width, height: frame.height)
    }

    // Resized as a frame rather than with scaleEffect so the glass re-renders crisply.
    private var lensFrame: CGRect? {
        guard let frame = indicatorFrame else { return nil }
        let width = frame.width * (1 + (expandedScale.width - 1) * expansion)
        let height = frame.height * (1 + (expandedScale.height - 1) * expansion)
        return CGRect(x: frame.midX - width / 2, y: frame.midY - height / 2, width: width, height: height)
    }

    private var autoScrollDirection: Int {
        edgeVelocity == 0 ? 0 : (edgeVelocity > 0 ? 1 : -1)
    }

    private func updateDrag() {
        guard isDragging, let frame = frames[selection] else { return }
        let desiredCenter = (fingerX - originX) - grabOffset
        dragOffset = clampedOffset(desiredCenter - frame.midX)
        edgeVelocity = hasMoved ? velocity(forFingerAt: fingerX) : 0
    }

    private func velocity(forFingerAt x: CGFloat) -> CGFloat {
        guard viewportWidth > 0 else { return 0 }
        if x < edgeZone {
            return -min((edgeZone - x) / edgeZone, 1)
        }
        if x > viewportWidth - edgeZone {
            return min((x - (viewportWidth - edgeZone)) / edgeZone, 1)
        }
        return 0
    }

    private func clampedOffset(_ offset: CGFloat) -> CGFloat {
        guard let current = frames[selection],
              let first = options.first.flatMap({ frames[$0] }),
              let last = options.last.flatMap({ frames[$0] }) else { return 0 }
        return min(max(offset, first.midX - current.midX), last.midX - current.midX)
    }

    private func interpolatedWidth(at center: CGFloat) -> CGFloat? {
        let segments = options.compactMap { frames[$0] }
        guard let first = segments.first, let last = segments.last else { return nil }
        if center <= first.midX { return first.width }
        if center >= last.midX { return last.width }
        for (a, b) in zip(segments, segments.dropFirst()) where center <= b.midX {
            let t = (center - a.midX) / (b.midX - a.midX)
            return a.width + (b.width - a.width) * t
        }
        return last.width
    }

    private func snapToNearest() {
        guard let frame = indicatorFrame else { return }
        let target = options.min { a, b in
            abs((frames[a]?.midX ?? .infinity) - frame.midX) < abs((frames[b]?.midX ?? .infinity) - frame.midX)
        }
        withAnimation(spring) {
            if let target { selection = target }
            dragOffset = 0
        }
    }

    private func labelText(_ option: StatusEnum) -> some View {
        Text(option.toString())
            .font(.system(size: 13, weight: .medium))
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
    }

    private func label(for option: StatusEnum) -> some View {
        Button {
            selection = option
        } label: {
            labelText(option)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .named(space))
        } action: { newFrame in
            if frames[option] != newFrame { frames[option] = newFrame }
        }
    }

    // Measured in the scroll view's viewport space so the finger position stays meaningful while content scrolls.
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .scrollView)
            .onChanged { value in
                guard let frame = frames[selection] else { return }
                if !isDragging {
                    withAnimation(pressAnimation) { isDragging = true }
                    hasMoved = false
                    grabOffset = (value.startLocation.x - originX) - frame.midX
                }
                fingerX = value.location.x
                if !hasMoved, abs(value.translation.width) > 4 {
                    hasMoved = true
                }
                updateDrag()
            }
            .onEnded { _ in
                withAnimation(spring) { isDragging = false }
                hasMoved = false
                edgeVelocity = 0
                snapToNearest()
            }
    }

    private var labelsLayer: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                label(for: option)
            }
        }
        .padding(lensPad)
        .modifier(LensRefraction(rect: lensFrame ?? .zero, strength: expansion, pad: lensPad))
        .padding(-lensPad)
    }

    @ViewBuilder
    private var solidIndicator: some View {
        if let frame = indicatorFrame {
            labelText(selection)
                .frame(width: frame.width, height: frame.height)
                .background(Capsule().fill(colorScheme == .light ? .white : Color(.systemGray2)))
                .offset(x: frame.minX, y: frame.minY)
                .opacity(isActive ? 0 : 1)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var indicatorOverlay: some View {
        ZStack(alignment: .topLeading) {
            if let frame = lensFrame {
                Color.clear
                    .glassEffect(isActive ? .clear : .identity, in: Capsule())
                    .opacity(isActive ? dragGlassOpacity : 0)
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
                    .allowsHitTesting(false)
            }
            if let frame = indicatorFrame {
                Color.clear
                    .contentShape(Capsule())
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
                    .highPriorityGesture(dragGesture)
            }
        }
    }

    var body: some View {
        labelsLayer
            .overlay(alignment: .topLeading) { indicatorOverlay }
            .overlay(alignment: .topLeading) { solidIndicator }
            .background {
                PressureObserver(
                    hitFrame: isEnabled ? indicatorFrame : nil,
                    onBegan: { value in
                        withAnimation(pressAnimation) {
                            pressure = value
                            isPressed = true
                        }
                    },
                    onChanged: { value in
                        withAnimation(pressAnimation) { pressure = value }
                    },
                    onEnded: {
                        withAnimation(spring) {
                            isPressed = false
                            pressure = 0
                        }
                    }
                )
            }
            .coordinateSpace(.named(space))
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.frame(in: .scrollView).minX
            } action: { originX = $0 }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.bounds(of: .scrollView)?.width ?? 0
            } action: { viewportWidth = $0 }
            .task(id: autoScrollDirection) { @MainActor in
                guard autoScrollDirection != 0 else { return }
                while !Task.isCancelled {
                    onAutoScroll?(edgeVelocity * maxAutoScrollSpeed)
                    do { try await Task.sleep(for: .milliseconds(16)) } catch { break }
                    updateDrag()
                }
            }
            .animation(spring, value: selection)
            .padding(3)
    }
}

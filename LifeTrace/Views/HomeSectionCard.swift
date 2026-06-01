import SwiftUI

struct HomeSectionCard<Accessory: View, Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme

    let title: String
    let systemImage: String
    let accentColor: Color?
    let accessory: Accessory
    let content: Content

    init(
        title: String,
        systemImage: String,
        accentColor: Color? = nil,
        @ViewBuilder accessory: () -> Accessory,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.systemImage = systemImage
        self.accentColor = accentColor
        self.accessory = accessory()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: systemImage)
                        .font(AppTypography.sectionIcon)
                        .foregroundStyle(accentColor ?? Color.primary.opacity(0.42))
                        .frame(width: 24, height: 24)
                    Text(title)
                        .font(AppTypography.sectionTitle)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }

                Spacer()

                accessory
                    .frame(minWidth: 44, minHeight: 32, alignment: .center)
            }
            .frame(height: 32)
            .padding(.leading, 1)
            .zIndex(2)

            content
                .zIndex(1)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .nativeSolidCard()
        .overlay {
            RoundedRectangle(cornerRadius: DesignTokens.largeCornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            .black.opacity(sideLightingOpacity),
                            .clear,
                            .white.opacity(sideLightingOpacity)
                        ],
                        startPoint: .bottomLeading,
                        endPoint: .topTrailing
                    )
                )
                .allowsHitTesting(false)
        }
    }

    private var sideLightingOpacity: Double {
        colorScheme == .dark ? AppTuning.homeSectionDarkSideLightingOpacity : AppTuning.homeSectionLightSideLightingOpacity
    }
}

extension HomeSectionCard where Accessory == EmptyView {
    init(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title: title,
            systemImage: systemImage,
            accessory: { EmptyView() },
            content: content
        )
    }
}

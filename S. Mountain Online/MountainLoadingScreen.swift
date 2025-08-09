import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct MountainLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        MountainProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct MountainBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct MountainProgressBar: View {
    let value: Double
    @State private var shimmerOffset: CGFloat = -1.0

    var body: some View {
        GeometryReader { geometry in
            mountainProgressContainer(in: geometry)
        }
    }

    private func mountainProgressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            mountainBackground(height: geometry.size.height)
            mountainProgress(in: geometry)
            mountainPeaks(in: geometry)
        }
        .onAppear {
            withAnimation(Animation.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                shimmerOffset = 1.0
            }
        }
    }

    private func mountainBackground(height: CGFloat) -> some View {
        // Фон в виде горного хребта
        ZStack {
            // Основной фон
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#2C3E50"), Color(hex: "#34495E"), Color(hex: "#2C3E50"),
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: height)

            // Горные пики на фоне
            Path { path in
                let peakHeight = height * 0.4
                let peakWidth = height * 0.8
                for i in 0..<5 {
                    let x = CGFloat(i) * peakWidth
                    path.move(to: CGPoint(x: x, y: height))
                    path.addLine(to: CGPoint(x: x + peakWidth / 2, y: height - peakHeight))
                    path.addLine(to: CGPoint(x: x + peakWidth, y: height))
                }
            }
            .fill(Color(hex: "#1A252F").opacity(0.6))
        }
        .overlay(
            RoundedRectangle(cornerRadius: height / 3)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color(hex: "#4A90E2"), Color(hex: "#357ABD")]),
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: Color.black.opacity(0.3), radius: 4, y: 2)
    }

    private func mountainProgress(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной прогресс с горным градиентом
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#87CEEB"),  // Sky blue
                            Color(hex: "#4682B4"),  // Steel blue
                            Color(hex: "#2F4F4F"),  // Dark slate gray
                            Color(hex: "#708090"),  // Slate gray
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height)

            // Снежные вершины
            if width > height * 0.5 {
                Path { path in
                    let peakCount = max(1, Int(width / (height * 0.6)))
                    let peakWidth = width / CGFloat(peakCount)

                    for i in 0..<peakCount {
                        let x = CGFloat(i) * peakWidth
                        let peakHeight = height * 0.3

                        path.move(to: CGPoint(x: x, y: height))
                        path.addLine(to: CGPoint(x: x + peakWidth / 2, y: height - peakHeight))
                        path.addLine(to: CGPoint(x: x + peakWidth, y: height))
                        path.closeSubpath()
                    }
                }
                .fill(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: height / 3))
            }

            // Мерцающий эффект
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.white.opacity(0.4),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height)
                .offset(x: shimmerOffset * width)
                .clipShape(RoundedRectangle(cornerRadius: height / 3))
        }
        .clipShape(RoundedRectangle(cornerRadius: height / 3))
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func mountainPeaks(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        // Добавляем маленькие горные пики поверх прогресса
        return HStack(spacing: height * 0.1) {
            ForEach(0..<3, id: \.self) { _ in
                Triangle()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: height * 0.15, height: height * 0.2)
            }
            Spacer()
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: height / 3))
        .opacity(width > height ? 1 : 0)
    }
}

// Вспомогательная структура для треугольников (горных пиков)
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Превью

#Preview("Vertical") {
    MountainLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    MountainLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}

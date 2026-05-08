import SwiftUI

struct ContentView: View {
    @StateObject private var camera = SilentCameraManager()
    @StateObject private var interstitialAd = InterstitialAdManager()
    @State private var showLastPhoto = false

    var body: some View {
        ZStack {
            AppTheme.darkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top ad banner
                BannerAdView(adUnitID: "ca-app-pub-9404799280370656/9016111786")
                    .frame(height: 50)

                // Top HUD bar
                HUDBarView(photoCount: camera.photoCount, zoom: camera.currentZoom)

                // Camera preview
                ZStack {
                    CameraPreviewView(session: camera.session)
                        .ignoresSafeArea(edges: .horizontal)

                    // Night vision scanline overlay
                    ScanlineOverlay()

                    // Corner brackets (spy targeting)
                    TargetBrackets()

                    // Silent flash
                    if camera.showFlash {
                        AppTheme.neonGreen.opacity(0.3)
                            .ignoresSafeArea()
                            .transition(.opacity)
                    }

                    // Zoom gesture
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    camera.setZoom(value)
                                }
                        )
                }

                // Bottom controls
                ControlBarView(
                    camera: camera,
                    showLastPhoto: $showLastPhoto
                )

                // Bottom ad banner
                BannerAdView(adUnitID: "ca-app-pub-9404799280370656/9488708900")
                    .frame(height: 50)
            }
        }
        .onAppear {
            camera.setupCamera()
        }
        .sheet(isPresented: $showLastPhoto) {
            if let image = camera.lastCapturedImage {
                PhotoPreviewView(image: image)
            }
        }
    }
}

// MARK: - HUD Bar
struct HUDBarView: View {
    let photoCount: Int
    let zoom: CGFloat

    var body: some View {
        HStack {
            // Status indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(AppTheme.neonGreen)
                    .frame(width: 8, height: 8)
                Text("STEALTH MODE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.neonGreen)
            }

            Spacer()

            Text("\(String(format: "%.1f", zoom))x")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(AppTheme.textSecondary)

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "photo.fill")
                    .font(.system(size: 10))
                Text("\(photoCount)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
            }
            .foregroundColor(AppTheme.neonGreen)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(AppTheme.cardBg)
    }
}

// MARK: - Scanline Overlay
struct ScanlineOverlay: View {
    @State private var offset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(AppTheme.scanLine)
                .frame(height: 2)
                .offset(y: offset)
                .onAppear {
                    withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                        offset = geo.size.height
                    }
                }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Target Brackets
struct TargetBrackets: View {
    var body: some View {
        GeometryReader { geo in
            let size: CGFloat = 40
            let pad: CGFloat = 24
            let color = AppTheme.neonGreen.opacity(0.6)

            // Top-left
            BracketCorner(rotation: 0)
                .position(x: pad + size/2, y: pad + size/2)

            // Top-right
            BracketCorner(rotation: 90)
                .position(x: geo.size.width - pad - size/2, y: pad + size/2)

            // Bottom-left
            BracketCorner(rotation: 270)
                .position(x: pad + size/2, y: geo.size.height - pad - size/2)

            // Bottom-right
            BracketCorner(rotation: 180)
                .position(x: geo.size.width - pad - size/2, y: geo.size.height - pad - size/2)
        }
        .allowsHitTesting(false)
    }
}

struct BracketCorner: View {
    let rotation: Double

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 20, y: 0))
        }
        .stroke(AppTheme.neonGreen.opacity(0.6), lineWidth: 2)
        .frame(width: 20, height: 20)
        .rotationEffect(.degrees(rotation))
    }
}

// MARK: - Control Bar
struct ControlBarView: View {
    @ObservedObject var camera: SilentCameraManager
    @Binding var showLastPhoto: Bool

    var body: some View {
        HStack(spacing: 0) {
            // Last photo thumbnail
            Button {
                if camera.lastCapturedImage != nil {
                    showLastPhoto = true
                }
            } label: {
                if let img = camera.lastCapturedImage {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(AppTheme.neonGreen.opacity(0.5), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AppTheme.cardLight)
                        .frame(width: 48, height: 48)
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(AppTheme.textSecondary)
                        )
                }
            }
            .frame(maxWidth: .infinity)

            // Shutter button
            Button {
                camera.capturePhoto()
                if camera.photoCount % 5 == 0 {
                    interstitialAd.showAd()
                }
            } label: {
                ZStack {
                    // Outer ring
                    Circle()
                        .stroke(AppTheme.neonGreen, lineWidth: 3)
                        .frame(width: 72, height: 72)

                    // Cat paw icon
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 28))
                        .foregroundColor(AppTheme.neonGreen)
                }
            }
            .frame(maxWidth: .infinity)

            // Camera switch
            Button {
                camera.switchCamera()
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera.fill")
                    .font(.system(size: 22))
                    .foregroundColor(AppTheme.neonGreen)
                    .frame(width: 48, height: 48)
                    .background(AppTheme.cardLight)
                    .clipShape(Circle())
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 16)
        .background(AppTheme.cardBg)
    }
}

// MARK: - Photo Preview
struct PhotoPreviewView: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppTheme.darkBg.ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(AppTheme.neonGreen)
                    }
                    .padding()
                }

                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()

                Text("MISSION CAPTURED")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(AppTheme.neonGreen)
                    .padding(.bottom, 32)
            }
        }
    }
}

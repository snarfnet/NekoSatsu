import SwiftUI

struct ContentView: View {
    @StateObject private var camera = SilentCameraManager()
    @StateObject private var interstitialAd = InterstitialAdManager()
    @State private var showLastPhoto = false

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                BannerAdView(adUnitID: "ca-app-pub-9404799280370656/9016111786")
                    .frame(height: 50)
                    .background(AppTheme.midnight)

                HUDBarView(photoCount: camera.photoCount, zoom: camera.currentZoom, isReady: camera.isCameraReady)

                ZStack {
                    CameraPreviewView(session: camera.session)
                        .ignoresSafeArea(edges: .horizontal)

                    Image("neko-hud")
                        .resizable()
                        .scaledToFill()
                        .opacity(camera.isCameraReady ? 0 : 0.55)
                        .allowsHitTesting(false)

                    QuietVignette()
                    ScanlineOverlay()
                    TargetBrackets()
                    CalmMeter(photoCount: camera.photoCount)

                    if camera.showFlash {
                        AppTheme.mint.opacity(0.24)
                            .ignoresSafeArea()
                            .transition(.opacity)
                    }

                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            MagnificationGesture()
                                .onChanged { value in
                                    camera.setZoom(value)
                                }
                        )
                }
                .overlay(alignment: .topLeading) {
                    CameraHintCard()
                        .padding(.top, 14)
                        .padding(.leading, 16)
                }

                ControlBarView(camera: camera, showLastPhoto: $showLastPhoto, interstitialAd: interstitialAd)

                BannerAdView(adUnitID: "ca-app-pub-9404799280370656/9488708900")
                    .frame(height: 50)
                    .background(AppTheme.midnight)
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

struct HUDBarView: View {
    let photoCount: Int
    let zoom: CGFloat
    let isReady: Bool

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 7) {
                Circle()
                    .fill(isReady ? AppTheme.mint : AppTheme.amber)
                    .frame(width: 8, height: 8)
                    .shadow(color: isReady ? AppTheme.mint : AppTheme.amber, radius: 6)
                Text(isReady ? "SILENT READY" : "CAMERA WAKING")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(isReady ? AppTheme.mint : AppTheme.amber)
            }

            Spacer()

            Label("\(String(format: "%.1f", zoom))x", systemImage: "scope")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(AppTheme.textSecondary)

            Spacer()

            Label("\(photoCount)", systemImage: "photo.fill")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(AppTheme.mint)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .overlay(Rectangle().fill(AppTheme.border).frame(height: 1), alignment: .bottom)
    }
}

struct CameraHintCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("ねこを起こさない撮影", systemImage: "moon.zzz.fill")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
            Text("シャッター音なし / フラッシュなし")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(AppTheme.panel.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.border, lineWidth: 1))
    }
}

struct QuietVignette: View {
    var body: some View {
        LinearGradient(
            colors: [.black.opacity(0.35), .clear, .black.opacity(0.55)],
            startPoint: .top,
            endPoint: .bottom
        )
        .allowsHitTesting(false)
    }
}

struct ScanlineOverlay: View {
    @State private var offset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(
                    LinearGradient(colors: [.clear, AppTheme.scanLine, .clear], startPoint: .leading, endPoint: .trailing)
                )
                .frame(height: 2)
                .shadow(color: AppTheme.mint.opacity(0.5), radius: 8)
                .offset(y: offset)
                .onAppear {
                    withAnimation(.linear(duration: 3.2).repeatForever(autoreverses: false)) {
                        offset = geo.size.height
                    }
                }
        }
        .allowsHitTesting(false)
    }
}

struct TargetBrackets: View {
    var body: some View {
        GeometryReader { geo in
            let size: CGFloat = 54
            let pad: CGFloat = 26

            BracketCorner(rotation: 0)
                .position(x: pad + size / 2, y: pad + size / 2)
            BracketCorner(rotation: 90)
                .position(x: geo.size.width - pad - size / 2, y: pad + size / 2)
            BracketCorner(rotation: 270)
                .position(x: pad + size / 2, y: geo.size.height - pad - size / 2)
            BracketCorner(rotation: 180)
                .position(x: geo.size.width - pad - size / 2, y: geo.size.height - pad - size / 2)
        }
        .allowsHitTesting(false)
    }
}

struct BracketCorner: View {
    let rotation: Double

    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 28))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 28, y: 0))
        }
        .stroke(AppTheme.mint.opacity(0.78), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        .frame(width: 28, height: 28)
        .shadow(color: AppTheme.mint.opacity(0.45), radius: 7)
        .rotationEffect(.degrees(rotation))
    }
}

struct CalmMeter: View {
    let photoCount: Int

    var body: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                VStack(spacing: 6) {
                    Image(systemName: "pawprint.fill")
                        .foregroundColor(AppTheme.amber)
                    Text("静音")
                        .font(.system(size: 11, weight: .black))
                    Text("\(photoCount)枚")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundColor(AppTheme.textPrimary)
                .padding(12)
                .background(AppTheme.panel.opacity(0.72))
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(AppTheme.border, lineWidth: 1))
                .padding(.trailing, 16)
                .padding(.bottom, 18)
            }
        }
        .allowsHitTesting(false)
    }
}

struct ControlBarView: View {
    @ObservedObject var camera: SilentCameraManager
    @Binding var showLastPhoto: Bool
    @ObservedObject var interstitialAd: InterstitialAdManager

    var body: some View {
        HStack(spacing: 0) {
            Button {
                if camera.lastCapturedImage != nil {
                    showLastPhoto = true
                }
            } label: {
                if let img = camera.lastCapturedImage {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 54, height: 54)
                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(AppTheme.mint.opacity(0.55), lineWidth: 1))
                } else {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .fill(AppTheme.panelSoft)
                        .frame(width: 54, height: 54)
                        .overlay(Image(systemName: "photo.on.rectangle").foregroundColor(AppTheme.textSecondary))
                }
            }
            .frame(maxWidth: .infinity)

            Button {
                let nextCount = camera.photoCount + 1
                camera.capturePhoto()
                if nextCount % 5 == 0 {
                    interstitialAd.showAd()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(AppTheme.midnight)
                        .frame(width: 84, height: 84)
                    Circle()
                        .stroke(LinearGradient(colors: [AppTheme.mint, AppTheme.amber], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 4)
                        .frame(width: 78, height: 78)
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 31, weight: .black))
                        .foregroundColor(AppTheme.mint)
                }
                .shadow(color: AppTheme.mint.opacity(0.24), radius: 18)
            }
            .frame(maxWidth: .infinity)

            Button {
                camera.switchCamera()
            } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera.fill")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(AppTheme.mint)
                    .frame(width: 54, height: 54)
                    .background(AppTheme.panelSoft)
                    .clipShape(Circle())
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 16)
        .background(AppTheme.panel.opacity(0.95))
        .overlay(Rectangle().fill(AppTheme.border).frame(height: 1), alignment: .top)
    }
}

struct PhotoPreviewView: View {
    let image: UIImage
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppTheme.backgroundGradient.ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("保存した1枚")
                            .font(.system(size: 22, weight: .black, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("ねこを起こさず撮影できました")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(AppTheme.mint)
                    }
                }
                .padding()

                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(AppTheme.border, lineWidth: 1))
                    .padding(.horizontal)

                Spacer()
            }
        }
    }
}

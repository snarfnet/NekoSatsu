import GoogleMobileAds
import UIKit

class InterstitialAdManager: NSObject, ObservableObject, GADFullScreenContentDelegate {
    private var interstitial: GADInterstitialAd?
    private let adUnitID = "ca-app-pub-9404799280370656/1109251898"

    override init() {
        super.init()
        loadAd()
    }

    func loadAd() {
        GADInterstitialAd.load(withAdUnitID: adUnitID, request: GADRequest()) { [weak self] ad, error in
            if let error {
                print("Interstitial load failed: \(error.localizedDescription)")
                return
            }
            self?.interstitial = ad
            self?.interstitial?.fullScreenContentDelegate = self
        }
    }

    func showAd() {
        guard let interstitial,
              let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = windowScene.windows.first?.rootViewController else { return }
        interstitial.present(fromRootViewController: root)
    }

    func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
        loadAd()
    }
}

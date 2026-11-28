import Foundation
import UIKit
import AppTrackingTransparency
import TuckawayCore
#if canImport(GoogleMobileAds)
import GoogleMobileAds
#endif
#if canImport(UserMessagingPlatform)
import UserMessagingPlatform
#endif

/// AdMob wrapper. Policy decisions (when an ad may appear) live in TuckawayCore.AdPolicy and
/// are unit-tested; this class only loads/presents ads and handles consent.
///
/// * Consent: Google UMP (GDPR/US state privacy) runs first; then, only if UMP allows ads,
///   the App Tracking Transparency prompt. Declining keeps ads non-personalised.
/// * Content: max ad rating "G" (general audiences).
/// * Offline: nothing is loaded or shown.
@MainActor
@Observable
final class AdService {
    /// Google's public test ad unit ids (safe for development). Replace for release:
    /// see Docs/MONETIZATION_SETUP.md.
    struct Units {
        var interstitial = "ca-app-pub-3940256099942544/4411468910"
        var rewarded = "ca-app-pub-3940256099942544/1712485313"
    }

    var units = Units()
    private(set) var canRequestAds = false
    private(set) var rewardedReady = false
    private(set) var interstitialReady = false
    private var started = false
    let policy = AdPolicy()

    #if canImport(GoogleMobileAds)
    @ObservationIgnored private var interstitial: GADInterstitialAd?
    @ObservationIgnored private var rewarded: GADRewardedAd?
    #endif

    /// Runs consent then initialises the SDK. Safe to call repeatedly.
    func start(online: Bool) {
        guard !started, online else { return }
        started = true
        #if canImport(UserMessagingPlatform)
        let params = UMPRequestParameters()
        params.tagForUnderAgeOfConsent = false
        UMPConsentInformation.sharedInstance.requestConsentInfoUpdate(with: params) { [weak self] _ in
            Task { @MainActor in
                guard let root = Self.rootViewController() else { self?.finishConsent(); return }
                UMPConsentForm.loadAndPresentIfRequired(from: root) { _ in
                    Task { @MainActor in self?.finishConsent() }
                }
            }
        }
        #else
        finishConsent()
        #endif
    }

    private func finishConsent() {
        #if canImport(UserMessagingPlatform)
        canRequestAds = UMPConsentInformation.sharedInstance.canRequestAds
        #else
        canRequestAds = true
        #endif
        guard canRequestAds else { return }
        if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
            ATTrackingManager.requestTrackingAuthorization { _ in
                Task { @MainActor in self.initialiseSDK() }
            }
        } else {
            initialiseSDK()
        }
    }

    private func initialiseSDK() {
        #if canImport(GoogleMobileAds)
        GADMobileAds.sharedInstance().requestConfiguration.maxAdContentRating = .general
        GADMobileAds.sharedInstance().start { [weak self] _ in
            Task { @MainActor in
                self?.loadInterstitial()
                self?.loadRewarded()
            }
        }
        #endif
    }

    /// Whether the player may revisit their consent choices (Settings > Privacy).
    var privacyOptionsRequired: Bool {
        #if canImport(UserMessagingPlatform)
        return UMPConsentInformation.sharedInstance.privacyOptionsRequirementStatus == .required
        #else
        return false
        #endif
    }

    func presentPrivacyOptions() {
        #if canImport(UserMessagingPlatform)
        guard let root = Self.rootViewController() else { return }
        UMPConsentForm.presentPrivacyOptionsForm(from: root) { [weak self] _ in
            Task { @MainActor in self?.canRequestAds = UMPConsentInformation.sharedInstance.canRequestAds }
        }
        #endif
    }

    private func loadInterstitial() {
        #if canImport(GoogleMobileAds)
        guard canRequestAds else { return }
        GADInterstitialAd.load(withAdUnitID: units.interstitial, request: GADRequest()) { [weak self] ad, _ in
            Task { @MainActor in
                self?.interstitial = ad
                self?.interstitialReady = ad != nil
            }
        }
        #endif
    }

    private func loadRewarded() {
        #if canImport(GoogleMobileAds)
        guard canRequestAds else { return }
        GADRewardedAd.load(withAdUnitID: units.rewarded, request: GADRequest()) { [weak self] ad, _ in
            Task { @MainActor in
                self?.rewarded = ad
                self?.rewardedReady = ad != nil
            }
        }
        #endif
    }

    /// Shows an interstitial only if `decision == .show`. Returns whether one was shown.
    @discardableResult
    func showInterstitial(_ decision: AdPolicy.Decision) -> Bool {
        guard decision == .show else { return false }
        #if canImport(GoogleMobileAds)
        guard let ad = interstitial, let root = Self.rootViewController() else { return false }
        ad.present(fromRootViewController: root)
        interstitial = nil
        interstitialReady = false
        loadInterstitial()
        return true
        #else
        return false
        #endif
    }

    /// Shows a rewarded ad; `onReward` runs only if the player earned the reward.
    func showRewarded(onReward: @escaping @MainActor () -> Void) -> Bool {
        #if canImport(GoogleMobileAds)
        guard let ad = rewarded, let root = Self.rootViewController() else { return false }
        ad.present(fromRootViewController: root) {
            Task { @MainActor in onReward() }
        }
        rewarded = nil
        rewardedReady = false
        loadRewarded()
        return true
        #else
        return false
        #endif
    }

    static func rootViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        var top = scene?.windows.first { $0.isKeyWindow }?.rootViewController
        while let presented = top?.presentedViewController { top = presented }
        return top
    }
}

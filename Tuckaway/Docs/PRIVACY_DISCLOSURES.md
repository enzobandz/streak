# Privacy disclosures (App Store "App Privacy" answers)

These answers reflect the code in this repository **with the Google Mobile Ads SDK enabled**.
Re-check Google's current disclosure guide (https://developers.google.com/admob/ios/privacy/data-disclosure)
before submitting, because SDK behaviour can change between versions.

## Tuckaway's own code
* Collects nothing off-device. Gameplay statistics stay in the local save file.
* No accounts, no sign-in (Game Center is Apple's optional service).
* No contacts, location, photos, microphone, camera, health or advertising identifiers accessed by our code.
* Privacy manifest (`App/Tuckaway/Resources/PrivacyInfo.xcprivacy`): no tracking, no collected data types, no required-reason APIs.

## Third-party: Google Mobile Ads (AdMob) + User Messaging Platform
Per Google's published guidance, typical answers are:

| Data type | Collected | Linked to user | Used for tracking | Purposes |
|---|---|---|---|---|
| Identifiers → Device ID (IDFA, only with ATT permission; IDFV) | Yes | No | Yes (IDFA only, with permission) | Third-party advertising, Analytics |
| Usage Data → Product Interaction | Yes | No | Yes | Third-party advertising, Analytics |
| Usage Data → Advertising Data | Yes | No | Yes | Third-party advertising, Analytics |
| Diagnostics → Crash Data / Performance Data | Yes | No | No | Analytics, App Functionality |
| Location → Coarse Location (derived from IP) | Yes | No | Yes | Third-party advertising, Analytics |

* "Tracking": **Yes** (because AdMob may use the IDFA when the player allows ATT). If you ship
  without AdMob (or with ads disabled), answer "Data Not Collected".
* ATT prompt text: Info.plist `NSUserTrackingUsageDescription` (localized in InfoPlist.xcstrings).

## Apple services
Game Center and StoreKit are Apple services; Apple's own privacy policy covers them.

## Age rating guidance
* No violence, no user-generated content, no chat, no web browsing, no gambling, no real-money
  rewards. Ads limited to "G" content.
* Expected age rating: **4+** (answer "None" to all content descriptors). With third-party ads,
  App Store Connect asks whether the app contains ads: answer **Yes**.
* Not designed for the Kids category (ads use personalised targeting when permitted). If you
  want the Kids category, disable personalised ads and follow Guideline 1.3.

## Export compliance
The app uses only Apple-provided HTTPS (via SDKs) and no custom encryption:
`ITSAppUsesNonExemptEncryption = NO` is set in Info.plist.

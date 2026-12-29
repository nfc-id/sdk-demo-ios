# Amparo ID SDK for iOS – Demo

Sample SwiftUI app showing how to integrate the Amparo ID identity verification SDK (`sdk.xcframework`).

> [!IMPORTANT]
> **The way the SDK is presented has changed in the iOS 27 build.**
> `AmparoWrapper` must now be presented modally with `.fullScreenCover`, instead of being pushed onto a `NavigationStack`.
> If your app already uses the SDK, go to [Migrating an existing integration](#migrating-an-existing-integration).

## Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Migrating an existing integration](#migrating-an-existing-integration)
- [Configuration reference](#configuration-reference)
- [Troubleshooting](#troubleshooting)

## Requirements

| | |
|---|---|
| Xcode | 27 (Swift 6.4), the version the framework was built with |
| Minimum iOS version | 16.4 |
| Device | A physical iPhone with NFC. The app builds for the simulator, but NFC reading is not available there |
| Credentials | API key, base URL, keys and encoded certificate, supplied to you by the Amparo ID team |

## Installation

### 1. Add the framework

Copy [`fd/Frameworks/sdk.xcframework`](fd/Frameworks/sdk.xcframework) into your project and set it to **Embed & Sign** under *Target > General > Frameworks, Libraries, and Embedded Content*.

### 2. Add the package dependencies

Add these packages with Swift Package Manager (*File > Add Package Dependencies…*). The versions are the ones used by the demo's Xcode project.

| Package | Version rule | Products |
|---|---|---|
| [lottie-spm](https://github.com/airbnb/lottie-spm.git) | Up to next major from 4.5.1 | `Lottie` |
| [DeviceKit](https://github.com/devicekit/DeviceKit.git) | Up to next major from 5.6.0 | `DeviceKit` |
| [MRZScanner](https://github.com/romanmazeev/MRZScanner.git) | Exactly 1.0.0 | `MRZScanner` |
| [MRZParser](https://github.com/romanmazeev/MRZParser) | Exactly 1.1.4 | `MRZParser` |
| [Alamofire](https://github.com/Alamofire/Alamofire.git) | Up to next major from 5.10.2 | `Alamofire` |
| [BottomSheet](https://github.com/lucaszischka/BottomSheet) | Up to next major from 3.1.1 | `BottomSheet` |
| [KeychainAccess](https://github.com/kishikawakatsumi/KeychainAccess) | Branch `master` | `KeychainAccess` |
| [NFCPassportReader](https://github.com/nfc-id/NFCPassportReader) (nfc-id fork) | Branch `main` | `NFCPassportReader` |
| [swiftui-cached-async-image](https://github.com/lorenzofiamingo/swiftui-cached-async-image) | Up to next major from 2.1.1 | `CachedAsyncImage` |
| [TrustKit](https://github.com/datatheorem/TrustKit) | Up to next major from 3.0.5 | `TrustKit`, `TrustKitStatic` |
| [amplify-ui-swift-liveness](https://github.com/aws-amplify/amplify-ui-swift-liveness) | Exactly 1.4.4 | `FaceLiveness` |

### 3. Set up permissions and capabilities

Add the **Near Field Communication Tag Reading** capability to your target. Your entitlements file must contain:

```xml
<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>TAG</string>
</array>
```

Add the following to your `Info.plist`, with usage descriptions suited to your app:

```xml
<key>NFCReaderUsageDescription</key>
<string>This app uses NFC to read your identity document</string>
<key>NSCameraUsageDescription</key>
<string>This app uses the camera to read your identity document</string>
<key>com.apple.developer.nfc.readersession.iso7816.select-identifiers</key>
<array>
    <string>A0000002471001</string>
    <string>A0000002472001</string>
    <string>00000000000000</string>
</array>
```

Also copy the `AmparoFonts` array from the demo's [`Info.plist`](fd/Info.plist).

## Usage

Integration takes three steps: initialize, configure and present.

### 1. Initialize the SDK at launch

```swift
import SwiftUI
import sdk

@main
struct MyApp: App {
    init() {
        AmparoId.amaparoInit()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
```

> The method name really is spelled `amaparoInit`.

### 2. Configure the SDK

Do this before presenting the flow. Never commit real credentials to source control.

```swift
func configureAmparoId() -> String {
    let config = AmparoIdConfig(
        sdkApiKey: "APIKEY",
        baseUrl: "BASEURL",
        ksmKey: "KSM",
        skmKey: "SKM",
        eCert: "ENCODED CERT",
        resultCallback: { result in
            print("Verification result: \(result)")
        }
    )

    // Optional settings
    config.defaultCountry = "URY"
    config.mainColor = Color(red: 0.0047, green: 0.847, blue: 0.44)

    AmparoId.setConfig(config: config)
    return AmparoId.amparoCheck()
}
```

See the [configuration reference](#configuration-reference) for all the settings.

### 3. Present the flow

Present `AmparoWrapper` in a `.fullScreenCover` driven by an `[Int]` array:

- **Array not empty:** the flow is on screen.
- **Array empty:** the flow is closed.

```swift
import SwiftUI
import sdk

struct ContentView: View {
    let sdkCheck = configureAmparoId()
    @State private var amparoPath: [Int] = []

    var body: some View {
        Button("Verify identity") {
            amparoPath = [1]
        }
        .fullScreenCover(
            isPresented: Binding(
                get: { !amparoPath.isEmpty },
                set: { if !$0 { amparoPath = [] } }
            )
        ) {
            AmparoWrapper(step: 1, path: $amparoPath)
        }
    }
}
```

The complete working version is in [`fd/ContentView.swift`](fd/ContentView.swift).

## Migrating an existing integration

Only the **presentation** changes. `AmparoId.amaparoInit()`, `AmparoIdConfig`, `AmparoId.setConfig(config:)` and the `AmparoWrapper(step:path:)` initializer are used exactly as before.

| | Before | Now |
|---|---|---|
| Presentation | Pushed onto a `NavigationStack` | Modal, with `.fullScreenCover` |
| Declared with | `.navigationDestination(for: Int.self)` | `.fullScreenCover(isPresented:)` |
| `step` | Value received from the destination | `1` |
| `path` | The path of the `NavigationStack` | An `[Int]` state used only by the SDK |

### Before

```swift
@State private var path: [Int] = []

var body: some View {
    NavigationStack(path: $path) {
        VStack {
            Button("Verify identity") {
                path.append(1)
            }
        }
        .navigationDestination(for: Int.self) { value in
            AmparoWrapper(step: value, path: $path)
        }
    }
}
```

### Now

```swift
@State private var path: [Int] = []

var body: some View {
    VStack {
        Button("Verify identity") {
            path.append(1)
        }
    }
    .fullScreenCover(
        isPresented: Binding(
            get: { !path.isEmpty },
            set: { if !$0 { path = [] } }
        )
    ) {
        AmparoWrapper(step: 1, path: $path)
    }
}
```

### Steps

1. Build with **Xcode 27**.
2. Replace `sdk.xcframework` with the one in this branch, and check that it is still set to **Embed & Sign**.
3. Compare your package versions with the [dependency table](#2-add-the-package-dependencies).
4. Remove the `.navigationDestination(for: Int.self)` that creates `AmparoWrapper`.
5. Add the `.fullScreenCover` shown above, passing `step: 1`.
6. Remove the `NavigationStack` if it was only there for the SDK. If your app needs it, see the next section.
7. Clean the build folder (*Product > Clean Build Folder*) and test on a physical device: complete the flow once, and close it halfway once. In both cases your app should return to the original screen and be able to open the flow again.

### If your app has its own `NavigationStack`

Keep it, but give the SDK a **separate** state variable. If they share one, pushing any of your own screens would also open the SDK.

```swift
@State private var appPath = NavigationPath()   // your app's navigation
@State private var amparoPath: [Int] = []       // used only by the SDK

var body: some View {
    NavigationStack(path: $appPath) {
        HomeView(onVerify: { amparoPath = [1] })
            // your own .navigationDestination modifiers stay here
    }
    .fullScreenCover(
        isPresented: Binding(
            get: { !amparoPath.isEmpty },
            set: { if !$0 { amparoPath = [] } }
        )
    ) {
        AmparoWrapper(step: 1, path: $amparoPath)
    }
}
```

`HomeView` stands for your own root screen.

## Configuration reference

### Required: `AmparoIdConfig` initializer

| Parameter | Type | Description |
|---|---|---|
| `sdkApiKey` | `String` | Your API key |
| `baseUrl` | `String` | Base URL of the service |
| `ksmKey` | `String` | Key supplied with your credentials |
| `skmKey` | `String` | Key supplied with your credentials |
| `eCert` | `String` | Encoded certificate |
| `resultCallback` | `(AmparoResult) -> Void` | Receives the result of the flow: `.completed` or `.interrupted` |

### Optional: `AmparoIdConfig` properties

| Property | Type | Description |
|---|---|---|
| `defaultCountry` | `String` | Default country as a three-letter code, for example `"URY"` |
| `mainColor` | `Color` | Main color of the SDK's interface |
| `helpMessageTime` | `Double` | Time, in seconds, before the help message appears |
| `timeMessageTitle` | `String?` | Title of the help message |
| `timeMessageCloseButtonText` | `String?` | Text of the button that closes the help message |
| `contactButtonText` | `String?` | Text of the contact button |
| `contactSupport` | `() -> Void` | Action that runs when the user asks for support |

For example, to open a WhatsApp chat from the contact button:

```swift
config.helpMessageTime = 500 // seconds
config.timeMessageTitle = "Need Help?"
config.timeMessageCloseButtonText = "No, thanks"
config.contactButtonText = "Call us"
config.contactSupport = {
    WhatsappConn.openChatWith(phoneNumber: "+56900000000")
}
```

### `AmparoId` methods

| Method | Description |
|---|---|
| `amaparoInit()` | Initializes the SDK. Call it once, at launch |
| `setConfig(config:)` | Applies the configuration. Call it before presenting the flow |
| `amparoCheck()` | Returns a `String` that the demo displays to check the setup |

## Troubleshooting

| Problem | What to check |
|---|---|
| Xcode reports that the module was compiled with a different Swift version | Use Xcode 27. The framework does not include a `.swiftinterface`, so it depends on the compiler version it was built with |
| The app crashes at launch with `Library not loaded: @rpath/sdk.framework/sdk` | Set the framework to **Embed & Sign** |
| Navigation misbehaves inside the flow | Make sure `AmparoWrapper` is in a `.fullScreenCover` and not in a `navigationDestination` or `NavigationLink` |
| The flow opens when you navigate to another screen | Your app and the SDK are sharing the same path. [Use separate state](#if-your-app-has-its-own-navigationstack) |
| The flow does not open again after it closes | The `set` closure of the binding must empty the array |
| NFC reading does not start | Check the NFC capability, the entitlements and the `Info.plist` identifiers, and use a physical device |

## License

Released under the MIT License. See [LICENSE](LICENSE).

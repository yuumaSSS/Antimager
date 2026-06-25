import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // The daily-plan location picker uses the native Google Maps SDK
    // (google_maps_flutter). The API key is NOT committed: it is read from the
    // gitignored Runner/Secrets.plist (key `MAPS_API_KEY`). Copy
    // Secrets.plist.example → Secrets.plist, fill in your key, and add the file
    // to the Runner target in Xcode. Missing key → the map renders blank.
    if let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
       let secrets = NSDictionary(contentsOf: url),
       let key = secrets["MAPS_API_KEY"] as? String,
       !key.isEmpty {
      GMSServices.provideAPIKey(key)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

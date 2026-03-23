import SwiftUI

@main
/// Capstone Project Music Practice Application
struct AllisonApp: App {
    var body: some Scene {
        WindowGroup {
            if #available(iOS 16.0, *) {
                HomeTabs()
            } else {
                // Fallback on earlier versions
            }
        }
    }
}

import UIKit
import Firebase
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
    
    // Handle URL when app is opened from email link
    func application(_ app: UIApplication,
                    open url: URL,
                    options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if Auth.auth().isSignIn(withEmailLink: url.absoluteString) {
            // Get the email from UserDefaults
            guard let email = UserDefaults.standard.string(forKey: "passwordlessEmail") else {
                print("Email not found in UserDefaults")
                return false
            }
            
            // Post notification to handle sign-in
            NotificationCenter.default.post(
                name: NSNotification.Name("PasswordlessSignInLink"),
                object: nil,
                userInfo: ["email": email, "link": url.absoluteString]
            )
            
            return true
        }
        return false
    }
}


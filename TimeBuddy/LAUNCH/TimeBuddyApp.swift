import SwiftUI
import Firebase

@main
struct TimeBuddyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var authManager = AuthManager()
    @State private var showPasswordlessAlert = false
    @State private var passwordlessEmail = ""
    @State private var passwordlessLink = ""
    @StateObject var taskManager = TaskManager()
    @StateObject var focusManager = FocusManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(taskManager)
                .environmentObject(focusManager)
                .environmentObject(authManager)
                .alert("Complete Sign In", isPresented: $showPasswordlessAlert) {
                    Button("Sign In") {
                        completePasswordlessSignIn()
                    }
                    Button("Cancel", role: .cancel) {
                        UserDefaults.standard.removeObject(forKey: "passwordlessEmail")
                    }
                } message: {
                    Text("Tap 'Sign In' to complete your passwordless authentication.")
                }
                .onOpenURL { url in
                    if authManager.checkForPasswordlessSignInLink(url: url) {
                        if let email = UserDefaults.standard.string(forKey: "passwordlessEmail") {
                            handlePasswordlessSignIn(email: email, link: url.absoluteString)
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("PasswordlessSignInLink"))) { notification in
                    if let userInfo = notification.userInfo,
                       let email = userInfo["email"] as? String,
                       let link = userInfo["link"] as? String {
                        handlePasswordlessSignIn(email: email, link: link)
                    }
                }
        }
    }
    
    private func handlePasswordlessSignIn(email: String, link: String) {
        passwordlessEmail = email
        passwordlessLink = link
        showPasswordlessAlert = true
    }
    
    private func completePasswordlessSignIn() {
        authManager.signInWithPasswordlessLink(
            email: passwordlessEmail,
            link: passwordlessLink
        ) { success, error in
            if !success {
                print("Passwordless sign-in failed: \(error ?? "Unknown error")")
            }
        }
    }
}
//struct MainTabView: View {
//    var body: some View {
//        TabView {
//            HomeView()
//                .tabItem {
//                    Label("Home", systemImage: "house")
//                }
//            
//            AccountView()
//                .tabItem {
//                    Label("Account", systemImage: "person")
//                }
//        }
//    }
//}


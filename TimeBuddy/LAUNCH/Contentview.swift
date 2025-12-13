import SwiftUI
import SwiftData

import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var authManager: AuthManager
    
    
    var body: some View {
        Group {
            if authManager.isAuthenticated {
                MainTabView()
            } else if authManager.firebaseUser != nil && !authManager.isEmailVerified {
                // Show verification screen if user exists but email not verified
                EmailVerificationView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authManager.isAuthenticated)
        .animation(.easeInOut, value: authManager.isEmailVerified)
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var focusManager: FocusManager
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Dashboard as main page
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "calendar")
                }
                .tag(0)
            
            // Tasks/Planner
            HomeView()
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }
                .tag(1)
            
            // Focus Mode - NEW!
            FocusModeView()
                .tabItem {
                    Label("Focus", systemImage: focusManager.isTimerRunning ? "timer.circle.fill" : "timer")
                }
                .tag(2)
                .badge(focusManager.isTimerRunning ? "●" : nil)
            
            // Profile
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(3)
        }
        .accentColor(focusManager.isTimerRunning ? .orange : .blue)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthManager())
        .environmentObject(TaskManager())
        .environmentObject(FocusManager())
        .modelContainer(for: Task.self, inMemory: true)
}   

import SwiftUI
import FirebaseAuth

// MARK: - Profile View
struct ProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var taskManager: TaskManager
    
    // Color Scheme - Professional Blue & Purple Gradient
    private let primaryColor = Color(hex: "667eea")
    private let secondaryColor = Color(hex: "764ba2")
    private let accentColor = Color(hex: "4F46E5")
    
    // Sheet presentation states
    @State private var showPrivacyPolicy = false
    @State private var showHelpSupport = false
    @State private var showAbout = false
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header Card
                        profileHeaderCard
                        
                        // Stats Section
                        statsSection
                        
                        // Settings Section
                        settingsSection
                        
                        // About Section
                        aboutSection
                        
                        // Logout Button
                        logoutButton
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showHelpSupport) {
                HelpSupportView()
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
        }
    }
    
    // MARK: - Profile Header Card
    private var profileHeaderCard: some View {
        VStack(spacing: 16) {
            // Profile Avatar with Gradient Border
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [primaryColor, secondaryColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 110, height: 110)
                
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 100, height: 100)
                
                if let user = authManager.currentUser {
                    Text(getInitials(from: user.name))
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [primaryColor, secondaryColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                } else {
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                }
            }
            .shadow(color: primaryColor.opacity(0.3), radius: 20, x: 0, y: 10)
            
            // User Info
            if let user = authManager.currentUser {
                VStack(spacing: 8) {
                    Text(user.name)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(user.email)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    
                    // Member Since Badge
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(primaryColor)
                        Text("Member since Nov 2025")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(primaryColor.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.top, 4)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        HStack(spacing: 12) {
            StatCard(
                icon: "checkmark.circle.fill",
                title: "Completed",
                value: "\(taskManager.completedTasksCount)",
                color: Color.green
            )
            
            StatCard(
                icon: "clock.fill",
                title: "Hours",
                value: String(format: "%.1f", taskManager.totalHoursSpent),
                color: primaryColor
            )
            
            StatCard(
                icon: "flame.fill",
                title: "Streak",
                value: "\(taskManager.currentStreak)",
                color: Color.orange
            )
        }
    }
    
    // MARK: - Settings Section
    private var settingsSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Settings")
            
            VStack(spacing: 0) {
                SettingRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: "Manage your alerts",
                    color: primaryColor
                )
                
                Divider()
                    .padding(.leading, 56)
                
                SettingRow(
                    icon: "moon.fill",
                    title: "Appearance",
                    subtitle: "Light, Dark, or System",
                    color: secondaryColor
                )
                
                Divider()
                    .padding(.leading, 56)
                
                SettingRow(
                    icon: "chart.bar.fill",
                    title: "Analytics",
                    subtitle: "View your productivity",
                    color: accentColor
                )
                
                Divider()
                    .padding(.leading, 56)
                
                Button(action: {
                    showPrivacyPolicy = true
                }) {
                    SettingRow(
                        icon: "lock.fill",
                        title: "Privacy",
                        subtitle: "Data & security settings",
                        color: Color.gray
                    )
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "About")
            
            VStack(spacing: 0) {
                Button(action: {
                    showHelpSupport = true
                }) {
                    SettingRow(
                        icon: "info.circle.fill",
                        title: "Help & Support",
                        subtitle: "Get assistance",
                        color: Color.blue
                    )
                }
                
                Divider()
                    .padding(.leading, 56)
                
                Button(action: {
                    // Rate app action - can be implemented with App Store link
                    if let url = URL(string: "https://apps.apple.com/app/idYOUR_APP_ID") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    SettingRow(
                        icon: "star.fill",
                        title: "Rate TimeBuddy",
                        subtitle: "Share your feedback",
                        color: Color.yellow
                    )
                }
                
                Divider()
                    .padding(.leading, 56)
                
                Button(action: {
                    showAbout = true
                }) {
                    HStack {
                        Image(systemName: "info.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(Color.gray)
                            .frame(width: 40)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("About")
                                .font(.system(size: 16, weight: .medium))
                            Text("Version 1.0.0")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - Logout Button
    private var logoutButton: some View {
        Button(action: {
            authManager.logout()
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 18, weight: .semibold))
                Text("Log Out")
                    .font(.system(size: 18, weight: .semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color.red, Color.red.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: Color.red.opacity(0.3), radius: 10, x: 0, y: 5)
        }
    }
    
    // MARK: - Helper Functions
    private func getInitials(from name: String) -> String {
        let components = name.split(separator: " ")
        if components.count >= 2 {
            let first = components[0].prefix(1)
            let last = components[1].prefix(1)
            return "\(first)\(last)".uppercased()
        } else if let first = components.first {
            return String(first.prefix(2)).uppercased()
        }
        return "NA"
    }
}

// MARK: - Section Header Component
struct SectionHeader: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.horizontal, 4)
    }
}

// MARK: - Stat Card Component
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    @State private var isPressed = false
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
            }
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                    .contentTransition(.numericText())
                
                Text(title)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onTapGesture {
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }
    }
}

// MARK: - Setting Row Component
struct SettingRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    
    var body: some View {
        Button(action: {
            // Action for each setting
        }) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding()
        }
    }
}

// Color extension already defined in LoginView.swift

#Preview {
    ProfileView()
        .environmentObject(AuthManager())
        .environmentObject(TaskManager())
}

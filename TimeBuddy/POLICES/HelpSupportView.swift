import SwiftUI

struct HelpSupportView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedCategory: HelpCategory? = nil
    
    private let primaryColor = Color(hex: "667eea")
    private let secondaryColor = Color(hex: "764ba2")
    
    enum HelpCategory: String, CaseIterable {
        case gettingStarted = "Getting Started"
        case tasks = "Tasks & Scheduling"
        case focus = "Focus Mode"
        case account = "Account & Settings"
        case troubleshooting = "Troubleshooting"
        
        var icon: String {
            switch self {
            case .gettingStarted: return "play.circle.fill"
            case .tasks: return "checklist"
            case .focus: return "timer"
            case .account: return "person.circle.fill"
            case .troubleshooting: return "wrench.and.screwdriver.fill"
            }
        }
        
        var questions: [FAQ] {
            switch self {
            case .gettingStarted:
                return [
                    FAQ(question: "How do I create my first task?", answer: "Tap the + button in the top right corner of the Tasks tab. Fill in the task details and tap 'Add Task'."),
                    FAQ(question: "How do I navigate the app?", answer: "Use the bottom tab bar to switch between Dashboard, Tasks, Focus Mode, and Profile."),
                    FAQ(question: "How do I sync my data?", answer: "Your data automatically syncs when you sign in with your account. Make sure you're connected to the internet.")
                ]
            case .tasks:
                return [
                    FAQ(question: "How do I edit a task?", answer: "Tap on any task to open the edit view, or swipe right on a task and tap 'Edit'."),
                    FAQ(question: "How do I delete a task?", answer: "Open the task in edit view and tap the red 'Delete Task' button at the bottom."),
                    FAQ(question: "Can I set reminders?", answer: "Currently, tasks show in your schedule based on their due date. Reminder notifications are coming soon!"),
                    FAQ(question: "How do I mark a task as complete?", answer: "Tap the checkbox circle next to any task, or tap the task and mark it complete in the edit view.")
                ]
            case .focus:
                return [
                    FAQ(question: "How do I start a focus session?", answer: "Go to the Focus tab and tap 'Start Focus Session'. Choose your task and category, then tap 'Start'."),
                    FAQ(question: "Can I pause a focus session?", answer: "Yes! Tap the 'Pause' button during an active session. You can resume it later."),
                    FAQ(question: "Where can I see my focus history?", answer: "Scroll down in the Focus tab to see your recent sessions and weekly overview.")
                ]
            case .account:
                return [
                    FAQ(question: "How do I change my password?", answer: "Go to Profile > Settings > Privacy. Password reset options are available there."),
                    FAQ(question: "Can I use multiple devices?", answer: "Yes! Sign in with the same account on multiple devices and your data will sync automatically."),
                    FAQ(question: "How do I delete my account?", answer: "Contact support at support@timebuddy.app to request account deletion.")
                ]
            case .troubleshooting:
                return [
                    FAQ(question: "The app is slow or lagging", answer: "Try closing and reopening the app. Make sure you have a stable internet connection. If issues persist, contact support."),
                    FAQ(question: "My tasks aren't syncing", answer: "Check your internet connection. Try signing out and signing back in. If problems continue, contact support."),
                    FAQ(question: "I can't log in", answer: "Verify your email and password. Try resetting your password. If you used Google Sign-In, make sure you're using the same account."),
                    FAQ(question: "The app crashes", answer: "Update to the latest version of the app. If crashes continue, contact support with details about when it happens.")
                ]
            }
        }
    }
    
    struct FAQ: Identifiable {
        let id = UUID()
        let question: String
        let answer: String
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient Background
                LinearGradient(
                    colors: [
                        Color(hex: "667eea").opacity(0.05),
                        Color(hex: "764ba2").opacity(0.05),
                        Color.tbPageBackground
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Help & Support")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [primaryColor, secondaryColor],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Find answers to common questions")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        // Help Categories
                        LazyVStack(spacing: 16) {
                            ForEach(HelpCategory.allCases, id: \.self) { category in
                                HelpCategoryCard(
                                    category: category,
                                    isExpanded: selectedCategory == category,
                                    primaryColor: primaryColor,
                                    secondaryColor: secondaryColor
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCategory = selectedCategory == category ? nil : category
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Contact Support Section
                        VStack(spacing: 16) {
                            Text("Still need help?")
                                .font(.system(size: 20, weight: .bold))
                            
                            Text("Contact our support team")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                            
                            Button(action: {
                                if let url = URL(string: "mailto:support@timebuddy.app") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                    Text("Email Support")
                                }
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [primaryColor, secondaryColor],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(color: primaryColor.opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                        }
                        .padding(20)
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.tbCardShadow, radius: 12, x: 0, y: 4)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

// MARK: - Help Category Card
struct HelpCategoryCard: View {
    let category: HelpSupportView.HelpCategory
    let isExpanded: Bool
    let primaryColor: Color
    let secondaryColor: Color
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 16) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [primaryColor.opacity(0.15), secondaryColor.opacity(0.15)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: category.icon)
                            .font(.system(size: 22))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [primaryColor, secondaryColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }
                    
                    Text(category.rawValue)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .padding(20)
            }
            
            if isExpanded {
                VStack(spacing: 16) {
                    ForEach(category.questions) { faq in
                        FAQRow(faq: faq, primaryColor: primaryColor, secondaryColor: secondaryColor)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: Color.tbCardShadow, radius: 12, x: 0, y: 4)
    }
}

// MARK: - FAQ Row
struct FAQRow: View {
    let faq: HelpSupportView.FAQ
    let primaryColor: Color
    let secondaryColor: Color
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    Text(faq.question)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(primaryColor)
                }
            }
            
            if isExpanded {
                Text(faq.answer)
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .lineSpacing(4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    HelpSupportView()
}


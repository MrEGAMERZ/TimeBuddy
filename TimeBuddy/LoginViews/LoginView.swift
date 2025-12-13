import SwiftUI
import GoogleSignIn

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var showError: Bool = false
    @State private var showSignUp: Bool = false
    @State private var showForgotPassword: Bool = false
    @State private var showPasswordlessSignIn: Bool = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        Spacer(minLength: 60)
                        
                        // Logo
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .overlay(
                                Image(systemName: "clock.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white)
                            )
                        
                        // Title
                        VStack(spacing: 8) {
                            Text("Welcome Back")
                                .font(.system(size: 32, weight: .bold))
                            
                            Text("Sign in to continue")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                        }
                        
                        // Form
                        VStack(spacing: 20) {
                            // Error Message
                            if showError, let error = errorMessage {
                                HStack(spacing: 8) {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.red)
                                    Text(error)
                                        .font(.system(size: 14))
                                        .foregroundColor(.red)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(12)
                            }
                            
                            // Email Field
                            HStack {
                                Image(systemName: "envelope")
                                    .foregroundColor(.gray)
                                    .frame(width: 20)
                                
                                TextField("Email", text: $email)
                                    .textContentType(.emailAddress)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .autocorrectionDisabled()
                                    .disabled(isLoading)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            
                            // Password Field
                            HStack {
                                Image(systemName: "lock")
                                    .foregroundColor(.gray)
                                    .frame(width: 20)
                                
                                if showPassword {
                                    TextField("Password", text: $password)
                                        .textContentType(.password)
                                        .disabled(isLoading)
                                } else {
                                    SecureField("Password", text: $password)
                                        .textContentType(.password)
                                        .disabled(isLoading)
                                }
                                
                                Button(action: {
                                    showPassword.toggle()
                                }) {
                                    Image(systemName: showPassword ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                                .disabled(isLoading)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            
                            // Forgot Password
                            HStack {
                                Spacer()
                                Button(action: {
                                    showForgotPassword = true
                                }) {
                                    Text("Forgot Password?")
                                        .font(.system(size: 14))
                                        .foregroundColor(Color(hex: "667eea"))
                                }
                                .disabled(isLoading)
                            }
                            
                            // Login Button
                            Button(action: login) {
                                HStack {
                                    if isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Sign In")
                                            .font(.system(size: 16, weight: .semibold))
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(hex: "667eea"), Color(hex: "764ba2")]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                            }
                            .disabled(isLoading || email.isEmpty || password.isEmpty)
                            .opacity((isLoading || email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
                        }
                        .padding(.horizontal, 32)
                        
                        // Divider
                        HStack(spacing: 16) {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                            Text("or")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                        }
                        .padding(.horizontal, 32)
                        
                        // Alternative Sign In Options
                        VStack(spacing: 12) {
                            // Passwordless Sign In Button
                            Button(action: {
                                showPasswordlessSignIn = true
                            }) {
                                HStack {
                                    Image(systemName: "envelope.badge")
                                        .font(.system(size: 18))
                                    Text("Sign in with Email Link")
                                        .font(.system(size: 15))
                                }
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                            .disabled(isLoading)
                            
                            // Google Sign In Button
                            Button(action: signInWithGoogle) {
                                HStack {
                                    Image(systemName: "globe")
                                        .font(.system(size: 18))
                                    Text("Continue with Google")
                                        .font(.system(size: 15))
                                }
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                            .disabled(isLoading)
                        }
                        .padding(.horizontal, 32)
                        
                        // Sign Up Link
                        HStack(spacing: 4) {
                            Text("Don't have an account?")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                            Button(action: {
                                showSignUp = true
                            }) {
                                Text("Sign Up")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(hex: "667eea"))
                            }
                            .disabled(isLoading)
                        }
                        
                        Spacer(minLength: 40)
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showSignUp) {
            SignupView()
                .environmentObject(authManager)
        }
        .sheet(isPresented: $showPasswordlessSignIn) {
            PasswordlessSignInView()
                .environmentObject(authManager)
        }
        .alert("Reset Password", isPresented: $showForgotPassword) {
            TextField("Email", text: $email)
            Button("Cancel", role: .cancel) { }
            Button("Send Reset Link") {
                sendPasswordReset()
            }
        } message: {
            Text("Enter your email address to receive a password reset link.")
        }
    }
    
    func login() {
        isLoading = true
        showError = false
        
        authManager.login(email: email, password: password) { success, error in
            isLoading = false
            if !success {
                errorMessage = error ?? "Login failed. Please try again."
                showError = true
            }
        }
    }
    
    func signInWithGoogle() {
        isLoading = true
        showError = false
        
        guard let presentingViewController = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .windows.first?.rootViewController else {
            errorMessage = "Unable to present Google Sign-In"
            showError = true
            isLoading = false
            return
        }
        
        authManager.signInWithGoogle(presenting: presentingViewController) { success, error in
            isLoading = false
            if !success {
                errorMessage = error ?? "Google Sign-In failed"
                showError = true
            }
        }
    }
    
    func sendPasswordReset() {
        guard !email.isEmpty else { return }
        
        authManager.resetPassword(email: email) { success, error in
            if success {
                errorMessage = "Password reset email sent!"
                showError = true
            } else {
                errorMessage = error ?? "Failed to send reset email"
                showError = true
            }
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthManager())
}

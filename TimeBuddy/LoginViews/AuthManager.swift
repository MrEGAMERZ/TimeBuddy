//
//  AuthManager.swift - UPDATED with Email Verification
//  TimeBuddy
//

import SwiftUI
import Combine
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import Firebase
import FirebaseStorage

class AuthManager: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var firebaseUser: FirebaseAuth.User?
    @Published var isEmailVerified: Bool = false // NEW: Track verification status
    
    private var authStateHandler: AuthStateDidChangeListenerHandle?
    private let db = Firestore.firestore()
    
    init() {
        registerAuthStateHandler()
    }
    
    // MARK: - Authentication State Listener
    func registerAuthStateHandler() {
        authStateHandler = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            DispatchQueue.main.async {
                self?.firebaseUser = user
                
                // ✅ NEW: Check email verification
                if let user = user {
                    self?.isEmailVerified = user.isEmailVerified
                    
                    // Only authenticate if email is verified (or Google Sign-In)
                    if user.isEmailVerified || user.providerData.contains(where: { $0.providerID == "google.com" }) {
                        self?.isAuthenticated = true
                        self?.fetchUserProfile(userId: user.uid)
                    } else {
                        self?.isAuthenticated = false
                        self?.currentUser = nil
                    }
                } else {
                    self?.isAuthenticated = false
                    self?.isEmailVerified = false
                    self?.currentUser = nil
                }
            }
        }
    }
    
    // MARK: - sendPasswordlessSignInLink
    func sendPasswordlessSignInLink(email: String, completion: @escaping (Bool, String?) -> Void) {
            let actionCodeSettings = ActionCodeSettings()
            actionCodeSettings.url = URL(string: "https://yourapp.page.link/email-signin")
            actionCodeSettings.handleCodeInApp = true
            actionCodeSettings.setIOSBundleID(Bundle.main.bundleIdentifier!)
            
            Auth.auth().sendSignInLink(toEmail: email, actionCodeSettings: actionCodeSettings) { error in
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                // Save email for later verification
                UserDefaults.standard.set(email, forKey: "passwordlessEmail")
                completion(true, nil)
            }
        }
    
    
    func checkForPasswordlessSignInLink(url: URL) -> Bool {
            return Auth.auth().isSignIn(withEmailLink: url.absoluteString)
        }

    
    //MARK: - signInWithPasswordlessLink
    func signInWithPasswordlessLink(email: String, link: String, completion: @escaping (Bool, String?) -> Void) {
            Auth.auth().signIn(withEmail: email, link: link) { [weak self] authResult, error in
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let userId = authResult?.user.uid else {
                    completion(false, "Failed to get user ID")
                    return
                }
                
                // Check if user exists in Firestore
                self?.db.collection("users").document(userId).getDocument { snapshot, error in
                    if let error = error {
                        completion(false, error.localizedDescription)
                        return
                    }
                    
                    if snapshot?.exists == true {
                        // User exists, fetch profile
                        self?.fetchUserProfile(userId: userId)
                        completion(true, nil)
                    } else {
                        // New user, create profile
                        let displayName = authResult?.user.displayName ?? email.components(separatedBy: "@").first ?? "User"
                        let newUser = User(id: userId, name: displayName, email: email)
                        self?.saveUserToFirestore(user: newUser) { success, error in
                            if success {
                                self?.currentUser = newUser
                                completion(true, nil)
                            } else {
                                completion(false, error ?? "Failed to create user profile")
                            }
                        }
                    }
                }
                
                // Clear stored email
                UserDefaults.standard.removeObject(forKey: "passwordlessEmail")
            }
        }

    
    
    
    // MARK: - Google Sign In (Auto-verified)
    func signInWithGoogle(presenting: UIViewController, completion: @escaping (Bool, String?) -> Void) {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            completion(false, "Failed to get Firebase client ID")
            return
        }
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        GIDSignIn.sharedInstance.signIn(withPresenting: presenting) { [weak self] result, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                completion(false, "Failed to get user credentials")
                return
            }
            
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: user.accessToken.tokenString
            )
            
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let firebaseUser = authResult?.user else {
                    completion(false, "Failed to authenticate with Firebase")
                    return
                }
                
                let userName = user.profile?.name ?? "User"
                let userEmail = user.profile?.email ?? ""
                
                let newUser = User(id: firebaseUser.uid, name: userName, email: userEmail)
                self?.saveUserToFirestore(user: newUser) { success, error in
                    self?.currentUser = newUser
                    completion(true, nil)
                }
            }
        }
    }
    
    // MARK: - Sign Up with Email Verification
    func signUp(fullName: String, email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let userId = authResult?.user.uid else {
                completion(false, "Failed to get user ID")
                return
            }
            
            // Set display name
            let changeRequest = Auth.auth().currentUser?.createProfileChangeRequest()
            changeRequest?.displayName = fullName
            changeRequest?.commitChanges { error in
                if let error = error {
                    print("Error updating display name: \(error.localizedDescription)")
                }
            }
            
            // ✅ NEW: Send verification email
            Auth.auth().currentUser?.sendEmailVerification { error in
                if let error = error {
                    print("Error sending verification email: \(error.localizedDescription)")
                    completion(false, "Account created but verification email failed. Please try resending.")
                    return
                }
                
                print("✅ Verification email sent successfully!")
            }
            
            let user = User(id: userId, name: fullName, email: email)
            self?.saveUserToFirestore(user: user) { success, error in
                if success {
                    self?.currentUser = user
                    // Return success but user won't be authenticated until email is verified
                    completion(true, "Account created! Please check your email to verify your account.")
                } else {
                    completion(false, error ?? "Failed to save user profile")
                }
            }
        }
    }
    
    // MARK: - Login with Email Verification Check
    func login(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            guard let user = authResult?.user else {
                completion(false, "Failed to get user ID")
                return
            }
            
            // ✅ NEW: Check if email is verified
            if !user.isEmailVerified {
                // Sign them back out immediately
                try? Auth.auth().signOut()
                completion(false, "Please verify your email before logging in. Check your inbox for the verification link.")
                return
            }
            
            self?.fetchUserProfile(userId: user.uid)
            completion(true, nil)
        }
    }
    
    // MARK: - Resend Verification Email
    func resendVerificationEmail(completion: @escaping (Bool, String?) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(false, "No user is currently signed in")
            return
        }
        
        // Reload user to get latest verification status
        user.reload { error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            
            if user.isEmailVerified {
                completion(false, "Email is already verified!")
                return
            }
            
            user.sendEmailVerification { error in
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                completion(true, "Verification email sent! Please check your inbox.")
            }
        }
    }
    
    // MARK: - Check Verification Status
    func checkVerificationStatus(completion: @escaping (Bool) -> Void) {
        Auth.auth().currentUser?.reload { [weak self] error in
            if let error = error {
                print("Error reloading user: \(error.localizedDescription)")
                completion(false)
                return
            }
            
            let isVerified = Auth.auth().currentUser?.isEmailVerified ?? false
            DispatchQueue.main.async {
                self?.isEmailVerified = isVerified
                completion(isVerified)
            }
        }
    }
    
    // MARK: - Logout
    func logout() {
        GIDSignIn.sharedInstance.signOut()
        
        do {
            try Auth.auth().signOut()
            isAuthenticated = false
            isEmailVerified = false
            currentUser = nil
            firebaseUser = nil
        } catch {
            print("Error signing out: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Password Reset
    func resetPassword(email: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            completion(true, nil)
        }
    }
    
    // MARK: - Firestore Operations
    private func saveUserToFirestore(user: User, completion: @escaping (Bool, String?) -> Void) {
        let userData: [String: Any] = [
            "id": user.id,
            "name": user.name,
            "email": user.email,
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(user.id).setData(userData, merge: true) { error in
            if let error = error {
                completion(false, error.localizedDescription)
                return
            }
            completion(true, nil)
        }
    }
    
    private func fetchUserProfile(userId: String) {
        db.collection("users").document(userId).getDocument { [weak self] snapshot, error in
            if let error = error {
                print("Error fetching user profile: \(error.localizedDescription)")
                return
            }
            
            guard let data = snapshot?.data() else {
                print("User profile not found")
                return
            }
            
            let user = User(
                id: data["id"] as? String ?? userId,
                name: data["name"] as? String ?? "",
                email: data["email"] as? String ?? ""
            )
            
            DispatchQueue.main.async {
                self?.currentUser = user
            }
        }
    }
    
    deinit {
        if let handle = authStateHandler {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
}

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: String
    let name: String
    let email: String
}

import SwiftUI
import MusicKit
import Combine
import AuthenticationServices

struct EnterPhoneNumberView: View {
    @State private var phoneNumber: String = ""
    @State private var sending = false
    @State private var errorMsg: String?
    
    @State private var goToVerify = false
    @State private var normalizedPhone = ""
    
    @State private var showMusicAlert = false
    @State private var musicAlertMessage = ""
    @State private var isConnectingAppleMusic = false
    
    let router: AppRouter
    let musicManager: EmolodyMusicManager
    var onContinue: (String) -> Void

    var body: some View {
        ZStack {
            AppScreenBackground()

            VStack(spacing: 20) {
                // الشعار
                HStack {
                    Text("Emo").foregroundColor(Brand.primary)
                        .font(.system(size: 34, weight: .bold))
                    Text("lody").foregroundColor(.black)
                        .font(.system(size: 34, weight: .bold))
                    Image(systemName: "music.note")
                        .foregroundColor(Brand.primary)
                        .font(.system(size: 24))
                }
                .padding(.bottom, 40)

                // إدخال رقم الهاتف
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phone Number")
                        .font(.headline)
                        .foregroundStyle(Brand.textPrimary)

                    TextField("+9665XXXXXXXX", text: $phoneNumber)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal)

                // إرسال OTP عبر Twilio
                Button(action: { Task { await sendOTP() } }) {
                    ZStack {
                        Text("Send OTP")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .opacity(sending ? 0 : 1)

                        if sending { ProgressView().tint(.white) }
                    }
                    .background(Brand.primary.opacity(phoneNumber.isEmpty ? 0.3 : 1))
                    .cornerRadius(10)
                }
                .disabled(phoneNumber.isEmpty || sending)

                // فاصل
                HStack {
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                    Text("or continue with").foregroundColor(.gray).font(.subheadline)
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                }
                .padding(.vertical, 10)

                Button("Continue with Spotify") { /* TODO */ }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(10)
                
                // Sign in with Apple Button
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    handleSignInWithApple(result)
                }
                .frame(height: 50)
                .padding(.horizontal)

                if isConnectingAppleMusic {
                    ProgressView("Setting up your account...")
                        .padding()
                }

                Spacer()
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle("")
        .alert("Apple Account", isPresented: $showMusicAlert) {
            Button("OK") {
                // Navigate to Home after user taps OK
                if musicManager.isAuthorized {
                    router.resetTo(.mainTabs)
                }
            }
        } message: {
            Text(musicAlertMessage)
        }
        .background(
            NavigationLink(
                destination: VerifyCodeView(
                    phone: normalizedPhone,
                    onVerified: { onContinue(normalizedPhone) }
                ),
                isActive: $goToVerify
            ) { EmptyView() }
        )
    }

    private func handleSignInWithApple(_ result: Result<ASAuthorization, Error>) {
        isConnectingAppleMusic = true
        
        Task {
            let success = await musicManager.handleSignInWithApple(result)
            
            await MainActor.run {
                isConnectingAppleMusic = false
                
                if success {
                    musicAlertMessage = """
                    ✅ Welcome to Emolody, \(musicManager.appleUserName)!
                    
                    Your Apple Music account has been connected successfully.
                    """
                    showMusicAlert = true
                    print("🎵 Full setup successful - User: \(musicManager.appleUserName), Email: \(musicManager.appleUserEmail)")
                } else {
                    musicAlertMessage = "❌ Failed to connect your Apple account. Please try again."
                    showMusicAlert = true
                }
            }
        }
    }

    // MARK: - Actions
    private func sendOTP() async {
        errorMsg = nil
        sending = true
        defer { sending = false }

        let normalized = normalize(phoneNumber)
        guard isValid(normalized) else {
            errorMsg = "Please enter a valid phone number (e.g. +9665XXXXXXXX)."
            return
        }

        do {
            try await OTPAPI.start(phone: normalized)
            normalizedPhone = normalized
            goToVerify = true
        } catch {
            errorMsg = error.localizedDescription
        }
    }

    // MARK: - Helpers
    private func normalize(_ raw: String) -> String {
        let digits = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
        if digits.hasPrefix("+") { return digits }
        if digits.hasPrefix("0") { return "+966" + String(digits.dropFirst()) }
        return digits
    }

    private func isValid(_ phone: String) -> Bool {
        let pattern = #"^\+[1-9]\d{7,14}$"#
        return phone.range(of: pattern, options: .regularExpression) != nil
    }
}

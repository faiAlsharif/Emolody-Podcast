import Foundation

enum OTPError: LocalizedError {
    case badBaseURL, badResponse
    case server(String)
    case network(URLError)

    var errorDescription: String? {
        switch self {
        case .badBaseURL:          return "Invalid base URL."
        case .badResponse:         return "Unexpected server response."
        case .server(let msg):     return msg
        case .network(let e):      return e.localizedDescription
        }
    }
}

struct OTPAPI {
    // 🔴 ضعي فقط رابط ngrok (HTTPS) هنا بدون أسهم أو localhost
    // مثال صحيح:
    //  "https://compony-ungovernmentally-margert.ngrok-free.dev"
    private static let baseString = "https://compony-ungovernmentally-margert.ngrok-free.dev"

    // ⬅️ هذا هو المتغيّر اللي كان ناقص؛ الدالة تستخدمه لبناء العناوين
    private static var base: URL {
        guard let u = URL(string: baseString) else {
            preconditionFailure("⚠️ Invalid base URL: \(baseString)")
        }
        return u
    }

    // جلسة شبكية (اختياري)
    private static let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest  = 15
        cfg.timeoutIntervalForResource = 15
        return URLSession(configuration: cfg)
    }()

    // MARK: Start
    static func start(phone: String) async throws {
        guard let url = URL(string: "otp/start", relativeTo: base) else {
            throw OTPError.badBaseURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["phone": phone])

        print("➡️ calling:", url.absoluteString)

        do {
            let (data, resp) = try await session.data(for: req)
            guard let http = resp as? HTTPURLResponse else { throw OTPError.badResponse }
            if http.statusCode >= 400 {
                let msg = (try? JSONSerialization.jsonObject(with: data) as? [String:Any])?["error"] as? String
                throw OTPError.server(msg ?? "Failed to start OTP.")
            }
        } catch let e as URLError {
            throw OTPError.network(e)
        }
    }

    // MARK: Verify
    static func verify(phone: String, code: String) async throws -> Bool {
        guard let url = URL(string: "otp/verify", relativeTo: base) else {
            throw OTPError.badBaseURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["phone": phone, "code": code])

        let (data, resp) = try await session.data(for: req)
        guard let http = resp as? HTTPURLResponse else { throw OTPError.badResponse }
        if http.statusCode >= 400 {
            let msg = (try? JSONSerialization.jsonObject(with: data) as? [String:Any])?["error"] as? String
            throw OTPError.server(msg ?? "Failed to verify.")
        }
        let json = (try? JSONSerialization.jsonObject(with: data) as? [String:Any]) ?? [:]
        return (json["success"] as? Bool) == true
    }
}

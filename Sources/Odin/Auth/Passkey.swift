import AuthenticationServices
import Foundation

/// What an authenticator signed.
public struct PasskeyProof: Sendable, Hidden {
    let credential: Data, clientData: Data, authenticatorData: Data, signature: Data, user: Data

    /// The parts of a WebAuthn assertion.
    public init(credential: Data, clientData: Data, authenticatorData: Data, signature: Data, user: Data) {
        self.credential = credential
        self.clientData = clientData
        self.authenticatorData = authenticatorData
        self.signature = signature
        self.user = user
    }

    /// The `PublicKeyCredential` as JSON, which the installation checks.
    var json: [String: JSONValue] {
        ["id": .string(credential.base64url), "rawId": .string(credential.base64url), "type": .string("public-key"),
         "clientExtensionResults": .object([:]),
         "response": .object(["clientDataJSON": .string(clientData.base64url), "authenticatorData": .string(authenticatorData.base64url),
                              "signature": .string(signature.base64url), "userHandle": .string(user.base64url)])]
    }
}

/// Asks the user for a passkey. `SystemPasskeySheet` does it with the system's sheet.
public protocol PasskeySheet: Sendable {
    /// Signs the challenge with a passkey of `host`. Throws `OdinError` with the reason `signInCancelled` when the user
    /// closes the sheet.
    func sign(_ challenge: Data, for host: String) async throws -> PasskeyProof
}

/// The system's passkey sheet. The app needs the associated domain `webcredentials:<host of the installation>`.
public struct SystemPasskeySheet: PasskeySheet {
    private let anchor: SystemWebSignIn.Anchor

    /// Opens the sheet over the window that `anchor` gives. Without it, over the window that is in front.
    public init(anchor: @escaping SystemWebSignIn.Anchor = { frontWindow() }) { self.anchor = anchor }

    /// Opens the sheet.
    @MainActor public func sign(_ challenge: Data, for host: String) async throws -> PasskeyProof {
        guard let window = anchor() else { throw OdinError(reason: .invalidUse, message: "There is no window to open the passkey sheet over") }
        let request = ASAuthorizationPlatformPublicKeyCredentialProvider(relyingPartyIdentifier: host)
            .createCredentialAssertionRequest(challenge: challenge)
        request.userVerificationPreference = .required
        let sheet = Asking(window, ASAuthorizationController(authorizationRequests: [request]))
        return try await withTaskCancellationHandler {
            try await sheet.ask()
        } onCancel: {
            Task { @MainActor in sheet.cancel() }
        }
    }
}

@MainActor private final class Asking: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private let window: ASPresentationAnchor
    private let controller: ASAuthorizationController
    private var waiting: CheckedContinuation<PasskeyProof, any Error>?
    private var cancelled = false

    init(_ window: ASPresentationAnchor, _ controller: ASAuthorizationController) {
        self.window = window
        self.controller = controller
    }

    func ask() async throws -> PasskeyProof {
        if cancelled { throw CancellationError() }
        controller.delegate = self
        controller.presentationContextProvider = self
        return try await withCheckedThrowingContinuation { waiting in
            self.waiting = waiting
            controller.performRequests()
        }
    }

    func cancel() {
        cancelled = true
        controller.cancel()
        finish(.failure(CancellationError()))
    }

    private func finish(_ result: Result<PasskeyProof, any Error>) {
        let waiting = waiting
        self.waiting = nil
        waiting?.resume(with: result)
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor { window }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let proof = authorization.credential as? ASAuthorizationPlatformPublicKeyCredentialAssertion,
              let signature = proof.signature, let data = proof.rawAuthenticatorData, let user = proof.userID else {
            return finish(.failure(OdinError(reason: .signInRefused, message: "The sheet gave no passkey")))
        }
        finish(.success(PasskeyProof(credential: proof.credentialID, clientData: proof.rawClientDataJSON, authenticatorData: data,
                                     signature: signature, user: user)))
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: any Error) {
        let closed = (error as? ASAuthorizationError)?.code == .canceled
        finish(.failure(OdinError(reason: closed ? .signInCancelled : .signInRefused,
                                  message: closed ? "The user closed the passkey sheet" : "The passkey sheet failed")))
    }
}

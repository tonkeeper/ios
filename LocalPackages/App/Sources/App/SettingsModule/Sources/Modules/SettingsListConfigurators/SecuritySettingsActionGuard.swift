import Foundation

/// Orders one pending UI action per settings owner. No credential or
/// protection-provider state is retained by this guard.
final class SecuritySettingsActionGuard {
    private let lock = NSLock()
    private var active: UUID?

    func acquire() -> (() -> Void)? {
        lock.lock()
        defer { lock.unlock() }
        guard active == nil else { return nil }
        let attempt = UUID()
        active = attempt
        return { [weak self] in
            guard let self else { return }
            self.release(attempt)
        }
    }

    private func release(_ attempt: UUID) {
        lock.lock()
        defer { lock.unlock() }
        if active == attempt {
            active = nil
        }
    }
}

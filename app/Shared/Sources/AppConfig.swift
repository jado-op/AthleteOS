import Foundation

/// §3's backend, deployed at api.lejacob.dev (shared vhost with the owner's
/// other backend, path-routed under /athleteos rather than a new subdomain
/// (owner, 2026-12-03; the old /fitness path stays as an alias for older builds) —
/// see backend/deploy/apache/fitness-location.conf for the Apache side and
/// backend/docker-compose.yml for how it runs). Every network call routes
/// through this one constant so redeployment or a domain change is a
/// one-line edit here, not a hunt through every call site.
public enum AppConfig {
    // Stays /fitness until the server has /athleteos (backend/deploy/restore-on-server.sh run); then switch to /athleteos.
    public static let backendBaseURL = URL(string: "https://api.lejacob.dev/fitness")!

    /// Where downloaded content packs live on disk — Application Support,
    /// not Caches, since §4's "a free user always has at least one sport
    /// downloaded and fully usable offline" means the system must never be
    /// free to purge this to reclaim space. One shared computation so
    /// RootView, OnboardingView and anything reading the catalogue (§9's
    /// CatalogueLoader) can never disagree about where packs are.
    public static func packsDirectory(fileManager: FileManager = .default) -> URL {
        let base = (try? fileManager.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )) ?? fileManager.temporaryDirectory
        return base.appending(path: "packs")
    }
}

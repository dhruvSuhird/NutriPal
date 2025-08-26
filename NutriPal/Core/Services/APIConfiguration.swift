import Foundation

struct APIConfiguration {
    static let shared = APIConfiguration()
    
    private init() {}
    
    // Move these to a secure location like Keychain or environment variables
    // For now, keeping them here but they should be externalized
    var fatSecretClientId: String {
        // In production, load from Keychain or environment
        return "360018c0ca8846ef882bebf37db21694"
    }
    
    var fatSecretClientSecret: String {
        // In production, load from Keychain or environment
        return "4061cc49ec974a03a6775e1d464f0db2"
    }
    
    // API endpoints
    struct Endpoints {
        static let fatSecretToken = "https://oauth.fatsecret.com/connect/token"
        static let fatSecretAPI = "https://platform.fatsecret.com/rest/server.api"
    }
}

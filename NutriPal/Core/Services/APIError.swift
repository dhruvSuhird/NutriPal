import Foundation

enum APIError: Error, LocalizedError {
    case invalidQuery
    case invalidURL
    case noData
    case networkError(String)
    case decodingError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidQuery:
            return "Invalid search query provided"
        case .invalidURL:
            return "Invalid URL format"
        case .noData:
            return "No data received from server"
        case .networkError(let message):
            return "Network error: \(message)"
        case .decodingError(let message):
            return "Data parsing error: \(message)"
        }
    }
}

import Foundation

class FatSecretAPI {
    static let shared = FatSecretAPI()
    private let config = APIConfiguration.shared
    private(set) var accessToken: String?
    private var tokenExpiry: Date?
    
    // URLSession for better performance and control
    private lazy var urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }()
    
    private init() {}
    
    deinit {
        urlSession.invalidateAndCancel()
    }
    
    private func refreshTokenIfNeeded(completion: @escaping (Result<String, Error>) -> Void) {
        if let token = accessToken, let expiry = tokenExpiry, expiry > Date() {
            completion(.success(token))
            return
        }
        getAccessToken(completion: completion)
    }
    
    private func getAccessToken(completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: APIConfiguration.Endpoints.fatSecretToken) else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let body = "grant_type=client_credentials&scope=basic"
        request.httpBody = body.data(using: .utf8)
        let basicAuth = "\(config.fatSecretClientId):\(config.fatSecretClientSecret)"
            .data(using: .utf8)!.base64EncodedString()
        request.setValue("Basic \(basicAuth)", forHTTPHeaderField: "Authorization")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        urlSession.dataTask(with: request) { [weak self] data, response, error in
            guard let data = data, error == nil else {
                completion(.failure(error ?? URLError(.badServerResponse)))
                return
            }
            
            do {
                let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
                self?.accessToken = tokenResponse.access_token
                self?.tokenExpiry = Date().addingTimeInterval(TimeInterval(tokenResponse.expires_in))
                completion(.success(tokenResponse.access_token))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    func searchFoods(query: String, completion: @escaping (Result<[FoodItem], Error>) -> Void) {
        // Input validation
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            completion(.failure(APIError.invalidQuery))
            return
        }
        
        refreshTokenIfNeeded { result in
            switch result {
            case .success(let token):
                self.performFoodSearch(query: query, token: token, completion: completion)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    private func performFoodSearch(query: String, token: String, completion: @escaping (Result<[FoodItem], Error>) -> Void) {
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(APIConfiguration.Endpoints.fatSecretAPI)?method=foods.search&search_expression=\(encodedQuery)&format=json") else {
            completion(.failure(APIError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        urlSession.dataTask(with: request) { data, response, error in
            guard let data = data, error == nil else {
                completion(.failure(error ?? URLError(.badServerResponse)))
                return
            }
            
            do {
                // First, try to decode as an error response
                if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                    let error = NSError(domain: "FatSecretAPI", code: errorResponse.error.code, userInfo: [NSLocalizedDescriptionKey: errorResponse.error.message])
                    completion(.failure(error))
                    return
                }
                
                let response = try JSONDecoder().decode(FoodSearchResponse.self, from: data)
                
                // Handle case where no foods are found
                guard let foods = response.foods else {
                    completion(.success([]))
                    return
                }
                
                let foodItems = foods.food.map { summary in
                    let desc = summary.food_description.lowercased()
                    func extract(_ label: String) -> Double {
                        if let part = desc.components(separatedBy: "\(label): ").dropFirst().first?.components(separatedBy: "g").first ??
                            desc.components(separatedBy: "\(label): ").dropFirst().first?.components(separatedBy: "mg").first ??
                            desc.components(separatedBy: "\(label): ").dropFirst().first?.components(separatedBy: "kcal").first
                        {
                            return Double(part.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                        }
                        return 0
                    }
                    let cals = extract("calories")
                    let fat = extract("fat")
                    let carbs = extract("carbs")
                    let protein = extract("protein")
                    // Sugar, sodium, calcium not included in search response, will fetch in details
                    return FoodItem(
                        id: summary.food_id,
                        name: summary.food_name,
                        servingDescription: summary.food_description,
                        protein: protein,
                        carbs: carbs,
                        fats: fat,
                        calories: cals,
                        sugar: 0,
                        sodium: 0,
                        calcium: 0
                    )
                }
                completion(.success(foodItems))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    
    // MARK: - Food Details (Full Nutrients)
    
    func getFoodDetails(
        foodId: String,
        completion: @escaping (Result<FoodItem, Error>) -> Void
    ) {
        refreshTokenIfNeeded { [weak self] result in
            switch result {
            case .success(let token):
                let urlString = "https://platform.fatsecret.com/rest/server.api?method=food.get&food_id=\(foodId)&format=json"
                guard let url = URL(string: urlString) else {
                    completion(.failure(URLError(.badURL)))
                    return
                }
                var request = URLRequest(url: url)
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                
                self?.urlSession.dataTask(with: request) { data, response, error in
                    guard let data = data, error == nil else {
                        completion(.failure(error ?? URLError(.badServerResponse)))
                        return
                    }
                    
                    do {
                        // First, try to decode as an error response
                        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                            let error = NSError(domain: "FatSecretAPI", code: errorResponse.error.code, userInfo: [NSLocalizedDescriptionKey: errorResponse.error.message])
                            completion(.failure(error))
                            return
                        }
                        
                        // Then try to decode the normal response
                        let response = try JSONDecoder().decode(FoodDetailsResponse.self, from: data)
                        guard let serving = response.food.servings.serving.first else {
                            completion(.failure(NSError(domain: "NoServing", code: 0, userInfo: [NSLocalizedDescriptionKey: "No serving information available"])))
                            return
                        }
                        // Parse all macronutrients and micronutrients
                        let foodItem = FoodItem(
                            id: response.food.food_id,
                            name: response.food.food_name,
                            servingDescription: serving.serving_description,
                            protein: Double(serving.protein) ?? 0,
                            carbs: Double(serving.carbohydrate) ?? 0,
                            fats: Double(serving.fat) ?? 0,
                            calories: Double(serving.calories) ?? 0,
                            sugar: Double(serving.sugar ?? "0") ?? 0,
                            sodium: Double(serving.sodium ?? "0") ?? 0,
                            calcium: Double(serving.calcium ?? "0") ?? 0
                        )
                        completion(.success(foodItem))
                    } catch {
                        print("Error fetching food details for ID \(foodId): \(error)")
                        completion(.failure(error))
                    }
                }.resume()
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}

struct TokenResponse: Codable {
    let access_token: String
    let expires_in: Int
    let token_type: String
}

struct APIErrorResponse: Codable {
    let error: APIErrorDetails
    
    struct APIErrorDetails: Codable {
        let code: Int
        let message: String
    }
}

struct FoodSearchResponse: Codable {
    let foods: Foods?
    
    struct Foods: Codable {
        let food: [FoodSummary]
        
        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            // Handle case where food key is missing (no results)
            guard container.contains(.food) else {
                self.food = []
                return
            }
            
            // Try to decode as array first, then as single object
            if let array = try? container.decode([FoodSummary].self, forKey: .food) {
                self.food = array
            } else if let single = try? container.decode(FoodSummary.self, forKey: .food) {
                self.food = [single]
            } else {
                self.food = []
            }
        }
        
        enum CodingKeys: String, CodingKey {
            case food
        }
    }
}

struct FoodSummary: Codable {
    let food_id: String
    let food_name: String
    let food_type: String
    let brand_name: String?
    let food_description: String
    let food_url: String?
}


// Models for decoding the detailed response
struct FoodDetailsResponse: Codable {
    let food: FoodDetails
}

struct FoodDetails: Codable {
    let food_id: String
    let food_name: String
    let servings: FoodServings
}

struct FoodServings: Codable {
    let serving: [FoodServing]

    // Custom decoder to handle both array and single object
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let array = try? container.decode([FoodServing].self, forKey: .serving) {
            self.serving = array
        } else if let single = try? container.decode(FoodServing.self, forKey: .serving) {
            self.serving = [single]
        } else {
            self.serving = []
        }
    }

    enum CodingKeys: String, CodingKey {
        case serving
    }
}

struct FoodServing: Codable {
    let serving_description: String
    let calories: String
    let carbohydrate: String
    let protein: String
    let fat: String
    let sugar: String?
    let sodium: String?
    let calcium: String?
}

import Foundation
import Combine

class FoodSearchViewModel: ObservableObject {
    @Published var searchResults: [FoodItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    
    private let api = FatSecretAPI.shared
    private var cancellables = Set<AnyCancellable>()
    private var searchTask: DispatchWorkItem?
    
    init() {
        // Debounce search to avoid excessive API calls
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] searchText in
                self?.performSearch(query: searchText)
            }
            .store(in: &cancellables)
    }
    
    private func performSearch(query: String) {
        // Cancel previous search
        searchTask?.cancel()
        
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = []
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let task = DispatchWorkItem { [weak self] in
            self?.api.searchFoods(query: query) { result in
                DispatchQueue.main.async {
                    self?.isLoading = false
                    switch result {
                    case .success(let foods):
                        self?.searchResults = foods
                        self?.errorMessage = nil
                    case .failure(let error):
                        self?.searchResults = []
                        self?.errorMessage = error.localizedDescription
                    }
                }
            }
        }
        
        searchTask = task
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.1, execute: task)
    }
    
    func clearSearch() {
        searchText = ""
        searchResults = []
        errorMessage = nil
        searchTask?.cancel()
    }
    
    func fetchDetails(for foodId: String, completion: @escaping (FoodItem?) -> Void) {
        api.getFoodDetails(foodId: foodId) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let foodItem):
                    completion(foodItem)
                case .failure(let error):
                    print("Error fetching food details: \(error)")
                    
                    // Show error message to user
                    self.errorMessage = "Failed to load food details: \(error.localizedDescription)"
                    
                    completion(nil)
                }
            }
        }
    }
    
    deinit {
        searchTask?.cancel()
        cancellables.removeAll()
    }
}

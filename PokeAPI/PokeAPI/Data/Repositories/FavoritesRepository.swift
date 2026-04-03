import Foundation

/// UserDefaults-based favorites persistence
final class FavoritesRepository: FavoritesRepositoryProtocol {

    private let defaults: UserDefaults
    private let key = "pokemon_favorites"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func addFavorite(id: Int) {
        var favorites = getAllFavorites()
        guard !favorites.contains(id) else { return }
        favorites.append(id)
        defaults.set(favorites, forKey: key)
    }

    func removeFavorite(id: Int) {
        var favorites = getAllFavorites()
        favorites.removeAll { $0 == id }
        defaults.set(favorites, forKey: key)
    }

    func isFavorite(id: Int) -> Bool {
        getAllFavorites().contains(id)
    }

    func getAllFavorites() -> [Int] {
        defaults.array(forKey: key) as? [Int] ?? []
    }
}

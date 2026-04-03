import Foundation

/// Contract for favorites persistence
protocol FavoritesRepositoryProtocol {
    func addFavorite(id: Int)
    func removeFavorite(id: Int)
    func isFavorite(id: Int) -> Bool
    func getAllFavorites() -> [Int]
}

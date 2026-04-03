import Foundation

/// DTO for paginated pokemon list response
struct PokemonListResponseDTO: Decodable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [NamedAPIResourceDTO]
}

/// Generic named API resource with name and URL
struct NamedAPIResourceDTO: Decodable {
    let name: String
    let url: String

    /// Extract numeric ID from URL like "https://pokeapi.co/api/v2/pokemon/25/"
    var id: Int? {
        url.split(separator: "/").last.flatMap { Int($0) }
    }
}

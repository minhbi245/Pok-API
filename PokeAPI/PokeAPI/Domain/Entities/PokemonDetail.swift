import Foundation

/// Full Pokemon detail — combines pokemon, species, and stats data
struct PokemonDetail {
    let id: Int
    let name: String
    let imageURL: URL?
    let types: [PokemonType]
    let stats: [PokemonStat]
    let abilities: [String]
    let height: Int       // decimeters
    let weight: Int       // hectograms
    let description: String
    let genus: String     // e.g. "Seed Pokemon"
    let evolutionChainID: Int?

    /// Height in meters formatted string
    var formattedHeight: String {
        String(format: "%.1f m", Double(height) / 10.0)
    }

    /// Weight in kg formatted string
    var formattedWeight: String {
        String(format: "%.1f kg", Double(weight) / 10.0)
    }
}

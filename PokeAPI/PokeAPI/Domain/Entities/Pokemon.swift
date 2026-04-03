import Foundation

/// Pokemon list item — lightweight model for grid display
struct Pokemon {
    let id: Int
    let name: String
    let imageURL: URL?
    let types: [PokemonType]
}

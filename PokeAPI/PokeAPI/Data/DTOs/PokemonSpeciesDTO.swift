import Foundation

/// DTO for /pokemon-species/{id} response
struct PokemonSpeciesDTO: Decodable {
    let id: Int
    let name: String
    let flavorTextEntries: [FlavorTextEntryDTO]
    let genera: [GenusDTO]
    let color: NamedAPIResourceDTO?
    let evolutionChain: EvolutionChainURLDTO?
}

struct FlavorTextEntryDTO: Decodable {
    let flavorText: String
    let language: NamedAPIResourceDTO
    let version: NamedAPIResourceDTO
}

struct GenusDTO: Decodable {
    let genus: String
    let language: NamedAPIResourceDTO
}

struct EvolutionChainURLDTO: Decodable {
    let url: String

    /// Extract chain ID from URL
    var id: Int? {
        url.split(separator: "/").last.flatMap { Int($0) }
    }
}

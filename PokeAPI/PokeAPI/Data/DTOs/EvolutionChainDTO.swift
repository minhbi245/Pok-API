import Foundation

/// DTO for /evolution-chain/{id} response
struct EvolutionChainResponseDTO: Decodable {
    let chain: ChainLinkDTO
}

/// Recursive chain link structure
struct ChainLinkDTO: Decodable {
    let species: NamedAPIResourceDTO
    let evolvesTo: [ChainLinkDTO]
}

import Foundation

/// PokeAPI v2 endpoint definitions
enum APIEndpoint {
    static let baseURL = "https://pokeapi.co/api/v2"

    case pokemonList(offset: Int, limit: Int)
    case pokemonDetail(id: Int)
    case pokemonSpecies(id: Int)
    case evolutionChain(id: Int)
    case type(id: Int)

    var url: URL? {
        switch self {
        case .pokemonList(let offset, let limit):
            return URL(string: "\(Self.baseURL)/pokemon?offset=\(offset)&limit=\(limit)")
        case .pokemonDetail(let id):
            return URL(string: "\(Self.baseURL)/pokemon/\(id)")
        case .pokemonSpecies(let id):
            return URL(string: "\(Self.baseURL)/pokemon-species/\(id)")
        case .evolutionChain(let id):
            return URL(string: "\(Self.baseURL)/evolution-chain/\(id)")
        case .type(let id):
            return URL(string: "\(Self.baseURL)/type/\(id)")
        }
    }
}

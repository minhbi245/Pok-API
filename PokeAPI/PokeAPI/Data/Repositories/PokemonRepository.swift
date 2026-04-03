import Foundation
import Combine

/// Implements PokemonRepositoryProtocol — maps DTOs to Domain entities
final class PokemonRepository: PokemonRepositoryProtocol {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - Fetch Pokemon List

    func fetchPokemonList(offset: Int, limit: Int) -> AnyPublisher<[Pokemon], Error> {
        let endpoint = APIEndpoint.pokemonList(offset: offset, limit: limit)
        let client = self.apiClient
        return client.request(endpoint: endpoint)
            .flatMap { (response: PokemonListResponseDTO) -> AnyPublisher<[Pokemon], APIError> in
                let ids = response.results.compactMap { $0.id }
                guard !ids.isEmpty else {
                    return Just([]).setFailureType(to: APIError.self).eraseToAnyPublisher()
                }
                // Fetch detail for each pokemon to get types (demonstrates Combine MergeMany)
                let detailPublishers = ids.map { id -> AnyPublisher<Pokemon, APIError> in
                    let pub: AnyPublisher<PokemonDetailDTO, APIError> = client.request(endpoint: .pokemonDetail(id: id))
                    return pub.map { dto in
                        let types = dto.types
                            .sorted { $0.slot < $1.slot }
                            .compactMap { PokemonType(rawValue: $0.type.name) }
                        let imageURL = dto.sprites.other?.officialArtwork?.frontDefault
                            .flatMap { URL(string: $0) }
                            ?? dto.sprites.frontDefault.flatMap { URL(string: $0) }
                        return Pokemon(id: dto.id, name: dto.name.capitalized, imageURL: imageURL, types: types)
                    }.eraseToAnyPublisher()
                }
                return Publishers.MergeMany(detailPublishers)
                    .collect()
                    .map { $0.sorted { $0.id < $1.id } }
                    .eraseToAnyPublisher()
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - Fetch Pokemon Detail

    func fetchPokemonDetail(id: Int) -> AnyPublisher<PokemonDetail, Error> {
        let detailPublisher: AnyPublisher<PokemonDetailDTO, APIError> =
            apiClient.request(endpoint: .pokemonDetail(id: id))
        let speciesPublisher: AnyPublisher<PokemonSpeciesDTO, APIError> =
            apiClient.request(endpoint: .pokemonSpecies(id: id))

        return detailPublisher
            .zip(speciesPublisher)
            .map { detail, species in
                Self.mapToDetail(detail: detail, species: species)
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - Fetch Evolution Chain

    func fetchEvolutionChain(id: Int) -> AnyPublisher<EvolutionChain, Error> {
        let publisher: AnyPublisher<EvolutionChainResponseDTO, APIError> =
            apiClient.request(endpoint: .evolutionChain(id: id))
        return publisher
            .map { Self.mapChainLink($0.chain) }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - Search Pokemon

    func searchPokemon(query: String) -> AnyPublisher<[Pokemon], Error> {
        let lowercased = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !lowercased.isEmpty else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }

        // PokeAPI only supports exact name/id lookup, so fetch single pokemon
        let encoded = lowercased.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? lowercased
        guard let url = URL(string: "\(APIEndpoint.baseURL)/pokemon/\(encoded)") else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        let publisher: AnyPublisher<PokemonDetailDTO, APIError> = apiClient.request(url: url)
        return publisher
            .map { dto -> [Pokemon] in
                let types = dto.types
                    .sorted { $0.slot < $1.slot }
                    .compactMap { PokemonType(rawValue: $0.type.name) }
                let imageURL = dto.sprites.other?.officialArtwork?.frontDefault
                    .flatMap { URL(string: $0) }
                    ?? dto.sprites.frontDefault.flatMap { URL(string: $0) }
                return [Pokemon(id: dto.id, name: dto.name.capitalized, imageURL: imageURL, types: types)]
            }
            .catch { _ in Just([]).setFailureType(to: Error.self) }
            .eraseToAnyPublisher()
    }

    // MARK: - Mapping Helpers

    private static func mapToDetail(detail: PokemonDetailDTO, species: PokemonSpeciesDTO) -> PokemonDetail {
        let types = detail.types
            .sorted { $0.slot < $1.slot }
            .compactMap { PokemonType(rawValue: $0.type.name) }

        let stats = detail.stats.map {
            PokemonStat(name: $0.stat.name, baseStat: $0.baseStat)
        }

        let abilities = detail.abilities
            .sorted { $0.slot < $1.slot }
            .map { $0.ability.name.replacingOccurrences(of: "-", with: " ").capitalized }

        let description = species.flavorTextEntries
            .first { $0.language.name == "en" }?
            .flavorText
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\u{0C}", with: " ") ?? ""

        let genus = species.genera
            .first { $0.language.name == "en" }?
            .genus ?? ""

        let imageURL = detail.sprites.other?.officialArtwork?.frontDefault
            .flatMap { URL(string: $0) }
            ?? detail.sprites.frontDefault.flatMap { URL(string: $0) }

        return PokemonDetail(
            id: detail.id,
            name: detail.name.capitalized,
            imageURL: imageURL,
            types: types,
            stats: stats,
            abilities: abilities,
            height: detail.height,
            weight: detail.weight,
            description: description,
            genus: genus,
            evolutionChainID: species.evolutionChain?.id
        )
    }

    /// Recursively map ChainLinkDTO to EvolutionChain entity
    private static func mapChainLink(_ link: ChainLinkDTO) -> EvolutionChain {
        let speciesID = link.species.id ?? 0
        let imageURL = URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/\(speciesID).png")
        return EvolutionChain(
            speciesName: link.species.name.capitalized,
            speciesID: speciesID,
            imageURL: imageURL,
            evolvesTo: link.evolvesTo.map { mapChainLink($0) }
        )
    }
}

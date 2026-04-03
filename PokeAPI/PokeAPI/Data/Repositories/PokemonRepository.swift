import Foundation
import Combine

/// Implements PokemonRepositoryProtocol — orchestrates API calls, delegates mapping to PokemonMapper
final class PokemonRepository: PokemonRepositoryProtocol {

    private let apiClient: APIClient

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // MARK: - PokemonListFetching

    func fetchPokemonList(offset: Int, limit: Int) -> AnyPublisher<[Pokemon], Error> {
        let client = self.apiClient
        return client.request(endpoint: .pokemonList(offset: offset, limit: limit))
            .flatMap { (response: PokemonListResponseDTO) -> AnyPublisher<[Pokemon], APIError> in
                let ids = response.results.compactMap { $0.id }
                guard !ids.isEmpty else {
                    return Just([]).setFailureType(to: APIError.self).eraseToAnyPublisher()
                }
                let detailPublishers = ids.map { id -> AnyPublisher<Pokemon, APIError> in
                    let pub: AnyPublisher<PokemonDetailDTO, APIError> = client.request(endpoint: .pokemonDetail(id: id))
                    return pub.map { PokemonMapper.mapToPokemon(from: $0) }.eraseToAnyPublisher()
                }
                return Publishers.MergeMany(detailPublishers)
                    .collect()
                    .map { $0.sorted { $0.id < $1.id } }
                    .eraseToAnyPublisher()
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - PokemonDetailFetching

    func fetchPokemonDetail(id: Int) -> AnyPublisher<PokemonDetail, Error> {
        let detailPub: AnyPublisher<PokemonDetailDTO, APIError> =
            apiClient.request(endpoint: .pokemonDetail(id: id))
        let speciesPub: AnyPublisher<PokemonSpeciesDTO, APIError> =
            apiClient.request(endpoint: .pokemonSpecies(id: id))

        return detailPub
            .zip(speciesPub)
            .map { PokemonMapper.mapToDetail(detail: $0, species: $1) }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - EvolutionChainFetching

    func fetchEvolutionChain(id: Int) -> AnyPublisher<EvolutionChain, Error> {
        let pub: AnyPublisher<EvolutionChainResponseDTO, APIError> =
            apiClient.request(endpoint: .evolutionChain(id: id))
        return pub
            .map { PokemonMapper.mapChainLink($0.chain) }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    // MARK: - PokemonSearching

    func searchPokemon(query: String) -> AnyPublisher<[Pokemon], Error> {
        let lowercased = query.lowercased().trimmingCharacters(in: .whitespaces)
        guard !lowercased.isEmpty else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        let encoded = lowercased.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? lowercased
        guard let url = URL(string: "\(APIEndpoint.baseURL)/pokemon/\(encoded)") else {
            return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        let pub: AnyPublisher<PokemonDetailDTO, APIError> = apiClient.request(url: url)
        return pub
            .map { [PokemonMapper.mapToPokemon(from: $0)] }
            .catch { _ in Just([]).setFailureType(to: Error.self) }
            .eraseToAnyPublisher()
    }
}

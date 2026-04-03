import Foundation

/// Simple dependency injection container using lazy initialization
final class DIContainer {

    static let shared = DIContainer()

    private init() {}

    // MARK: - Network

    lazy var apiClient: APIClient = APIClient()

    // MARK: - Repositories

    lazy var pokemonRepository: PokemonRepositoryProtocol = PokemonRepository(apiClient: apiClient)
    lazy var favoritesRepository: FavoritesRepositoryProtocol = FavoritesRepository()

    // MARK: - Use Cases

    func makeFetchPokemonListUseCase() -> FetchPokemonListUseCase {
        FetchPokemonListUseCase(repository: pokemonRepository)
    }

    func makeFetchPokemonDetailUseCase() -> FetchPokemonDetailUseCase {
        FetchPokemonDetailUseCase(repository: pokemonRepository)
    }

    func makeFetchEvolutionChainUseCase() -> FetchEvolutionChainUseCase {
        FetchEvolutionChainUseCase(repository: pokemonRepository)
    }

    func makeSearchPokemonUseCase() -> SearchPokemonUseCase {
        SearchPokemonUseCase(repository: pokemonRepository)
    }
}

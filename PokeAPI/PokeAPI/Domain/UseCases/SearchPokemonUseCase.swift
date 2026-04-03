import Combine

final class SearchPokemonUseCase {

    private let repository: PokemonRepositoryProtocol

    init(repository: PokemonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String) -> AnyPublisher<[Pokemon], Error> {
        repository.searchPokemon(query: query)
    }
}

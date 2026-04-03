import Combine

final class FetchPokemonListUseCase {

    private let repository: PokemonRepositoryProtocol

    init(repository: PokemonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(offset: Int, limit: Int = 20) -> AnyPublisher<[Pokemon], Error> {
        repository.fetchPokemonList(offset: offset, limit: limit)
    }
}

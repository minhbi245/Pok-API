import Combine

final class FetchPokemonDetailUseCase {

    private let repository: PokemonRepositoryProtocol

    init(repository: PokemonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) -> AnyPublisher<PokemonDetail, Error> {
        repository.fetchPokemonDetail(id: id)
    }
}

import Combine

final class FetchEvolutionChainUseCase {

    private let repository: PokemonRepositoryProtocol

    init(repository: PokemonRepositoryProtocol) {
        self.repository = repository
    }

    func execute(id: Int) -> AnyPublisher<EvolutionChain, Error> {
        repository.fetchEvolutionChain(id: id)
    }
}

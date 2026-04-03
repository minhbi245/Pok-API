import UIKit

/// Handles navigation from Pokemon list screen — SRP: separates navigation from VC
@MainActor
final class PokemonListCoordinator {

    private weak var navigationController: UINavigationController?
    private let container: DIContainer

    init(navigationController: UINavigationController, container: DIContainer) {
        self.navigationController = navigationController
        self.container = container
    }

    func showDetail(for pokemon: Pokemon) {
        let viewModel = PokemonDetailViewModel(
            pokemonID: pokemon.id,
            pokemonName: pokemon.name,
            fetchDetailUseCase: container.makeFetchPokemonDetailUseCase(),
            fetchEvolutionUseCase: container.makeFetchEvolutionChainUseCase(),
            favoritesRepository: container.favoritesRepository
        )
        let detailVC = PokemonDetailViewController(viewModel: viewModel)
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

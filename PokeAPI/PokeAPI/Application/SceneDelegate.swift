import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let container = DIContainer.shared
        let viewModel = PokemonListViewModel(
            fetchListUseCase: container.makeFetchPokemonListUseCase(),
            favoritesRepository: container.favoritesRepository
        )
        let listVC = PokemonListViewController(viewModel: viewModel)
        let navigationController = UINavigationController(rootViewController: listVC)
        navigationController.navigationBar.prefersLargeTitles = true

        // Wire coordinator after navigation controller is ready
        let coordinator = PokemonListCoordinator(navigationController: navigationController, container: container)
        listVC.setCoordinator(coordinator)

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}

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
        let listVC = PokemonListViewController(viewModel: viewModel, container: container)
        let navigationController = UINavigationController(rootViewController: listVC)
        navigationController.navigationBar.prefersLargeTitles = true

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
}

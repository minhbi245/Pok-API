import UIKit
import Combine

/// Base view controller with shared Combine cancellables
class BaseViewController: UIViewController {
    var cancellables = Set<AnyCancellable>()
}

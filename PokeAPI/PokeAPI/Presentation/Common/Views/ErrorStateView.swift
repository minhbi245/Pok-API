import UIKit
import Combine
import SnapKit

/// Error state placeholder with retry button
final class ErrorStateView: UIView {

    let retryTapped = PassthroughSubject<Void, Never>()

    private let iconLabel: UILabel = {
        let label = UILabel()
        label.text = "!"
        label.font = .systemFont(ofSize: 48, weight: .bold)
        label.textColor = UIColor(hex: 0xA0A0A0)
        label.textAlignment = .center
        return label
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17)
        label.textColor = UIColor(hex: 0x6B6B6B)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Retry", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        return button
    }()

    init(message: String = "Something went wrong") {
        super.init(frame: .zero)
        messageLabel.text = message
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    private func setupUI() {
        let stack = UIStackView(arrangedSubviews: [iconLabel, messageLabel, retryButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(32)
        }
        retryButton.addTarget(self, action: #selector(handleRetry), for: .touchUpInside)
    }

    @objc private func handleRetry() {
        retryTapped.send()
    }

    func updateMessage(_ message: String) {
        messageLabel.text = message
    }
}

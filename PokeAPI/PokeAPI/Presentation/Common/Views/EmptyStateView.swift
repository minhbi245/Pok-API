import UIKit
import SnapKit

/// Empty state view for no search results
final class EmptyStateView: UIView {

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17)
        label.textColor = UIColor(hex: 0xA0A0A0)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "No Pokemon found"
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(messageLabel)
        messageLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(32)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }
}

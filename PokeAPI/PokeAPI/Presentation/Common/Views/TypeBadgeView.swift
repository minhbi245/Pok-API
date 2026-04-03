import UIKit
import SnapKit

/// Small colored pill displaying a Pokemon type name
final class TypeBadgeView: UIView {

    private let label: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textAlignment = .center
        return label
    }()

    init(type: PokemonType) {
        super.init(frame: .zero)
        backgroundColor = type.color
        label.text = type.rawValue.uppercased()
        label.textColor = type.usesDarkText ? .black : .white
        layer.cornerRadius = 11
        clipsToBounds = true
        addSubview(label)
        label.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(4)
            make.leading.trailing.equalToSuperview().inset(10)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }
}

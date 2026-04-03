import UIKit
import Combine
import SnapKit

/// Horizontal scroll of type filter chips
final class TypeFilterView: UIView {

    /// Publishes selected type (nil = "All")
    let selectedType = CurrentValueSubject<PokemonType?, Never>(nil)

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        sv.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return sv
    }()

    private let stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        return stack
    }()

    private var buttons: [UIButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    private func setupUI() {
        addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(44)
        }
        scrollView.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 6, left: 0, bottom: 6, right: 0))
            make.height.equalTo(32)
        }

        // "All" button
        let allButton = makeChipButton(title: "All", tag: -1)
        stack.addArrangedSubview(allButton)
        buttons.append(allButton)

        // One button per type
        for (index, type) in PokemonType.allCases.enumerated() {
            let button = makeChipButton(title: type.rawValue.capitalized, tag: index)
            stack.addArrangedSubview(button)
            buttons.append(button)
        }

        updateSelection(nil)
    }

    private func makeChipButton(title: String, tag: Int) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        config.cornerStyle = .capsule
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 14, weight: .medium)
            return outgoing
        }
        let button = UIButton(configuration: config)
        button.tag = tag
        button.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
        return button
    }

    @objc private func chipTapped(_ sender: UIButton) {
        let type: PokemonType? = sender.tag == -1 ? nil : PokemonType.allCases[sender.tag]
        selectedType.send(type)
        updateSelection(type)
    }

    private func updateSelection(_ selected: PokemonType?) {
        for button in buttons {
            let isSelected: Bool
            if let selected {
                isSelected = button.tag >= 0 && PokemonType.allCases[button.tag] == selected
            } else {
                isSelected = button.tag == -1
            }

            // Must update via configuration — legacy backgroundColor/setTitleColor ignored
            var config = button.configuration ?? .filled()
            if isSelected {
                let color = selected?.color ?? .systemBlue
                config.baseBackgroundColor = color
                config.baseForegroundColor = selected?.usesDarkText == true ? .black : .white
            } else {
                config.baseBackgroundColor = UIColor(hex: 0xE8E8E8)
                config.baseForegroundColor = UIColor(hex: 0x6B6B6B)
            }
            button.configuration = config
        }
    }
}

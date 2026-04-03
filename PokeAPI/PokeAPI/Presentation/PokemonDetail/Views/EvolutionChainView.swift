import UIKit
import SnapKit
import Kingfisher

/// Horizontal display of evolution stages with arrows
final class EvolutionChainView: UIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Evolution"
        label.font = .systemFont(ofSize: 22, weight: .semibold)
        label.textColor = UIColor(hex: 0x1D1D1D)
        return label
    }()

    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.showsHorizontalScrollIndicator = false
        return sv
    }()

    private let stack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .center
        return stack
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(titleLabel)
        addSubview(scrollView)
        scrollView.addSubview(stack)

        titleLabel.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
        }
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(100)
        }
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    func configure(with chain: EvolutionChain) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        addStages(from: chain, isFirst: true)
    }

    /// Recursively add evolution stages to the horizontal stack
    private func addStages(from chain: EvolutionChain, isFirst: Bool) {
        if !isFirst {
            let arrow = UIImageView(image: UIImage(systemName: "chevron.right"))
            arrow.tintColor = UIColor(hex: 0xA0A0A0)
            arrow.contentMode = .scaleAspectFit
            arrow.snp.makeConstraints { $0.size.equalTo(20) }
            stack.addArrangedSubview(arrow)
        }

        let stageView = createStageView(name: chain.speciesName, imageURL: chain.imageURL)
        stack.addArrangedSubview(stageView)

        for evolution in chain.evolvesTo {
            addStages(from: evolution, isFirst: false)
        }
    }

    private func createStageView(name: String, imageURL: URL?) -> UIView {
        let container = UIView()

        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        if let url = imageURL {
            imageView.kf.setImage(with: url, options: [.transition(.fade(0.2))])
        }

        let label = UILabel()
        label.text = name
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor(hex: 0x1D1D1D)
        label.textAlignment = .center

        container.addSubview(imageView)
        container.addSubview(label)

        container.snp.makeConstraints { make in
            make.width.equalTo(80)
        }
        imageView.snp.makeConstraints { make in
            make.top.centerX.equalToSuperview()
            make.size.equalTo(60)
        }
        label.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(4)
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
        }

        return container
    }
}

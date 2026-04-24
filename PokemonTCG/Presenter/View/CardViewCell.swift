//
//  CardViewCell.swift
//  PokemonTCG
//
//  Created by Muhammad Aditya Fathur Rahman on 24/04/26.
//

import UIKit
import Kingfisher
import SkeletonView

final class CardViewCell: UICollectionViewCell {
    
    private let baseView: UIView = {
        let vw = UIView()
        vw.layer.cornerRadius = 8
        vw.translatesAutoresizingMaskIntoConstraints = false
        return vw
    }()
    
    // image
    private let imageContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let customImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "photo.fill")
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.isSkeletonable = true
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    private func setupView() {
        isSkeletonable = true
        contentView.isSkeletonable = true
        
        imageContainerView.addSubview(customImageView)
        baseView.addSubview(imageContainerView)
        
        contentView.addSubview(baseView)
    }
    
    private func setupConstraints() {
        
        NSLayoutConstraint.activate([
            
            baseView.topAnchor.constraint(equalTo: contentView.topAnchor),
            baseView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            baseView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            baseView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            // image section
            imageContainerView.topAnchor.constraint(equalTo: baseView.topAnchor),
            imageContainerView.leadingAnchor.constraint(equalTo: baseView.leadingAnchor),
            imageContainerView.trailingAnchor.constraint(equalTo: baseView.trailingAnchor),
            imageContainerView.bottomAnchor.constraint(equalTo: baseView.bottomAnchor),
            
            customImageView.topAnchor.constraint(equalTo: imageContainerView.topAnchor),
            customImageView.bottomAnchor.constraint(equalTo: imageContainerView.bottomAnchor),
            customImageView.leadingAnchor.constraint(equalTo: imageContainerView.leadingAnchor),
            customImageView.trailingAnchor.constraint(equalTo: imageContainerView.trailingAnchor),
        ])
    }
    
    func configure(with image: String?) {
        guard let img = image else { return }
        
        let url = URL(string: img)
        customImageView.kf.indicatorType = .activity
        customImageView.kf.setImage(with: url, placeholder: UIImage(systemName: "photo.fill"))
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        customImageView.kf.cancelDownloadTask()
        customImageView.image = nil
    }
    
}


#Preview {
    let cell = CardViewCell()
    cell.configure(with: nil)
    return cell
}

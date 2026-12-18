//
//  MKLoRaSwiftDebuggerButton.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule

public class MKLoRaSwiftDebuggerButton: UIControl {

    public private(set) lazy var topIcon: UIImageView = {
        let topIcon = UIImageView()
        return topIcon
    }()

    public private(set) lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .center
        msgLabel.font = MKFont.font(12)
        return msgLabel
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(topIcon)
        addSubview(msgLabel)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        var iconWidth: CGFloat = 5
        var iconHeight: CGFloat = 5
        if let image = topIcon.image {
            iconWidth = image.size.width
            iconHeight = image.size.height
        }
        topIcon.snp.remakeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(iconWidth)
            make.top.equalToSuperview().offset(1)
            make.height.equalTo(iconHeight)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(1)
            make.right.equalToSuperview().offset(-1)
            make.top.equalTo(topIcon.snp.bottom).offset(2)
            make.bottom.equalToSuperview().offset(-1)
        }
    }
}

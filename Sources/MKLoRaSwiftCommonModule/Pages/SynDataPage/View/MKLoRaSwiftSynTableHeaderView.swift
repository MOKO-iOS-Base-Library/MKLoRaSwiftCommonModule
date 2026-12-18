//
//  MKLoRaSwiftSynTableHeaderView.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let mk_loraModule_common_synButtonWidth: CGFloat = 40
private let mk_loraModule_common_synButtonHeight: CGFloat = 50
private let mk_loraModule_common_synOffsetX: CGFloat = 15
private let mk_loraModule_common_synButtonSpace: CGFloat = 10

public class MKLoRaSwiftSynDataIconButton: UIControl {

    public private(set) lazy var topIcon: UIImageView = {
        let topIcon = UIImageView()
        return topIcon
    }()

    public private(set) lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .center
        msgLabel.font = MKFont.font(12)
        // 按钮宽度固定为40，文字较长(如Export)时自动缩小字号，避免被裁切
        msgLabel.adjustsFontSizeToFitWidth = true
        msgLabel.minimumScaleFactor = 0.6
        msgLabel.lineBreakMode = .byClipping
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

public class MKLoRaSwiftSynTableHeaderView: UIView {

    public private(set) lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.borderStyle = .line
        textField.maxLength = 5
        textField.placeholder = "1~65535"
        textField.textAlignment = .center
        textField.font = MKFont.font(12)
        textField.textColor = MKColor.defaultText
        return textField
    }()

    public private(set) lazy var startButton: UIButton = {
        let startButton = UIButton(type: .custom)
        startButton.setTitle("Start", for: .normal)
        startButton.setTitleColor(.white, for: .normal)
        startButton.backgroundColor = MKColor.navBar
        startButton.layer.masksToBounds = true
        startButton.layer.cornerRadius = 6
        startButton.titleLabel?.font = MKFont.font(13)
        return startButton
    }()

    public private(set) lazy var synButton: MKLoRaSwiftSynDataIconButton = {
        let synButton = MKLoRaSwiftSynDataIconButton()
        synButton.msgLabel.text = "Sync"
        return synButton
    }()

    public private(set) lazy var emptyButton: MKLoRaSwiftSynDataIconButton = {
        let emptyButton = MKLoRaSwiftSynDataIconButton()
        emptyButton.msgLabel.text = "Empty"
        return emptyButton
    }()

    public private(set) lazy var exportButton: MKLoRaSwiftSynDataIconButton = {
        let exportButton = MKLoRaSwiftSynDataIconButton()
        exportButton.msgLabel.text = "Export"
        return exportButton
    }()

    public private(set) lazy var sumLabel: UILabel = {
        let sumLabel = UILabel()
        sumLabel.textColor = MKColor.defaultText
        sumLabel.textAlignment = .left
        sumLabel.font = MKFont.font(13)
        sumLabel.text = "Sum:N/A"
        return sumLabel
    }()

    public private(set) lazy var countLabel: UILabel = {
        let countLabel = UILabel()
        countLabel.textColor = MKColor.defaultText
        countLabel.textAlignment = .left
        countLabel.font = MKFont.font(13)
        countLabel.text = "Count:N/A"
        return countLabel
    }()

    private lazy var timeLabel: UILabel = {
        let timeLabel = UILabel()
        timeLabel.textColor = MKColor.defaultText
        timeLabel.font = MKFont.font(15)
        timeLabel.textAlignment = .left
        timeLabel.text = "Time"
        return timeLabel
    }()

    private lazy var dayLabel: UILabel = {
        let dayLabel = UILabel()
        dayLabel.textColor = MKColor.defaultText
        dayLabel.textAlignment = .left
        dayLabel.font = MKFont.font(12)
        dayLabel.text = "Days"
        return dayLabel
    }()

    private lazy var lineView: UIView = {
        let lineView = UIView()
        lineView.backgroundColor = MKLine.color
        return lineView
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(timeLabel)
        addSubview(textField)
        addSubview(dayLabel)
        addSubview(startButton)
        addSubview(synButton)
        addSubview(emptyButton)
        addSubview(exportButton)
        addSubview(sumLabel)
        addSubview(countLabel)
        addSubview(lineView)
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        exportButton.snp.remakeConstraints { make in
            make.right.equalTo(-mk_loraModule_common_synOffsetX)
            make.width.equalTo(mk_loraModule_common_synButtonWidth)
            make.top.equalTo(mk_loraModule_common_synOffsetX)
            make.height.equalTo(mk_loraModule_common_synButtonHeight)
        }
        emptyButton.snp.remakeConstraints { make in
            make.right.equalTo(exportButton.snp.left).offset(-mk_loraModule_common_synButtonSpace)
            make.width.equalTo(mk_loraModule_common_synButtonWidth)
            make.centerY.equalTo(exportButton.snp.centerY)
            make.height.equalTo(mk_loraModule_common_synButtonHeight)
        }
        synButton.snp.remakeConstraints { make in
            make.right.equalTo(emptyButton.snp.left).offset(-mk_loraModule_common_synButtonSpace)
            make.width.equalTo(mk_loraModule_common_synButtonWidth)
            make.centerY.equalTo(emptyButton.snp.centerY)
            make.height.equalTo(mk_loraModule_common_synButtonHeight)
        }
        startButton.snp.remakeConstraints { make in
            make.right.equalTo(synButton.snp.left).offset(-mk_loraModule_common_synButtonSpace)
            make.width.equalTo(mk_loraModule_common_synButtonWidth)
            make.centerY.equalTo(synButton.snp.centerY)
            make.height.equalTo(25)
        }
        timeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(40)
            make.centerY.equalTo(exportButton.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        dayLabel.snp.remakeConstraints { make in
            make.right.equalTo(startButton.snp.left).offset(-mk_loraModule_common_synButtonSpace)
            make.width.equalTo(mk_loraModule_common_synButtonWidth)
            make.centerY.equalTo(exportButton.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.left.equalTo(timeLabel.snp.right).offset(3)
            make.right.equalTo(dayLabel.snp.left).offset(-2)
            make.centerY.equalTo(exportButton.snp.centerY)
            make.height.equalTo(25)
        }
        sumLabel.snp.remakeConstraints { make in
            make.left.equalTo(mk_loraModule_common_synOffsetX)
            make.right.equalTo(snp.centerX).offset(-5)
            make.top.equalTo(exportButton.snp.bottom).offset(mk_loraModule_common_synOffsetX)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        countLabel.snp.remakeConstraints { make in
            make.right.equalTo(-mk_loraModule_common_synOffsetX)
            make.left.equalTo(snp.centerX).offset(5)
            make.top.equalTo(exportButton.snp.bottom).offset(mk_loraModule_common_synOffsetX)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        lineView.snp.remakeConstraints { make in
            make.left.equalTo(mk_loraModule_common_synOffsetX)
            make.right.equalTo(-mk_loraModule_common_synOffsetX)
            make.bottom.equalTo(0)
            make.height.equalTo(MKLine.height)
        }
    }
}

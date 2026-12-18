//
//  MKLoRaSwiftTextButtonCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftTextButtonCellModel {

    /// cell 唯一识别号
    public var index: Int = 0

    public var leftMsg: String = ""

    public var rightMsg: String = ""

    public var rightButtonTitle: String = ""

    public init() {}
}

public protocol MKLoRaSwiftTextButtonCellDelegate: AnyObject {

    /// 用户点击了右侧按钮
    /// - Parameter index: cell 所在序列号
    func mk_lora_textButtonCellButtonAction(_ index: Int)
}

public class MKLoRaSwiftTextButtonCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftTextButtonCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTextButtonCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTextButtonCell {
        let identifier = "MKLoRaSwiftTextButtonCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTextButtonCell {
            return cell
        }

        return MKLoRaSwiftTextButtonCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(rightMsgLabel)
        contentView.addSubview(rightButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(contentView.snp.centerX).offset(-5)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        rightButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(35)
        }

        rightMsgLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX).offset(10)
            make.right.equalTo(rightButton.snp.left).offset(-10)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func rightButtonPressed() {
        delegate?.mk_lora_textButtonCellButtonAction(dataModel?.index ?? 0)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = dataModel.leftMsg
        rightMsgLabel.text = dataModel.rightMsg
        rightButton.setTitle(dataModel.rightButtonTitle, for: .normal)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.textAlignment = .left
        return label
    }()

    private lazy var rightButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "OK",
                                                          target: self,
                                                          action: #selector(rightButtonPressed))
        button.titleLabel?.font = MKFont.font(12)
        return button
    }()

    private lazy var rightMsgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.fromHex(0x808080)
        label.font = MKFont.font(13)
        label.textAlignment = .right
        return label
    }()
}

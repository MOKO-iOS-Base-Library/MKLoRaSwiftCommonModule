//
//  MKLoRaSwiftAlarmFunctionCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKLoRaSwiftAlarmFunctionCellModel {

    public var exitTime: String = ""

    public init() {}
}

// MARK: - Protocol

public protocol MKLoRaSwiftAlarmFunctionCellDelegate: AnyObject {

    func mk_loraModuleExitAlarmTypeChanged(_ value: String)
}

// MARK: - Cell

public class MKLoRaSwiftAlarmFunctionCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftAlarmFunctionCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftAlarmFunctionCellDelegate?

    // MARK: - Class Methods
    public class func initCellWithTableView(_ tableView: UITableView) -> Self {
        let identifier = "MKLoRaSwiftAlarmFunctionCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? Self {

            return cell

        }

        return Self(style: .default, reuseIdentifier: identifier)
    }

    // MARK: Lifecycle
    public required override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(pressLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(14).lineHeight)
        }

        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(15)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(12).lineHeight)
        }

        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.centerY.equalToSuperview()
            make.height.equalTo(25)
        }

        pressLabel.snp.remakeConstraints { make in
            make.right.equalTo(textField.snp.left).offset(-5)
            make.width.equalTo(70)
            make.centerY.equalToSuperview()
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    // MARK: - setter
    private func updateContent() {
        guard let dataModel = dataModel else { return }
        textField.text = MKValid.safeString(dataModel.exitTime)
    }

    // MARK: - UI Components
    private lazy var msgLabel: UILabel = {
        let label = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(14))
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.text = "Exit Alarm Type"
        return label
    }()

    private lazy var pressLabel: UILabel = {
        let label = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(12))
        label.textAlignment = .right
        label.textColor = MKColor.defaultText
        label.text = "Long press"
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(text: "",
                                                        placeholder: "5~15",
                                                        textType: .realNumberOnly)
        textField.maxLength = 2
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mk_loraModuleExitAlarmTypeChanged(text)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let label = MKSwiftUIAdaptor.createNormalLabel(font: MKFont.font(12))
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.text = "s"
        return label
    }()
}

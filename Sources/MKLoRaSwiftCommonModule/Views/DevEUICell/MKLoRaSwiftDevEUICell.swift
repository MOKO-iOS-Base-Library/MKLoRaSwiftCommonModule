//
//  MKLoRaSwiftDevEUICell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftDevEUICellModel {

    public var devEUI: String = ""

    public init() {}
}

// MARK: - Cell
public class MKLoRaSwiftDevEUICell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftDevEUICellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftDevEUICell {
        let identifier = "MKLoRaSwiftDevEUICellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftDevEUICell {

            return cell

        }

        return MKLoRaSwiftDevEUICell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgLabel.font.lineHeight)
        }
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = "DevEUI:" + MKValid.safeString(dataModel.devEUI)
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()
}

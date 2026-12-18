//
//  MKLoRaSwiftTimingModeAddCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftTimingModeAddCellModel {

    public var msg: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftTimingModeAddCellDelegate: AnyObject {

    func mk_loraModuleAddButtonPressed()
}

// MARK: - Cell
public class MKLoRaSwiftTimingModeAddCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftTimingModeAddCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTimingModeAddCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTimingModeAddCell {
        let identifier = "MKLoRaSwiftTimingModeAddCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTimingModeAddCell {

            return cell

        }

        return MKLoRaSwiftTimingModeAddCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(contentBackView)
        contentBackView.addSubview(msgLabel)
        contentBackView.addSubview(addButton)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        contentBackView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(self.addButton.snp.left).offset(-15)
            make.centerY.equalTo(self.contentView.snp.centerY)
            make.height.equalTo(msgLabel.font.lineHeight)
        }

        addButton.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(50)
            make.centerY.equalTo(self.contentView.snp.centerY)
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func addButtonPressed() {
        delegate?.mk_loraModuleAddButtonPressed()
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
    }

    // MARK: - getter

    private lazy var contentBackView: UIView = {
        let contentBackView = UIView()
        contentBackView.backgroundColor = MKColor.rgb(242, 242, 242)
        return contentBackView
    }()

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var addButton: UIButton = {
        let addButton = UIButton(type: .custom)
        addButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_filterEdit_addIcon"), for: .normal)
        addButton.addTarget(self, action: #selector(addButtonPressed), for: .touchUpInside)
        return addButton
    }()
}

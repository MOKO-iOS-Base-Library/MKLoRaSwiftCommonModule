//
//  MKLoRaSwiftTimeSegmentedAddCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftTimeSegmentedAddCellModel {

    public var msg: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftTimeSegmentedAddCellDelegate: AnyObject {

    func mk_loraModuleTimeSegmentedAddCellAddPressed()
}

// MARK: - Cell
public class MKLoRaSwiftTimeSegmentedAddCell: MKSwiftBaseCell {

    public var dataModel: MKLoRaSwiftTimeSegmentedAddCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTimeSegmentedAddCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTimeSegmentedAddCell {
        let identifier = "MKLoRaSwiftTimeSegmentedAddCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTimeSegmentedAddCell {

            return cell

        }

        return MKLoRaSwiftTimeSegmentedAddCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(addButton)
        contentView.addSubview(noteLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalTo(self.addButton.snp.left).offset(-15)
            make.centerY.equalTo(self.addButton.snp.centerY)
            make.height.equalTo(msgLabel.font.lineHeight)
        }

        addButton.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(50)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(30)
        }

        let noteSize = MKValid.safeString(noteLabel.text).size(withFont: noteLabel.font,
                                                              maxSize: CGSize(width: contentView.frame.width - 2 * 15, height: .greatestFiniteMagnitude))
        noteLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.addButton.snp.bottom).offset(5)
            make.height.equalTo(noteSize.height)
        }
    }

    // MARK: - event method

    @objc private func addButtonPressed() {
        delegate?.mk_loraModuleTimeSegmentedAddCellAddPressed()
    }

    // MARK: - private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
    }

    // MARK: - getter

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

    private lazy var noteLabel: UILabel = {
        let noteLabel = UILabel()
        noteLabel.textColor = MKColor.defaultText
        noteLabel.font = MKFont.font(12)
        noteLabel.textAlignment = .left
        noteLabel.numberOfLines = 0
        noteLabel.text = "*Swipe your finger from right to left on the screen to delete the time period."
        return noteLabel
    }()
}

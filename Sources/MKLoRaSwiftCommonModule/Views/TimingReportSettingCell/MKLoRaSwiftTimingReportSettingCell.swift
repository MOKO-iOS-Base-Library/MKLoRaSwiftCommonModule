//
//  MKLoRaSwiftTimingReportSettingCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftTimingReportSettingCellModel {

    /// 当前cell所处功能号
    public var type: Int = 0

    /// 当前cell在type中的index
    public var index: Int = 0

    public var msg: String = ""
    public var hourIndex: Int = 0
    public var timeSpaceIndex: Int = 0

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftTimingReportSettingCellDelegate: AnyObject {

    /// 删除操作
    /// - Parameters:
    ///   - type: type
    ///   - index: index
    func mk_loraModuleTimingReportSettingCellCellDeleteButtonPressed(_ type: Int, index: Int)

    /// 用户选择了hour事件
    func mk_loraModuleTimingReportSettingCellHourButtonPressed(_ type: Int, index: Int)

    /// 用户选择了时间间隔事件
    func mk_loraModuleTimingReportSettingCellTimeSpaceButtonPressed(_ type: Int, index: Int)

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    func mk_loraModuleTimingReportSettingCellCellResetFrame()

    /// cell的点击事件，用来重置cell的布局
    func mk_loraModuleTimingReportSettingCellCellTapAction()
}

// MARK: - Cell
public class MKLoRaSwiftTimingReportSettingCell: MKSwiftBaseCell {

    private let deleteButtonWidth: CGFloat = 75
    private let hourButtonWidth: CGFloat = 40
    private let hourButtonHeight: CGFloat = 25

    public var dataModel: MKLoRaSwiftTimingReportSettingCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTimingReportSettingCellDelegate?

    /// 是否需要重新设置cell子控件坐标，
    private var shouldSetFrame: Bool = false

    private lazy var hourList: [String] = {
        return ["00", "01", "02", "03",
                "04", "05", "06", "07",
                "08", "09", "10", "11",
                "12", "13", "14", "15",
                "16", "17", "18", "19",
                "20", "21", "22", "23"]
    }()

    private lazy var timeSpaceList: [String] = {
        var timeSpaceList: [String] = []
        for i in 0..<60 {
            var value = "\(i)"
            if value.count == 1 {
                value = "0" + value
            }
            timeSpaceList.append(value)
        }
        return timeSpaceList
    }()

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTimingReportSettingCell {
        let identifier = "MKLoRaSwiftTimingReportSettingCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTimingReportSettingCell {

            return cell

        }

        return MKLoRaSwiftTimingReportSettingCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(deleteBackView)
        contentView.addSubview(contentPanel)

        contentPanel.addSubview(msgLabel)
        contentPanel.addSubview(hourButton)
        contentPanel.addSubview(timeSpaceButton)
        contentPanel.addSubview(bottomLine)

        deleteBackView.addSubview(deleteButton)

        addSwipeRecognizer()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        contentPanel.frame = contentView.bounds
        deleteBackView.frame = contentView.bounds

        deleteButton.frame = CGRect(x: contentView.frame.width - deleteButtonWidth,
                                    y: 0,
                                    width: deleteButtonWidth,
                                    height: contentView.frame.height)

        let msgHeight = msgLabel.font.lineHeight

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.width.equalTo(130)
            make.centerY.equalToSuperview()
            make.height.equalTo(msgHeight)
        }

        timeSpaceButton.snp.remakeConstraints { make in
            make.right.equalToSuperview().offset(-15)
            make.width.equalTo(hourButtonWidth)
            make.centerY.equalToSuperview()
            make.height.equalTo(hourButtonHeight)
        }

        hourButton.snp.remakeConstraints { make in
            make.right.equalTo(self.timeSpaceButton.snp.left).offset(-15)
            make.width.equalTo(hourButtonWidth)
            make.centerY.equalToSuperview()
            make.height.equalTo(hourButtonHeight)
        }

        bottomLine.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.bottom.equalToSuperview()
            make.height.equalTo(MKLine.height)
        }
    }

    // MARK: - event method

    @objc private func deleteButtonPressed() {
        delegate?.mk_loraModuleTimingReportSettingCellCellDeleteButtonPressed(dataModel?.type ?? 0,
                                                                             index: dataModel?.index ?? 0)
    }

    @objc private func hourButtonPressed() {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
        delegate?.mk_loraModuleTimingReportSettingCellHourButtonPressed(dataModel?.type ?? 0,
                                                                        index: dataModel?.index ?? 0)
    }

    @objc private func timeSpaceButtonPressed() {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
        delegate?.mk_loraModuleTimingReportSettingCellTimeSpaceButtonPressed(dataModel?.type ?? 0,
                                                                             index: dataModel?.index ?? 0)
    }

    @objc private func contentPanelTapAction() {
        if contentPanel.frame.origin.x == 0 {
            delegate?.mk_loraModuleTimingReportSettingCellCellTapAction()
            return
        }
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
    }

    @objc private func swipeEventBeTriggered(_ swipeGesture: UISwipeGestureRecognizer) {
        delegate?.mk_loraModuleTimingReportSettingCellCellResetFrame()
        if swipeGesture.direction == .left {
            if contentPanel.frame.origin.x == 0 {
                UIView.animate(withDuration: 0.25) {
                    var frame = self.contentPanel.frame
                    frame.origin.x -= self.deleteButtonWidth
                    self.contentPanel.frame = frame
                    self.shouldSetFrame = true
                }
            }
            return
        }
        if swipeGesture.direction == .right {
            if contentPanel.frame.origin.x < 0 {
                resetPanel()
            }
            return
        }
    }

    // MARK: - public method

    public func canReset() -> Bool {
        return shouldSetFrame
    }

    public func resetCellFrame() {
        if shouldSetFrame && contentPanel.frame.origin.x < 0 {
            resetPanel()
        }
    }

    public func resetFlagForFrame() {
        shouldSetFrame = false
    }

    // MARK: - private method

    private func resetPanel() {
        UIView.animate(withDuration: 0.25) {
            var frame = self.contentPanel.frame
            frame.origin.x += self.deleteButtonWidth
            self.contentPanel.frame = frame
            self.shouldSetFrame = false
        }
    }

    private func addSwipeRecognizer() {
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(swipeEventBeTriggered(_:)))
        swipeLeft.direction = .left
        contentPanel.addGestureRecognizer(swipeLeft)

        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(swipeEventBeTriggered(_:)))
        swipeRight.direction = .right
        contentPanel.addGestureRecognizer(swipeRight)
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        if dataModel.hourIndex >= 0 && dataModel.hourIndex < hourList.count {
            hourButton.setTitle(hourList[dataModel.hourIndex], for: .normal)
        }
        if dataModel.timeSpaceIndex >= 0 && dataModel.timeSpaceIndex < timeSpaceList.count {
            timeSpaceButton.setTitle(timeSpaceList[dataModel.timeSpaceIndex], for: .normal)
        }
    }

    // MARK: - getter

    private lazy var contentPanel: UIView = {
        let contentPanel = UIView()
        contentPanel.backgroundColor = .white
        contentPanel.mk_addTapAction(target: self, selector: #selector(contentPanelTapAction))
        return contentPanel
    }()

    private lazy var deleteBackView: UIView = {
        let deleteBackView = UIView()
        deleteBackView.backgroundColor = .white
        return deleteBackView
    }()

    private lazy var deleteButton: UIButton = {
        let deleteButton = UIButton(type: .custom)
        deleteButton.setTitle("Delete", for: .normal)
        deleteButton.backgroundColor = .red
        deleteButton.setTitleColor(.white, for: .normal)
        deleteButton.titleLabel?.font = MKFont.font(13)
        deleteButton.addTarget(self, action: #selector(deleteButtonPressed), for: .touchUpInside)
        return deleteButton
    }()

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(13)
        return msgLabel
    }()

    private lazy var hourButton: UIButton = {
        let hourButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                              target: self,
                                                              action: #selector(hourButtonPressed))
        return hourButton
    }()

    private lazy var timeSpaceButton: UIButton = {
        let timeSpaceButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                                    target: self,
                                                                    action: #selector(timeSpaceButtonPressed))
        return timeSpaceButton
    }()

    private lazy var bottomLine: UIView = {
        let bottomLine = UIView()
        bottomLine.backgroundColor = MKLine.color
        return bottomLine
    }()
}

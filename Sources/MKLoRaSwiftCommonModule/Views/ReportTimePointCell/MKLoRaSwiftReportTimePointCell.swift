//
//  MKLoRaSwiftReportTimePointCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftReportTimePointCellModel {

    public var index: Int = 0
    public var msg: String = ""
    public var hour: Int = 0
    public var timeSpace: Int = 0

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftReportTimePointCellDelegate: AnyObject {

    /// 删除
    ///
    /// - Parameter index: 所在index
    func mk_loraModuleCellDeleteButtonPressed(_ index: Int)

    /// 用户选择了hour事件
    func mk_loraModuleHourButtonPressed(_ index: Int, hour: Int)

    /// 用户选择了时间间隔事件
    func mk_loraModuleTimeSpaceButtonPressed(_ index: Int, timeSpace: Int)

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    func mk_loraModuleCellResetFrame()

    /// cell的点击事件，用来重置cell的布局
    func mk_loraModuleCellTapAction()
}

// MARK: - Cell
public class MKLoRaSwiftReportTimePointCell: MKSwiftBaseCell {

    private let deleteButtonWidth: CGFloat = 75
    private let hourButtonWidth: CGFloat = 40
    private let hourButtonHeight: CGFloat = 25

    public var dataModel: MKLoRaSwiftReportTimePointCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftReportTimePointCellDelegate?

    /// 分钟档位展示列表，需在设置dataModel之前赋值，不设置时默认00~59
    public var minuteGearList: [String]?

    /// 是否需要重新设置cell子控件坐标，
    private var shouldSetFrame: Bool = false

    private lazy var hourList: [String] = {
        var hourList: [String] = []
        for i in 0..<24 {
            var hour = "\(i)"
            if hour.count == 1 {
                hour = "0" + hour
            }
            hourList.append(hour)
        }
        return hourList
    }()

    private lazy var timeSpaceList: [String] = {
        var timeSpaceList: [String] = []
        for i in 0..<60 {
            var minute = "\(i)"
            if minute.count == 1 {
                minute = "0" + minute
            }
            timeSpaceList.append(minute)
        }
        return timeSpaceList
    }()

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftReportTimePointCell {
        let identifier = "MKLoRaSwiftReportTimePointCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftReportTimePointCell {

            return cell

        }

        return MKLoRaSwiftReportTimePointCell(style: .default, reuseIdentifier: identifier)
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
        delegate?.mk_loraModuleCellDeleteButtonPressed(dataModel?.index ?? 0)
    }

    @objc private func hourButtonPressed() {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }

        var selectedRow = 0
        for i in 0..<hourList.count {
            if hourButton.titleLabel?.text == hourList[i] {
                selectedRow = i
                break
            }
        }

        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: hourList, selectedRow: selectedRow) { [weak self] currentRow in
            guard let self = self else { return }
            self.hourButton.setTitle(self.hourList[currentRow], for: .normal)
            self.delegate?.mk_loraModuleHourButtonPressed(self.dataModel?.index ?? 0, hour: currentRow)
        }
    }

    @objc private func timeSpaceButtonPressed() {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }

        let timeSpaceList = currentTimeSpaceList()
        var selectedRow = 0
        for i in 0..<timeSpaceList.count {
            if timeSpaceButton.titleLabel?.text == timeSpaceList[i] {
                selectedRow = i
                break
            }
        }

        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: timeSpaceList, selectedRow: selectedRow) { [weak self] currentRow in
            guard let self = self else { return }
            self.timeSpaceButton.setTitle(timeSpaceList[currentRow], for: .normal)
            self.delegate?.mk_loraModuleTimeSpaceButtonPressed(self.dataModel?.index ?? 0, timeSpace: currentRow)
        }
    }

    @objc private func contentPanelTapAction() {
        if contentPanel.frame.origin.x == 0 {
            delegate?.mk_loraModuleCellTapAction()
            return
        }
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
    }

    @objc private func swipeEventBeTriggered(_ swipeGesture: UISwipeGestureRecognizer) {
        delegate?.mk_loraModuleCellResetFrame()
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

    private func currentTimeSpaceList() -> [String] {
        if let minuteGearList = minuteGearList, !minuteGearList.isEmpty {
            return minuteGearList
        }
        return timeSpaceList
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
        if dataModel.hour >= 0 && dataModel.hour < hourList.count {
            hourButton.setTitle(hourList[dataModel.hour], for: .normal)
        }
        let timeSpaceList = currentTimeSpaceList()
        if dataModel.timeSpace >= 0 && dataModel.timeSpace < timeSpaceList.count {
            timeSpaceButton.setTitle(timeSpaceList[dataModel.timeSpace], for: .normal)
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

//
//  MKLoRaSwiftTimeSegmentedCell.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Cell Model
public class MKLoRaSwiftTimeSegmentedCellModel {

    public var index: Int = 0

    /// 0~24
    public var startHour: Int = 0

    /// 0-59
    public var startMinuteGear: Int = 0

    /// 0~24
    public var endHour: Int = 0

    /// 0-59
    public var endMinuteGear: Int = 0

    /// Report Interval   30s - 86400s
    public var interval: String = ""

    public init() {}
}

// MARK: - Cell Delegate
public protocol MKLoRaSwiftTimeSegmentedCellDelegate: AnyObject {

    /// 删除
    ///
    /// - Parameter index: 所在index
    func mk_loraModuleTimeSegmentedCellDeleteButtonPressed(_ index: Int)

    /// Hour 按钮选择
    ///
    /// - Parameters:
    ///   - index: 当前cell所在index
    ///   - start: 起始时间还是结束时间
    ///   - hour: 当前选择的hour
    func mk_loraModuleTimeSegmentedCellHourButtonPressed(_ index: Int, start: Bool, hour: Int)

    /// Minute 按钮选择
    ///
    /// - Parameters:
    ///   - index: 当前cell所在index
    ///   - start: 起始时间还是结束时间
    ///   - minuteGear: 当前选择的minuteGear
    func mk_loraModuleTimeSegmentedCellMinuteGearButtonPressed(_ index: Int, start: Bool, minuteGear: Int)

    /// Report Interval 输入框改变
    ///
    /// - Parameters:
    ///   - index: 当前cell所在index
    ///   - interval: 当前输入框内容
    func mk_loraModuleTimeSegmentedCellReportIntervalChanged(_ index: Int, interval: String)

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    func mk_loraModuleCellResetFrame()

    /// cell的点击事件，用来重置cell的布局
    func mk_loraModuleCellTapAction()
}

// MARK: - Cell
public class MKLoRaSwiftTimeSegmentedCell: MKSwiftBaseCell {

    private let deleteButtonWidth: CGFloat = 75
    private let hourButtonWidth: CGFloat = 40
    private let hourButtonHeight: CGFloat = 25

    public var dataModel: MKLoRaSwiftTimeSegmentedCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKLoRaSwiftTimeSegmentedCellDelegate?

    /// 是否需要重新设置cell子控件坐标，
    private var shouldSetFrame: Bool = false

    private lazy var hourList: [String] = {
        var hourList: [String] = []
        for i in 0..<25 {
            var hour = "\(i)"
            if hour.count == 1 {
                hour = "0" + hour
            }
            hourList.append(hour)
        }
        return hourList
    }()

    /// 分钟档位展示列表，不设置时默认 00~59
    public var minuteGearList: [String]?

    private lazy var defaultMinuteGearList: [String] = {
        var defaultMinuteGearList: [String] = []
        for i in 0..<60 {
            var minute = "\(i)"
            if minute.count == 1 {
                minute = "0" + minute
            }
            defaultMinuteGearList.append(minute)
        }
        return defaultMinuteGearList
    }()

    private var currentMinuteGearList: [String] {
        if let minuteGearList = minuteGearList, !minuteGearList.isEmpty {
            return minuteGearList
        }
        return defaultMinuteGearList
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKLoRaSwiftTimeSegmentedCell {
        let identifier = "MKLoRaSwiftTimeSegmentedCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKLoRaSwiftTimeSegmentedCell {

            return cell

        }

        return MKLoRaSwiftTimeSegmentedCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(deleteBackView)
        contentView.addSubview(contentPanel)

        contentPanel.addSubview(msgLabel)
        contentPanel.addSubview(startHourButton)
        contentPanel.addSubview(startMinuteButton)
        contentPanel.addSubview(toLabel)
        contentPanel.addSubview(endHourButton)
        contentPanel.addSubview(endMinuteButton)
        contentPanel.addSubview(intervalMsgLabel)
        contentPanel.addSubview(intervalTextField)
        contentPanel.addSubview(intervalUnitLabel)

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

        let msgHeight = MKFont.font(13).lineHeight

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(msgHeight)
        }

        let timeRowTop = 20 + msgHeight

        startHourButton.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.top.equalToSuperview().offset(timeRowTop)
            make.width.equalTo(hourButtonWidth)
            make.height.equalTo(hourButtonHeight)
        }

        startMinuteButton.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(70)
            make.top.equalToSuperview().offset(timeRowTop)
            make.width.equalTo(hourButtonWidth)
            make.height.equalTo(hourButtonHeight)
        }

        toLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(125)
            make.top.equalToSuperview().offset(timeRowTop)
            make.width.equalTo(50)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }

        endHourButton.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(190)
            make.top.equalToSuperview().offset(timeRowTop)
            make.width.equalTo(hourButtonWidth)
            make.height.equalTo(hourButtonHeight)
        }

        endMinuteButton.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(245)
            make.top.equalToSuperview().offset(timeRowTop)
            make.width.equalTo(hourButtonWidth)
            make.height.equalTo(hourButtonHeight)
        }

        let intervalRowTop = timeRowTop + 10 + hourButtonHeight

        intervalMsgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.top.equalToSuperview().offset(intervalRowTop)
            make.width.equalTo(150)
            make.height.equalTo(hourButtonHeight)
        }

        intervalTextField.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(195)
            make.top.equalToSuperview().offset(intervalRowTop)
            make.width.equalTo(150)
            make.height.equalTo(hourButtonHeight)
        }

        intervalUnitLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(350)
            make.top.equalToSuperview().offset(intervalRowTop)
            make.width.equalTo(30)
            make.height.equalTo(hourButtonHeight)
        }
    }

    // MARK: - event method

    @objc private func deleteButtonPressed() {
        delegate?.mk_loraModuleTimeSegmentedCellDeleteButtonPressed(dataModel?.index ?? 0)
    }

    @objc private func startHourButtonPressed() {
        hourButtonPressed(start: true)
    }

    @objc private func startMinuteButtonPressed() {
        minuteButtonPressed(start: true)
    }

    @objc private func endHourButtonPressed() {
        hourButtonPressed(start: false)
    }

    @objc private func endMinuteButtonPressed() {
        minuteButtonPressed(start: false)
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

    public func resetCellFrame() {
        if shouldSetFrame && contentPanel.frame.origin.x < 0 {
            resetPanel()
        }
    }

    public func canReset() -> Bool {
        return shouldSetFrame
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
        msgLabel.text = "Time period \(dataModel.index + 1)"
        if dataModel.startHour >= 0 && dataModel.startHour < hourList.count {
            startHourButton.setTitle(hourList[dataModel.startHour], for: .normal)
        }
        if dataModel.startMinuteGear >= 0 && dataModel.startMinuteGear < currentMinuteGearList.count {
            startMinuteButton.setTitle(currentMinuteGearList[dataModel.startMinuteGear], for: .normal)
        }
        if dataModel.endHour >= 0 && dataModel.endHour < hourList.count {
            endHourButton.setTitle(hourList[dataModel.endHour], for: .normal)
        }
        if dataModel.endMinuteGear >= 0 && dataModel.endMinuteGear < currentMinuteGearList.count {
            endMinuteButton.setTitle(currentMinuteGearList[dataModel.endMinuteGear], for: .normal)
        }
        intervalMsgLabel.text = "Report Interval \(dataModel.index + 1)"
        intervalTextField.text = MKValid.safeString(dataModel.interval)
    }

    private func hourButtonPressed(start: Bool) {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
        let hourButton = start ? startHourButton : endHourButton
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
            hourButton.setTitle(self.hourList[currentRow], for: .normal)
            let minuteButton = start ? self.startMinuteButton : self.endMinuteButton
            if currentRow == self.hourList.count - 1 {
                // 选中了24点
                minuteButton.setTitle("00", for: .normal)
                minuteButton.isEnabled = false
            } else {
                minuteButton.isEnabled = true
            }
            self.delegate?.mk_loraModuleTimeSegmentedCellHourButtonPressed(self.dataModel?.index ?? 0, start: start, hour: currentRow)
        }
    }

    private func minuteButtonPressed(start: Bool) {
        if contentPanel.frame.origin.x < 0 {
            resetPanel()
            return
        }
        let minuteButton = start ? startMinuteButton : endMinuteButton

        var selectedRow = 0
        for i in 0..<currentMinuteGearList.count {
            if minuteButton.titleLabel?.text == currentMinuteGearList[i] {
                selectedRow = i
                break
            }
        }

        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: currentMinuteGearList, selectedRow: selectedRow) { [weak self] currentRow in
            guard let self = self else { return }
            minuteButton.setTitle(self.currentMinuteGearList[currentRow], for: .normal)
            self.delegate?.mk_loraModuleTimeSegmentedCellMinuteGearButtonPressed(self.dataModel?.index ?? 0, start: start, minuteGear: currentRow)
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

    private lazy var startHourButton: UIButton = {
        let startHourButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                                   target: self,
                                                                   action: #selector(startHourButtonPressed))
        return startHourButton
    }()

    private lazy var startMinuteButton: UIButton = {
        let startMinuteButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                                     target: self,
                                                                     action: #selector(startMinuteButtonPressed))
        return startMinuteButton
    }()

    private lazy var toLabel: UILabel = {
        let toLabel = UILabel()
        toLabel.textColor = MKColor.defaultText
        toLabel.textAlignment = .center
        toLabel.font = MKFont.font(12)
        toLabel.text = "to"
        return toLabel
    }()

    private lazy var endHourButton: UIButton = {
        let endHourButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                                 target: self,
                                                                 action: #selector(endHourButtonPressed))
        return endHourButton
    }()

    private lazy var endMinuteButton: UIButton = {
        let endMinuteButton = MKSwiftUIAdaptor.createRoundedButton(title: "00",
                                                                   target: self,
                                                                   action: #selector(endMinuteButtonPressed))
        return endMinuteButton
    }()

    private lazy var intervalMsgLabel: UILabel = {
        let intervalMsgLabel = UILabel()
        intervalMsgLabel.textColor = MKColor.defaultText
        intervalMsgLabel.textAlignment = .left
        intervalMsgLabel.font = MKFont.font(13)
        return intervalMsgLabel
    }()

    private lazy var intervalTextField: MKSwiftTextField = {
        let intervalTextField = MKSwiftUIAdaptor.createTextField(text: "",
                                                                 placeholder: "30 - 86400",
                                                                 textType: .realNumberOnly,
                                                                 maxLen: 5)
        intervalTextField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.delegate?.mk_loraModuleTimeSegmentedCellReportIntervalChanged(self.dataModel?.index ?? 0, interval: text)
        }
        return intervalTextField
    }()

    private lazy var intervalUnitLabel: UILabel = {
        let intervalUnitLabel = UILabel()
        intervalUnitLabel.textColor = MKColor.defaultText
        intervalUnitLabel.textAlignment = .left
        intervalUnitLabel.font = MKFont.font(12)
        intervalUnitLabel.text = "S"
        return intervalUnitLabel
    }()
}

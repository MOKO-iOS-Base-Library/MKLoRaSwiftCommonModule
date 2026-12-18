//
//  MKLoRaSwiftMotionModeController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftMotionModeController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftMotionModePageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextFieldCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextFieldCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftTextSwitchCellModel] = []

    private var section7List: [MKSwiftTextFieldCellModel] = []

    private var section8List: [MKSwiftTextButtonCellModel] = []

    private var section9List: [MKSwiftTextSwitchCellModel] = []

    private var section10List: [MKSwiftTextFieldCellModel] = []

    private var section11List: [MKSwiftTextButtonCellModel] = []

    private var section12List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func configMotionModeEvents(_ isOn: Bool, index: Int) {
        if index == 0 {
            // Fix On Start
            pageProtocol?.fixOnStart = isOn
        } else if index == 1 {
            // Fix In Trip
            pageProtocol?.fixInTrip = isOn
        } else if index == 2 {
            // Fix On End
            pageProtocol?.fixOnEnd = isOn
        } else if index == 3 {
            // Fix On Stationary State
            pageProtocol?.fixOnStationary = isOn
        } else if index == 4 {
            // Notify Event On Start
            pageProtocol?.notifyEventOnStart = isOn
        } else if index == 5 {
            // Notify Event In Trip
            pageProtocol?.notifyEventInTrip = isOn
        } else if index == 6 {
            // Notify Event On End
            pageProtocol?.notifyEventOnEnd = isOn
        }
        fetchEventModel(index)?.isOn = isOn
    }

    // MARK: - Private method

    private func fetchEventModel(_ index: Int) -> MKSwiftTextSwitchCellModel? {
        if index == 0 {
            // Fix On Start
            return section0List.first
        }
        if index == 1 {
            // Fix In Trip
            return section3List.first
        }
        if index == 2 {
            // Fix On End
            return section6List.first
        }
        if index == 3 {
            // Fix On Stationary State
            return section9List.first
        }
        if index == 4 {
            // Notify Event On Start
            return section12List.first
        }
        if index == 5 {
            // Notify Event In Trip
            return section12List.mk_objectOrNil(at: 1)
        }
        return section12List.mk_objectOrNil(at: 2)
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()
        loadSection9Datas()
        loadSection10Datas()
        loadSection11Datas()
        loadSection12Datas()

        for _ in 0..<13 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Fix On Start"
        cellModel.isOn = pageProtocol?.fixOnStart ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        if hideFixCountOnStart {
            return
        }
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Number Of Fix On Start"
        cellModel.textPlaceholder = fixCountOnStartPlaceholder
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 3
        cellModel.textFieldValue = pageProtocol?.numberOfFixOnStart ?? ""
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        if hideStrategy {
            return
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Pos-Strategy On Start"
        cellModel.dataList = motionPosStrategyDataList()
        cellModel.dataListIndex = pageProtocol?.posStrategyOnStart ?? 0
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 1
        cellModel.msg = "Fix In Trip"
        cellModel.isOn = pageProtocol?.fixInTrip ?? false
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 1
        cellModel.msg = "Report Interval In Trip"
        cellModel.textPlaceholder = "10~86400"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 5
        cellModel.unit = "s"
        cellModel.textFieldValue = pageProtocol?.reportIntervalInTrip ?? ""
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        if hideStrategy {
            return
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Pos-Strategy In Trip"
        cellModel.dataList = motionPosStrategyInTripDataList()
        cellModel.dataListIndex = pageProtocol?.posStrategyInTrip ?? 0
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 2
        cellModel.msg = "Fix On End"
        cellModel.isOn = pageProtocol?.fixOnEnd ?? false
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Trip End Timeout"
        cellModel1.textPlaceholder = tripEndTimeoutPlaceholder
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 3
        cellModel1.unit = "x10s"
        cellModel1.textFieldValue = pageProtocol?.tripEndTimeout ?? ""
        section7List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Number Of Fix On End"
        cellModel2.textPlaceholder = numberOfFixOnEndPlaceholder
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = ""
        cellModel2.textFieldValue = pageProtocol?.numberOfFixOnEnd ?? ""
        section7List.append(cellModel2)

        let cellModel3 = MKSwiftTextFieldCellModel()
        cellModel3.index = 4
        cellModel3.msg = "Report Interval On End"
        cellModel3.textPlaceholder = "10~300"
        cellModel3.textFieldType = .realNumberOnly
        cellModel3.maxLength = 3
        cellModel3.unit = "s"
        cellModel3.textFieldValue = pageProtocol?.reportIntervalOnEnd ?? ""
        section7List.append(cellModel3)
    }

    private func loadSection8Datas() {
        if hideStrategy {
            return
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Pos-Strategy On End"
        cellModel.dataList = motionPosStrategyDataList()
        cellModel.dataListIndex = pageProtocol?.posStrategyOnEnd ?? 0
        section8List.append(cellModel)
    }

    private func loadSection9Datas() {
        if hideStationary {
            return
        }
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 3
        cellModel.msg = "Fix On Stationary State"
        cellModel.isOn = pageProtocol?.fixOnStationary ?? false
        section9List.append(cellModel)
    }

    private func loadSection10Datas() {
        if hideStationary {
            return
        }
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 5
        cellModel.msg = "Report Interval On Stationary"
        cellModel.textPlaceholder = "1~14400"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 5
        cellModel.unit = "Mins"
        cellModel.textFieldValue = pageProtocol?.reportIntervalOnStationary ?? ""
        section10List.append(cellModel)
    }

    private func loadSection11Datas() {
        if hideStrategy || hideStationary {
            return
        }
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 3
        cellModel.msg = "Pos-Strategy On Stationary"
        cellModel.dataList = motionPosStrategyDataList()
        cellModel.dataListIndex = pageProtocol?.posStrategyOnStationary ?? 0
        section11List.append(cellModel)
    }

    private func loadSection12Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 4
        cellModel1.msg = "Notify Event On Start"
        cellModel1.isOn = pageProtocol?.notifyEventOnStart ?? false
        section12List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 5
        cellModel2.msg = "Notify Event In Trip"
        cellModel2.isOn = pageProtocol?.notifyEventInTrip ?? false
        section12List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 6
        cellModel3.msg = "Notify Event On End"
        cellModel3.isOn = pageProtocol?.notifyEventOnEnd ?? false
        section12List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Motion Mode"
        setNavTitleFont(MKFont.font(15))
        if let title = pageProtocol?.pageTitle, MKValid.isStringValid(title) {
            defaultTitle = title
        }
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        if let saveIcon = pageProtocol?.motionModePageSaveIcon() {
            rightButton.setImage(saveIcon, for: .normal)
        }
        if let titleFont = pageProtocol?.motionModePageNavTitleFont() {
            setNavTitleFont(titleFont)
        }
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    // MARK: - Positioning Strategy data lists

    /// OnStart / OnEnd / OnStationary 的 Positioning Strategy 下拉列表。
    /// 可通过 protocol 的 posStrategyDataList 提供。
    private func motionPosStrategyDataList() -> [String] {
        let list = pageProtocol?.posStrategyDataList ?? []
        if !list.isEmpty {
            return list
        }
        return ["BLE", "GPS", "BLE+GPS", "BLE*GPS"]
    }

    /// InTrip 的 Positioning Strategy 下拉列表（多一个 BLE&GPS）。
    /// 可通过 protocol 的 posStrategyInTripDataList 提供。
    private func motionPosStrategyInTripDataList() -> [String] {
        let list = pageProtocol?.posStrategyInTripDataList ?? []
        if !list.isEmpty {
            return list
        }
        return ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    // MARK: - protocol optional configs

    private func sectionRowCount(_ section: Int) -> Int {
        switch section {
        case 0: return section0List.count
        case 1: return section1List.count
        case 2: return section2List.count
        case 3: return section3List.count
        case 4: return section4List.count
        case 5: return section5List.count
        case 6: return section6List.count
        case 7: return section7List.count
        case 8: return section8List.count
        case 9: return section9List.count
        case 10: return section10List.count
        case 11: return section11List.count
        case 12: return section12List.count
        default: return 0
        }
    }

    private var hideFixCountOnStart: Bool {
        pageProtocol?.hideFixCountOnStart ?? false
    }

    private var hideStationary: Bool {
        pageProtocol?.hideStationary ?? false
    }

    private var hideStrategy: Bool {
        pageProtocol?.hideStrategy ?? false
    }

    private var fixCountOnStartPlaceholder: String {
        let value = pageProtocol?.fixCountOnStartPlaceholder ?? ""
        if MKValid.isStringValid(value) {
            return value
        }
        return "1~10"
    }

    private var tripEndTimeoutPlaceholder: String {
        let value = pageProtocol?.tripEndTimeoutPlaceholder ?? ""
        if MKValid.isStringValid(value) {
            return value
        }
        return "1~180"
    }

    private var numberOfFixOnEndPlaceholder: String {
        let value = pageProtocol?.numberOfFixOnEndPlaceholder ?? ""
        if MKValid.isStringValid(value) {
            return value
        }
        return "1~10"
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftMotionModeController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        let count = sectionRowCount(section)
        if count == 0 {
            return 0
        }
        if section == 0 || section == 3 || section == 6 || section == 9 || section == 12 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        if section < headerList.count {
            headerView.headerModel = headerList[section]
        }
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftMotionModeController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sectionRowCount(section)
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 7 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 8 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 9 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section9List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 10 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section10List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 11 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section11List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section12List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField 内容发送改变时的回调事件
extension MKLoRaSwiftMotionModeController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Number Of Fix On Start
            section1List[0].textFieldValue = textValue
            pageProtocol?.numberOfFixOnStart = textValue
            return
        }
        if index == 1 {
            // Report Interval In Trip
            section4List[0].textFieldValue = textValue
            pageProtocol?.reportIntervalInTrip = textValue
            return
        }
        if index == 2 {
            // Trip End Timeout
            section7List[0].textFieldValue = textValue
            pageProtocol?.tripEndTimeout = textValue
            return
        }
        if index == 3 {
            // Number Of Fix On End
            section7List[1].textFieldValue = textValue
            pageProtocol?.numberOfFixOnEnd = textValue
            return
        }
        if index == 4 {
            // Report Interval On End
            section7List[2].textFieldValue = textValue
            pageProtocol?.reportIntervalOnEnd = textValue
            return
        }
        if index == 5 {
            // Report Interval On Stationary
            section10List[0].textFieldValue = textValue
            pageProtocol?.reportIntervalOnStationary = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
extension MKLoRaSwiftMotionModeController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        configMotionModeEvents(isOn, index: index)
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKLoRaSwiftMotionModeController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Pos-Strategy On Start
            section2List[0].dataListIndex = dataListIndex
            pageProtocol?.posStrategyOnStart = dataListIndex
            return
        }
        if index == 1 {
            // Pos-Strategy In Trip
            section5List[0].dataListIndex = dataListIndex
            pageProtocol?.posStrategyInTrip = dataListIndex
            return
        }
        if index == 2 {
            // Pos-Strategy On End
            section8List[0].dataListIndex = dataListIndex
            pageProtocol?.posStrategyOnEnd = dataListIndex
            return
        }
        if index == 3 {
            // Pos-Strategy On Stationary
            section11List[0].dataListIndex = dataListIndex
            pageProtocol?.posStrategyOnStationary = dataListIndex
            return
        }
    }
}

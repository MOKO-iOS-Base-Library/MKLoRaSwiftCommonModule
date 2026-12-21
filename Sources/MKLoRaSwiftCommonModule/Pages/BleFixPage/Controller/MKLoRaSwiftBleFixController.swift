//
//  MKLoRaSwiftBleFixController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 对应 OC `MKFilterBleFixController`：通用的 Bluetooth Fix 入口页面。
/// 业务模块实现 `MKLoRaSwiftBleFixPageProtocol` 后，直接赋值 pageProtocol 即可。
public class MKLoRaSwiftBleFixController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftBleFixPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []    // TextFieldCell × 2
    private var section1List: [MKLoRaSwiftFilterRelationshipCellModel] = []   // FilterRelationshipCell × 2
    private var section2List: [MKSwiftNormalSliderCellModel] = [] // NormalSliderCell × 1
    private var section3List: [MKLoRaSwiftFilterRelationshipCellModel] = []   // FilterRelationshipCell × 1
    private var section4List: [MKSwiftSettingTextCellModel] = []  // SettingTextCell × 3
    private var section5List: [MKSwiftSettingTextCellModel] = []  // SettingTextCell × 0 or 1

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 本页面禁止右划退出手势
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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

    private func saveDataToDevice() {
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()

        let hasSection5 = hasPayloadContentsSection
        if hasSection5 {
            loadSection5Datas()
        }

        // 构建 header：section0~4 始终存在（5 个），section5 可选
        let sectionCount = hasSection5 ? 6 : 5
        headerList.removeAll()
        for _ in 0..<sectionCount {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Positioning Timeout"
        cellModel1.textPlaceholder = "1~10"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = pageProtocol?.timeout ?? ""
        cellModel1.maxLength = 2
        cellModel1.unit = "S"
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Number Of MAC"
        cellModel2.textPlaceholder = "1~15"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = pageProtocol?.number ?? ""
        cellModel2.maxLength = 2
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        // Mechanism cell（可选，硬件不支持 Bluetooth Fix Mechanism 时跳过）
        let priorityList = pageProtocol?.priorityDataList() ?? []
        if !priorityList.isEmpty {
            let mechanismCell = MKLoRaSwiftFilterRelationshipCellModel()
            mechanismCell.index = 0
            mechanismCell.msg = "Bluetooth Fix Mechanism"
            mechanismCell.dataList = priorityList
            mechanismCell.dataListIndex = pageProtocol?.priority ?? 0
            section1List.append(mechanismCell)
        }

        // PHY cell（可选，硬件不支持 PHY 时跳过）
        let phyList = pageProtocol?.phyDataList() ?? []
        if !phyList.isEmpty {
            let phyCell = MKLoRaSwiftFilterRelationshipCellModel()
            phyCell.index = 1
            phyCell.msg = "Scanning Type/PHY"
            phyCell.dataList = phyList
            phyCell.dataListIndex = pageProtocol?.phy ?? 0
            section1List.append(phyCell)
        }
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalSliderCellModel()
        cellModel.index = 0
        cellModel.msg = MKSwiftUIAdaptor.createAttributedString(strings: ["RSSI Filter", "   (-127dBm ~ 0dBm)"],
                                                                fonts: [MKFont.font(15), MKFont.font(13)],
                                                                colors: [MKColor.defaultText, MKColor.rgb(223, 223, 223)])
        cellModel.changed = true
        cellModel.noteMsgColor = MKColor.rgb(223, 223, 223)
        cellModel.leftNoteMsg = "*The device will uplink valid ADV data with RSSI no less than"
        cellModel.rightNoteMsg = "."
        cellModel.sliderValue = pageProtocol?.rssi ?? 0
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKLoRaSwiftFilterRelationshipCellModel()
        cellModel.index = 2
        cellModel.msg = "Filter Relationship"
        cellModel.dataList = pageProtocol?.relationshipDataList() ?? []
        cellModel.dataListIndex = pageProtocol?.relationship ?? 0
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let titles = ["Filter by MAC", "Filter by ADV Name", "Filter by Raw Data"]
        for title in titles {
            let cellModel = MKSwiftSettingTextCellModel()
            cellModel.leftMsg = title
            section4List.append(cellModel)
        }
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = pageProtocol?.payloadContentsTitle() ?? "Report Contents Selection"
        section5List.append(cellModel)
    }

    // MARK: - UI

    private var hasPayloadContentsSection: Bool {
        pageProtocol?.hasPayloadContentsSection() ?? false
    }

    private func loadSubViews() {
        var title = "Bluetooth Fix"
        if let tmpTitle = pageProtocol?.pageTitle, MKValid.isStringValid(tmpTitle) {
            title = tmpTitle
        }
        defaultTitle = title
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftBleFixController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2 {
            return 90
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 2 || section == 5 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 4 {
            // Filter by MAC / ADV Name / Raw Data
            if indexPath.row == 0 {
                pageProtocol?.bleFixPagePushFilterByMac(from: self)
                return
            }
            if indexPath.row == 1 {
                pageProtocol?.bleFixPagePushFilterByAdvName(from: self)
                return
            }
            if indexPath.row == 2 {
                pageProtocol?.bleFixPagePushFilterByRawData(from: self)
                return
            }
            return
        }
        if indexPath.section == 5 {
            pageProtocol?.bleFixPagePushPayloadContents(from: self)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftBleFixController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        if section == 3 { return section3List.count }
        if section == 4 { return section4List.count }
        if section == 5 { return section5List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKLoRaSwiftFilterRelationshipCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftNormalSliderCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKLoRaSwiftFilterRelationshipCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        // section4 / section5: SettingTextCell
        let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
        cell.dataModel = (indexPath.section == 4)
            ? section4List[indexPath.row]
            : section5List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftBleFixController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Positioning Timeout
            pageProtocol?.timeoutTextFieldValueChanged(textValue)
            section0List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            // Number Of MAC
            pageProtocol?.numberOfMACTextFieldValueChanged(textValue)
            section0List[1].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftNormalSliderCellDelegate
extension MKLoRaSwiftBleFixController: MKSwiftNormalSliderCellDelegate {

    public func mk_normalSliderValueChanged(_ value: Int, index: Int) {
        if index == 0 {
            // RSSI Filter
            pageProtocol?.rssiSliderValueChanged(value)
            section2List[0].sliderValue = value
            return
        }
    }
}

// MARK: - MKLoRaSwiftFilterRelationshipCellDelegate
extension MKLoRaSwiftBleFixController: MKLoRaSwiftFilterRelationshipCellDelegate {

    public func mk_loraFilterRelationshipChanged(_ index: Int, dataListIndex: Int) {
        if index == 0 {
            // Bluetooth Fix Mechanism
            pageProtocol?.priorityChanged(dataListIndex)
            if !section1List.isEmpty {
                section1List[0].dataListIndex = dataListIndex
            }
            return
        }
        if index == 1 {
            // Scanning Type/PHY
            pageProtocol?.phyChanged(dataListIndex)
            if section1List.count > 1 {
                section1List[1].dataListIndex = dataListIndex
            }
            return
        }
        if index == 2 {
            // Filter Relationship
            pageProtocol?.relationshipChanged(dataListIndex)
            if !section3List.isEmpty {
                section3List[0].dataListIndex = dataListIndex
            }
            return
        }
    }
}

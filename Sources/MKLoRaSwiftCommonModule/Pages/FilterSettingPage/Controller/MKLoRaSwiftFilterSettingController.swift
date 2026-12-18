//
//  MKLoRaSwiftFilterSettingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterSettingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterSettingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalSliderCellModel] = []
    private var section1List: [MKLoRaSwiftFilterRelationshipCellModel] = []
    private var section2List: [MKSwiftNormalTextCellModel] = []
    private var section3List: [MKLoRaSwiftFilterRelationshipCellModel] = []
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

    private var showDuplicateDataFilter: Bool {
        pageProtocol?.filterSettingPageShowDuplicateDataFilter() ?? false
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        var sectionCount = 3
        if showDuplicateDataFilter {
            loadSection3Datas()
            sectionCount = 4
        }

        for _ in 0..<sectionCount {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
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
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKLoRaSwiftFilterRelationshipCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Scanning Type/PHY"
        cellModel1.dataList = ["1M PHY (BLE 4.x)", "1M PHY (BLE 5)", "1M PHY(BLE4.x+BLE5)",
                               "Coded PHY(BLE 5)"]
        cellModel1.dataListIndex = pageProtocol?.phy ?? 0
        section1List.append(cellModel1)

        let cellModel2 = MKLoRaSwiftFilterRelationshipCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Filter Relationship"
        cellModel2.dataList = ["Null", "Only MAC", "Only ADV Name", "Only Raw Data", "ADV Name & Raw Data", "MAC & ADV Name & Raw Data", "ADV Name | Raw Data"]
        cellModel2.dataListIndex = pageProtocol?.relationship ?? 0
        section1List.append(cellModel2)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "Filter by MAC"
        cellModel1.showRightIcon = true
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Filter by ADV Name"
        cellModel2.showRightIcon = true
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.leftMsg = "Filter by Raw Data"
        cellModel3.showRightIcon = true
        section2List.append(cellModel3)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKLoRaSwiftFilterRelationshipCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Duplicate Data Filter"
        var dataFilterList: [String] = []
        if let list = pageProtocol?.dataFilterList() {
            dataFilterList = list
        }
        if dataFilterList.isEmpty {
            dataFilterList = ["No", "MAC", "MAC+Data Type", "MAC+Raw Data"]
        }
        cellModel1.dataList = dataFilterList
        cellModel1.dataListIndex = pageProtocol?.dataFilter ?? 0
        section3List.append(cellModel1)
    }

    // MARK: - UI

    private func loadSubViews() {
        var title = "Bluetooth Filter Settings"
        if let tmpTitle = pageProtocol?.filterSettingPageTitle(), MKValid.isStringValid(tmpTitle) {
            title = tmpTitle
        }
        defaultTitle = title
        setNavTitleFont(MKFont.font(15))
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
extension MKLoRaSwiftFilterSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 90
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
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
        if indexPath.section != 2 {
            return
        }
        if indexPath.row == 0 {
            // Filter by MAC
            pageProtocol?.filterSettingPagePushFilterByMac(from: self)
            return
        }
        if indexPath.row == 1 {
            // Filter by ADV Name
            pageProtocol?.filterSettingPagePushFilterByAdvName(from: self)
            return
        }
        if indexPath.row == 2 {
            // Filter by Raw Data
            pageProtocol?.filterSettingPagePushFilterByRawData(from: self)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        if section == 3 { return section3List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftNormalSliderCell.initCellWithTableView(tableView)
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
        if indexPath.section == 3 {
            let cell = MKLoRaSwiftFilterRelationshipCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftNormalSliderCellDelegate
/// slider值发生改变的回调事件
/// - Parameters:
///   - value: 当前slider的值
///   - index: 当前cell所在的index
extension MKLoRaSwiftFilterSettingController: MKSwiftNormalSliderCellDelegate {

    public func mk_normalSliderValueChanged(_ value: Int, index: Int) {
        if index == 0 {
            // RSSI Filter
            pageProtocol?.rssi = value
            let cellModel = section0List[0]
            cellModel.sliderValue = value
            return
        }
    }
}

// MARK: - MKLoRaSwiftFilterRelationshipCellDelegate
extension MKLoRaSwiftFilterSettingController: MKLoRaSwiftFilterRelationshipCellDelegate {

    public func mk_loraFilterRelationshipChanged(_ index: Int, dataListIndex: Int) {
        if index == 0 {
            // Scanning Type/PHY
            pageProtocol?.phy = dataListIndex
            let cellModel = section1List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Filter Relationship
            pageProtocol?.relationship = dataListIndex
            let cellModel = section1List[1]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 2 {
            // Duplicate Data Filter
            pageProtocol?.dataFilter = dataListIndex
            let cellModel = section3List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

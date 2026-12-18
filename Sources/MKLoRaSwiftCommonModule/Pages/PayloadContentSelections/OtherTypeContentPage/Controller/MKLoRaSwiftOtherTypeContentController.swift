//
//  MKLoRaSwiftOtherTypeContentController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftOtherTypeContentController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftOtherTypeContentPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    /// 开启扩展字段时的第一个分组（MAC Address / RSSI / Timestamp）
    private var section0List: [MKSwiftTextSwitchCellModel] = []

    /// 未开启扩展字段时的第一个分组（Data block Options）
    private var section0OptionsList: [MKLoRaSwiftOtherAddOptionsCellModel] = []

    /// 开启扩展字段时的第二个分组（Data block Options）
    private var section1List: [MKLoRaSwiftOtherAddOptionsCellModel] = []

    /// 未开启扩展字段时的第二个分组（数据块）
    private var section1BlocksList: [MKLoRaSwiftOtherTypeContentCellModel] = []

    /// 开启扩展字段时的第三个分组（数据块）
    private var section2List: [MKLoRaSwiftOtherTypeContentCellModel] = []

    /// 开启扩展字段时的第四个分组（Raw data）
    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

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
        var optionList: [[String: Any]] = []
        let dataList = dataBlockList()
        for (i, cellModel) in dataList.enumerated() {
            if !MKValid.isStringValid(cellModel.startIndex) || !MKValid.isStringValid(cellModel.endIndex) {
                MKSwiftHudManager.shared.hide()
                view.showCentralToast("Data block \(i + 1) Params Error")
                return
            }
            var optionDict: [String: Any] = [:]
            optionDict["dataType"] = MKValid.safeString(cellModel.dataType)
            optionDict["minIndex"] = Int(cellModel.startIndex) ?? 0
            optionDict["maxIndex"] = Int(cellModel.endIndex) ?? 0
            optionList.append(optionDict)
        }
        pageProtocol?.configBlockOptionList(optionList, sucBlock: { [weak self] in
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
        if showExtendedFields() {
            loadSection2Datas()
            loadSection3Datas()
        }
        let sectionCount = showExtendedFields() ? 4 : 2
        for _ in 0..<sectionCount {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        if !showExtendedFields() {
            loadOptionsDatas()
            return
        }
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "MAC Address"
        cellModel1.isOn = pageProtocol?.macAddress ?? false
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "RSSI"
        cellModel2.isOn = pageProtocol?.rssi ?? false
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Timestamp"
        cellModel3.isOn = pageProtocol?.timestamp ?? false
        section0List.append(cellModel3)
    }

    private func loadSection1Datas() {
        if showExtendedFields() {
            loadOptionsDatas()
            return
        }
        loadBlockDatas()
    }

    private func loadSection2Datas() {
        loadBlockDatas()
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 3
        cellModel1.msg = "Raw data - Advertising"
        cellModel1.isOn = pageProtocol?.advertising ?? false
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 4
        cellModel2.msg = "Raw data - Response"
        cellModel2.isOn = pageProtocol?.response ?? false
        section3List.append(cellModel2)
    }

    private func loadOptionsDatas() {
        let cellModel = MKLoRaSwiftOtherAddOptionsCellModel()
        cellModel.index = 0
        cellModel.msg = "Data block Options"
        if showExtendedFields() {
            section1List.append(cellModel)
        } else {
            section0OptionsList.append(cellModel)
        }
    }

    private func loadBlockDatas() {
        var dataList = dataBlockList()
        for (i, model) in (pageProtocol?.blockList ?? []).enumerated() {
            let cellModel = MKLoRaSwiftOtherTypeContentCellModel()
            cellModel.blockNumber = 0
            cellModel.blockIndex = i
            cellModel.msg = "Data block \(i + 1)"
            cellModel.dataType = MKValid.safeString(model["dataType"] as? String)
            cellModel.startIndex = "\(model["minIndex"] as? Int ?? 0)"
            cellModel.endIndex = "\(model["maxIndex"] as? Int ?? 0)"
            cellModel.unitMsg = "Byte"
            dataList.append(cellModel)
        }
        setBlockList(dataList)
    }

    // MARK: - private method

    private func showExtendedFields() -> Bool {
        pageProtocol?.contentPageShowExtendedFields() ?? false
    }

    private func dataBlockList() -> [MKLoRaSwiftOtherTypeContentCellModel] {
        showExtendedFields() ? section2List : section1BlocksList
    }

    private func setBlockList(_ dataList: [MKLoRaSwiftOtherTypeContentCellModel]) {
        if showExtendedFields() {
            section2List = dataList
        } else {
            section1BlocksList = dataList
        }
    }

    private func dataBlockSection() -> Int {
        showExtendedFields() ? 2 : 1
    }

    // MARK: - UI

    private func loadSubViews() {
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        defaultTitle = "Other Type Content"
        setNavTitleFont(MKFont.font(15))
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftOtherTypeContentController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        (section == dataBlockSection()) ? 0 : 10
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftOtherTypeContentController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return showExtendedFields() ? section0List.count : section0OptionsList.count
        }
        if section == 1 {
            return showExtendedFields() ? section1List.count : section1BlocksList.count
        }
        if showExtendedFields() && section == 2 {
            return section2List.count
        }
        if showExtendedFields() && section == 3 {
            return section3List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if showExtendedFields() && (indexPath.section == 0 || indexPath.section == 3) {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = (indexPath.section == 0) ? section0List[indexPath.row] : section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let optionsSection = showExtendedFields() ? 1 : 0
        if indexPath.section == optionsSection {
            let cell = MKLoRaSwiftOtherAddOptionsCell.initCellWithTableView(tableView)
            cell.dataModel = showExtendedFields() ? section1List[indexPath.row] : section0OptionsList[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftOtherTypeContentCell.initCellWithTableView(tableView)
        cell.dataModel = dataBlockList()[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
extension MKLoRaSwiftOtherTypeContentController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if !showExtendedFields() {
            return
        }
        if index == 0 {
            pageProtocol?.macAddress = isOn
            if section0List.count > 0 {
                section0List[0].isOn = isOn
            }
            return
        }
        if index == 1 {
            pageProtocol?.rssi = isOn
            if section0List.count > 1 {
                section0List[1].isOn = isOn
            }
            return
        }
        if index == 2 {
            pageProtocol?.timestamp = isOn
            if section0List.count > 2 {
                section0List[2].isOn = isOn
            }
            return
        }
        if index == 3 {
            pageProtocol?.advertising = isOn
            if section3List.count > 0 {
                section3List[0].isOn = isOn
            }
            return
        }
        if index == 4 {
            pageProtocol?.response = isOn
            if section3List.count > 1 {
                section3List[1].isOn = isOn
            }
            return
        }
    }
}

// MARK: - MKLoRaSwiftOtherAddOptionsCellDelegate
extension MKLoRaSwiftOtherTypeContentController: MKLoRaSwiftOtherAddOptionsCellDelegate {

    public func mk_loraModuleOtherAddOptionsCellAddPressed(_ index: Int) {
        var dataList = dataBlockList()
        if dataList.count >= 10 {
            view.showCentralToast("You can set up to 10 data blocks!")
            return
        }
        let cellModel = MKLoRaSwiftOtherTypeContentCellModel()
        cellModel.blockNumber = 0
        cellModel.blockIndex = dataList.count
        cellModel.msg = "Data block \(dataList.count + 1)"
        cellModel.unitMsg = "Byte"
        dataList.append(cellModel)
        setBlockList(dataList)
        tableView.mk_reloadSection(dataBlockSection(), with: .none)
    }
}

// MARK: - MKLoRaSwiftOtherTypeContentCellDelegate
extension MKLoRaSwiftOtherTypeContentController: MKLoRaSwiftOtherTypeContentCellDelegate {

    public func mk_loraModuleOtherCellDeleted(_ blockNumber: Int, blockIndex: Int) {
        if blockNumber != 0 {
            return
        }
        var dataList = dataBlockList()
        if dataList.isEmpty || blockIndex >= dataList.count {
            return
        }
        dataList.remove(at: blockIndex)
        for (i, cellModel) in dataList.enumerated() {
            cellModel.blockIndex = i
            cellModel.msg = "Data block \(i + 1)"
        }
        setBlockList(dataList)
        tableView.mk_reloadSection(dataBlockSection(), with: .none)
    }

    public func mk_loraModuleOtherCellDataTypeChanged(_ dataType: String, blockNumber: Int, blockIndex: Int) {
        if blockNumber != 0 {
            return
        }
        let dataList = dataBlockList()
        if dataList.isEmpty || blockIndex >= dataList.count {
            return
        }
        dataList[blockIndex].dataType = dataType
    }

    public func mk_loraModuleOtherCellStartIndexChanged(_ startIndex: String, blockNumber: Int, blockIndex: Int) {
        if blockNumber != 0 {
            return
        }
        let dataList = dataBlockList()
        if dataList.isEmpty || blockIndex >= dataList.count {
            return
        }
        dataList[blockIndex].startIndex = startIndex
    }

    public func mk_loraModuleOtherCellEndIndexChanged(_ endIndex: String, blockNumber: Int, blockIndex: Int) {
        if blockNumber != 0 {
            return
        }
        let dataList = dataBlockList()
        if dataList.isEmpty || blockIndex >= dataList.count {
            return
        }
        dataList[blockIndex].endIndex = endIndex
    }
}

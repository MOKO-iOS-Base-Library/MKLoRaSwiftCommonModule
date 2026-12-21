//
//  MKLoRaSwiftFilterByOtherController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftFilterByOtherController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftFilterByOtherPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []
    private var section1List: [MKSwiftFilterByRawDataCellModel] = []
    private var section2List: [MKSwiftTextButtonCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        configDataToDevice()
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

    private func configDataToDevice() {
        var list: [MKLoRaSwiftFilterRawAdvDataModel] = []
        for cellModel in section1List {
            let model = MKLoRaSwiftFilterRawAdvDataModel()
            model.dataType = cellModel.dataType
            model.maxIndex = Int(cellModel.maxIndex) ?? 0
            model.minIndex = Int(cellModel.minIndex) ?? 0
            model.rawData = cellModel.rawData
            if !model.validParams() {
                view.showCentralToast("Filter by Raw Adv Data Params Error")
                return
            }
            list.append(model)
        }
        for cellModel in section1List {
            if !MKValid.isStringValid(cellModel.dataType) || cellModel.dataType == "00" {
                cellModel.maxIndex = "0"
                cellModel.minIndex = "0"
            }
        }
        tableView.mk_reloadSection(1, with: .none)
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configWithRawDataList(list, relationship: loadCurrentRelationship(), sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Setup succeed!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    private func loadFilterRelationshipList() -> [String] {
        if section1List.count == 1 {
            return ["A"]
        }
        if section1List.count == 2 {
            return ["A & B", "A | B"]
        }
        if section1List.count == 3 {
            return ["A & B & C", "(A & B) | C", "A | B | C"]
        }
        return []
    }

    private func loadFilterRelationshipIndex() -> Int {
        if section1List.count == 2 && pageProtocol?.relationship == 2 {
            //["A & B","A | B"]
            //当前设备为A | B
            return 1
        }
        if section1List.count == 3 {
            //["A & B & C","(A & B) | C","A | B | C"]
            if pageProtocol?.relationship == 4 {
                return 1
            }
            if pageProtocol?.relationship == 5 {
                return 2
            }
        }
        return 0
    }

    private func loadCurrentRelationship() -> MKLoRaSwiftFilterByOtherType {
        let cellModel = section2List[0]
        if section1List.count == 1 {
            //["A"]
            return .a
        }
        if section1List.count == 2 {
            //["A & B","A | B"]
            if cellModel.dataListIndex == 0 {
                return .ab
            }
            return .aOrB
        }
        if section1List.count == 3 {
            //["A & B & C","(A & B) | C","A | B | C"]
            if cellModel.dataListIndex == 0 {
                return .abc
            }
            if cellModel.dataListIndex == 1 {
                return .abOrC
            }
            if cellModel.dataListIndex == 2 {
                return .aOrBOrC
            }
        }
        return .aOrBOrC
    }

    private func valueString(_ value: Any?) -> String {
        if let str = value as? String {
            return str
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return ""
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Other"
        cellModel.isOn = pageProtocol?.isOn ?? false
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let rawDataList = pageProtocol?.rawDataList ?? []
        for i in 0..<rawDataList.count {
            let dic = rawDataList[i]
            let cellModel = MKSwiftFilterByRawDataCellModel()
            if i == 0 {
                //Condition A
                cellModel.msg = "Condition A"
            } else if i == 1 {
                //Condition B
                cellModel.msg = "Condition B"
            } else if i == 2 {
                //Condition C
                cellModel.msg = "Condition C"
            }
            cellModel.dataTypePlaceHolder = "Data Type"
            let type = dic["type"] as? String ?? ""
            if MKValid.isStringValid(type) && type == "00" {
                cellModel.dataType = ""
            } else {
                cellModel.dataType = type
            }
            cellModel.minTextFieldPlaceHolder = "00-29"
            cellModel.minIndex = valueString(dic["start"])
            cellModel.maxTextFieldPlaceHolder = "00-29"
            cellModel.maxIndex = valueString(dic["end"])
            cellModel.rawTextFieldPlaceHolder = "Raw Data Field"
            cellModel.rawData = MKValid.string(dic["data"]).lowercased()
            cellModel.index = i
            section1List.append(cellModel)
        }
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Filter Relationship"
        cellModel.dataList = loadFilterRelationshipList()
        cellModel.dataListIndex = loadFilterRelationshipIndex()
        section2List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageProtocol?.pageTitle ?? ""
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
extension MKLoRaSwiftFilterByOtherController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            return 110.0
        }
        return 44.0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 1 {
            return 30.0
        }
        return 0.0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 {
            let headerModel = MKSwiftFilterEditSectionHeaderViewModel()
            headerModel.index = 0
            headerModel.msg = "Edit Filter Condition"
            headerModel.contentColor = .white
            let headerView = MKSwiftFilterEditSectionHeaderView.dequeueHeader(with: tableView)
            headerView.dataModel = headerModel
            headerView.delegate = self
            return headerView
        }
        return MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftFilterByOtherController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        3
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section1List.count > 0 ? section2List.count : 0
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftFilterByRawDataCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前cell所在的index
extension MKLoRaSwiftFilterByOtherController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            pageProtocol?.isOn = isOn
            section0List[0].isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftFilterEditSectionHeaderViewDelegate
extension MKLoRaSwiftFilterByOtherController: MKSwiftFilterEditSectionHeaderViewDelegate {

    /// 加号点击事件
    /// - Parameter index: 所在index
    public func mk_filterEditSectionHeaderView_addButtonPressed(index: Int) {
        if index != 0 {
            return
        }
        if section1List.count >= 3 {
            view.showCentralToast("You can set up to 3 filters!")
            return
        }
        let cellModelIndex = section1List.count
        let cellModel = MKSwiftFilterByRawDataCellModel()
        if cellModelIndex == 0 {
            //Condition A
            cellModel.msg = "Condition A"
        } else if cellModelIndex == 1 {
            //Condition B
            cellModel.msg = "Condition B"
        } else if cellModelIndex == 2 {
            //Condition C
            cellModel.msg = "Condition C"
        }
        cellModel.dataTypePlaceHolder = "Data Type"
        cellModel.minTextFieldPlaceHolder = "00-29"
        cellModel.maxTextFieldPlaceHolder = "00-29"
        cellModel.rawTextFieldPlaceHolder = "Raw Data Field"
        cellModel.index = cellModelIndex
        section1List.append(cellModel)

        //更新底部逻辑关系选择
        let relationshipModel = section2List[0]
        relationshipModel.dataList = loadFilterRelationshipList()
        relationshipModel.dataListIndex = cellModelIndex

        tableView.reloadData()
    }

    /// 减号点击事件
    /// - Parameter index: 所在index
    public func mk_filterEditSectionHeaderView_subButtonPressed(index: Int) {
        if index != 0 || section1List.count == 0 {
            return
        }
        section1List.removeLast()
        //更新底部逻辑关系选择
        let shipList = loadFilterRelationshipList()
        let relationshipModel = section2List[0]
        relationshipModel.dataList = shipList
        relationshipModel.dataListIndex = shipList.count - 1

        tableView.reloadData()
    }
}

// MARK: - MKSwiftFilterByRawDataCellDelegate
/// 输入框内容发生改变
/// - Parameters:
///   - textType: 哪个输入框发生改变了
///   - index: 当前cell所在的row
///   - textValue: 当前textField内容
extension MKLoRaSwiftFilterByOtherController: MKSwiftFilterByRawDataCellDelegate {

    public func mk_rawFilterDataChanged(_ textType: MKFilterByRawDataTextType, index: Int, textValue: String) {
        if index >= section1List.count {
            return
        }
        let cellModel = section1List[index]
        if textType == .dataType {
            //过滤类型输入框内容发生改变
            cellModel.dataType = textValue
            return
        }
        if textType == .minIndex {
            //开始过滤的Byte索引输入框发生改变
            cellModel.minIndex = textValue
            return
        }
        if textType == .maxIndex {
            //截止过滤的Byte索引输入框发生改变
            cellModel.maxIndex = textValue
            return
        }
        if textType == .rawDataType {
            //过滤内容输入框发生改变
            cellModel.rawData = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
extension MKLoRaSwiftFilterByOtherController: MKSwiftTextButtonCellDelegate {

    /// 右侧按钮点击触发的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - dataListIndex: 点击按钮选中的dataList里面的index
    ///   - value: dataList[dataListIndex]
    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            //Filter  Relationship
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}

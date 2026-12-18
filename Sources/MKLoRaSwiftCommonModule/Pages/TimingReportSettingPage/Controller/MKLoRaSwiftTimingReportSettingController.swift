//
//  MKLoRaSwiftTimingReportSettingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftTimingReportSettingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftTimingReportSettingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKLoRaSwiftTimingModeAddCellModel] = []

    private var section1List: [MKLoRaSwiftTimingReportSettingCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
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

    private func saveDataToDevice() {
        var tempList: [MKLoRaSwiftTimingReportSettingTimePointModel] = []
        for i in 0..<section1List.count {
            let cellModel = section1List[i]
            let pointModel = MKLoRaSwiftTimingReportSettingTimePointModel()
            pointModel.hour = cellModel.hourIndex
            pointModel.minuteGear = cellModel.timeSpaceIndex
            tempList.append(pointModel)
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(pointList: tempList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - private method

    /// 当有cell右侧的删除按钮出现时，不能触发点击事件
    /// - Returns: true可点击，false不可点击
    private func cellCanSelected() -> Bool {
        var canSelected = true
        let arrCells = tableView.visibleCells
        for cell in arrCells {
            if let tempCell = cell as? MKLoRaSwiftTimingReportSettingCell {
                if tempCell.canReset() {
                    tempCell.resetCellFrame()
                    canSelected = false
                }
            }
        }
        return canSelected
    }

    private func showTimePointHourPickView(_ index: Int) {
        let cellModel = section1List[index]

        let pickerView = MKSwiftPickerView()
        let dataList = ["00", "01", "02", "03",
                        "04", "05", "06", "07",
                        "08", "09", "10", "11",
                        "12", "13", "14", "15",
                        "16", "17", "18", "19",
                        "20", "21", "22", "23"]
        pickerView.showPickView(with: dataList, selectedRow: cellModel.hourIndex) { [weak self] currentRow in
            guard let self = self else { return }
            cellModel.hourIndex = currentRow
            self.tableView.mk_reloadRow(index, inSection: 1, with: .none)
        }
    }

    private func showTimePointTimeSpacePickView(_ index: Int) {
        let cellModel = section1List[index]

        let pickerView = MKSwiftPickerView()
        var dataList: [String] = []
        for i in 0..<60 {
            var value = "\(i)"
            if value.count == 1 {
                value = "0" + value
            }
            dataList.append(value)
        }
        pickerView.showPickView(with: dataList, selectedRow: cellModel.timeSpaceIndex) { [weak self] currentRow in
            guard let self = self else { return }
            cellModel.timeSpaceIndex = currentRow
            self.tableView.mk_reloadRow(index, inSection: 1, with: .none)
        }
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()

        for _ in 0..<2 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Bluetooth Scan Time Point"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let pointList = pageProtocol?.pointList ?? []
        for i in 0..<pointList.count {
            let tempModel = pointList[i]
            let cellModel = MKLoRaSwiftTimingReportSettingCellModel()
            cellModel.type = 0
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hourIndex = tempModel.hour
            cellModel.timeSpaceIndex = tempModel.minuteGear
            section1List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Timing Report Settings"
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
extension MKLoRaSwiftTimingReportSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44
        }
        return 30
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftTimingReportSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        return headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKLoRaSwiftTimingModeAddCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftTimingReportSettingCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKLoRaSwiftTimingModeAddCellDelegate
extension MKLoRaSwiftTimingReportSettingController: MKLoRaSwiftTimingModeAddCellDelegate {

    public func mk_loraModuleAddButtonPressed() {
        if section1List.count >= 10 {
            // 最多10组
            view.showCentralToast("You can set up to 10 time points!")
            return
        }
        let cellModel = MKLoRaSwiftTimingReportSettingCellModel()
        cellModel.type = 0
        cellModel.index = section1List.count
        cellModel.msg = "Time Point \(section1List.count + 1)"
        cellModel.hourIndex = 0
        cellModel.timeSpaceIndex = 0
        section1List.append(cellModel)

        tableView.mk_reloadSection(1, with: .none)
    }
}

// MARK: - MKLoRaSwiftTimingReportSettingCellDelegate
extension MKLoRaSwiftTimingReportSettingController: MKLoRaSwiftTimingReportSettingCellDelegate {

    /// 删除操作
    public func mk_loraModuleTimingReportSettingCellCellDeleteButtonPressed(_ type: Int, index: Int) {
        if type != 0 {
            return
        }
        if index > section1List.count - 1 {
            return
        }
        section1List.remove(at: index)

        for i in 0..<section1List.count {
            let cellModel = section1List[i]
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
        }

        tableView.mk_reloadSection(1, with: .none)
    }

    /// 用户选择了hour事件
    public func mk_loraModuleTimingReportSettingCellHourButtonPressed(_ type: Int, index: Int) {
        if type != 0 {
            return
        }
        if !cellCanSelected() {
            return
        }
        showTimePointHourPickView(index)
    }

    /// 用户选择了时间间隔事件
    public func mk_loraModuleTimingReportSettingCellTimeSpaceButtonPressed(_ type: Int, index: Int) {
        if type != 0 {
            return
        }
        if !cellCanSelected() {
            return
        }
        showTimePointTimeSpacePickView(index)
    }

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    public func mk_loraModuleTimingReportSettingCellCellResetFrame() {
        _ = cellCanSelected()
    }

    /// cell的点击事件，用来重置cell的布局
    public func mk_loraModuleTimingReportSettingCellCellTapAction() {
        _ = cellCanSelected()
    }
}

//
//  MKLoRaSwiftTimeSegmentedController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftTimeSegmentedController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftTimeSegmentedPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextButtonCellModel] = []

    private var section1List: [MKLoRaSwiftTimeSegmentedAddCellModel] = []

    private var section2List: [MKLoRaSwiftTimeSegmentedCellModel] = []

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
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
        var tempList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []
        for cellModel in section2List {
            if !MKValid.isStringValid(cellModel.interval) {
                view.showCentralToast("Report Interval cannot be empty!")
                return
            }
            let pointModel = MKLoRaSwiftTimeSegmentedTimePeriodModel()
            pointModel.startHour = cellModel.startHour
            if cellModel.startHour == 24 {
                pointModel.startMinuteGear = 0
            } else {
                pointModel.startMinuteGear = cellModel.startMinuteGear
            }

            pointModel.endHour = cellModel.endHour
            if cellModel.endHour == 24 {
                pointModel.endMinuteGear = 0
            } else {
                pointModel.endMinuteGear = cellModel.endMinuteGear
            }

            pointModel.interval = Int(cellModel.interval) ?? 0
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

    /// 当有 cell 右侧的删除按钮出现时，不能触发点击事件
    ///
    /// - Returns: true 可点击，false 不可点击
    @discardableResult
    private func cellCanSelected() -> Bool {
        var canSelected = true
        for cell in tableView.visibleCells {
            guard let tempCell = cell as? MKLoRaSwiftTimeSegmentedCell else { continue }
            if tempCell.canReset() {
                tempCell.resetCellFrame()
                canSelected = false
            }
        }
        return canSelected
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Positioning Strategy"
        cellModel.dataList = posStrategyDataList()
        cellModel.dataListIndex = pageProtocol?.strategy ?? 0
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTimeSegmentedAddCellModel()
        cellModel.msg = "Time Period Setting"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let pointList = pageProtocol?.pointList ?? []
        for (i, tempModel) in pointList.enumerated() {
            let cellModel = MKLoRaSwiftTimeSegmentedCellModel()
            cellModel.index = i
            cellModel.startHour = tempModel.startHour
            cellModel.startMinuteGear = tempModel.startMinuteGear
            cellModel.endHour = tempModel.endHour
            cellModel.endMinuteGear = tempModel.endMinuteGear
            cellModel.interval = "\(tempModel.interval)"
            section2List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Time-Segmented Mode"
        if let title = pageProtocol?.pageTitle, MKValid.isStringValid(title) {
            defaultTitle = title
        }
        rightButton.setImage(MKLoRaSwiftResource.icon(name: "mk_loraModule_loraDeviceMode_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    /// Positioning Strategy 下拉列表，可通过 protocol 的 strategyDataList 提供。
    private func posStrategyDataList() -> [String] {
        let list = pageProtocol?.strategyDataList ?? []
        if !list.isEmpty {
            return list
        }
        return ["BLE", "GPS", "BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftTimeSegmentedController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44
        }
        if indexPath.section == 1 {
            return 80
        }
        return 110
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftTimeSegmentedController: UITableViewDataSource {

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
        return section2List.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }

        if indexPath.section == 1 {
            let cell = MKLoRaSwiftTimeSegmentedAddCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftTimeSegmentedCell.initCellWithTableView(tableView)
        if let minuteGearList = pageProtocol?.timePointMinuteGearList() {
            cell.minuteGearList = minuteGearList
        }
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
extension MKLoRaSwiftTimeSegmentedController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Positioning Strategy
            section0List[0].dataListIndex = dataListIndex
            pageProtocol?.strategy = dataListIndex
            return
        }
    }
}

// MARK: - MKLoRaSwiftTimeSegmentedAddCellDelegate
extension MKLoRaSwiftTimeSegmentedController: MKLoRaSwiftTimeSegmentedAddCellDelegate {

    public func mk_loraModuleTimeSegmentedAddCellAddPressed() {
        let maxPointCount = (pageProtocol?.maxPointList ?? 0) > 0 ? (pageProtocol?.maxPointList ?? 0) : 3
        if section2List.count >= maxPointCount {
            view.showCentralToast("You can set up to \(maxPointCount) time points!")
            return
        }
        let cellModel = MKLoRaSwiftTimeSegmentedCellModel()
        cellModel.index = section2List.count
        cellModel.startHour = 0
        cellModel.startMinuteGear = 0
        cellModel.endHour = 0
        cellModel.endMinuteGear = 0
        cellModel.interval = "600"
        section2List.append(cellModel)

        tableView.mk_reloadSection(2, with: .none)
    }
}

// MARK: - MKLoRaSwiftTimeSegmentedCellDelegate
extension MKLoRaSwiftTimeSegmentedController: MKLoRaSwiftTimeSegmentedCellDelegate {

    /// 删除
    public func mk_loraModuleTimeSegmentedCellDeleteButtonPressed(_ index: Int) {
        if index > section2List.count - 1 {
            return
        }
        section2List.remove(at: index)

        for (i, cellModel) in section2List.enumerated() {
            cellModel.index = i
        }

        tableView.mk_reloadSection(2, with: .none)
    }

    /// Hour 按钮选择
    public func mk_loraModuleTimeSegmentedCellHourButtonPressed(_ index: Int, start: Bool, hour: Int) {
        if !cellCanSelected() {
            return
        }
        guard let cellModel = section2List.mk_objectOrNil(at: index) else { return }
        if start {
            cellModel.startHour = hour
        } else {
            cellModel.endHour = hour
        }
    }

    /// Minute 按钮选择
    public func mk_loraModuleTimeSegmentedCellMinuteGearButtonPressed(_ index: Int, start: Bool, minuteGear: Int) {
        if !cellCanSelected() {
            return
        }
        guard let cellModel = section2List.mk_objectOrNil(at: index) else { return }
        if start {
            cellModel.startMinuteGear = minuteGear
        } else {
            cellModel.endMinuteGear = minuteGear
        }
    }

    /// Report Interval 输入框改变
    public func mk_loraModuleTimeSegmentedCellReportIntervalChanged(_ index: Int, interval: String) {
        if index > section2List.count - 1 {
            return
        }
        section2List[index].interval = interval
    }

    /// 重新设置 cell 的子控件位置，主要是删除按钮方面的处理
    public func mk_loraModuleCellResetFrame() {
        cellCanSelected()
    }

    /// cell 的点击事件，用来重置 cell 的布局
    public func mk_loraModuleCellTapAction() {
        cellCanSelected()
    }
}

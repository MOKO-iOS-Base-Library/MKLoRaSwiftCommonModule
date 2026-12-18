//
//  MKLoRaSwiftPeriodicTimingController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKLoRaSwiftPeriodicTimingController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftPeriodicTimingPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextFieldCellModel] = []

    private var section1List: [MKLoRaSwiftTimingModeAddCellModel] = []

    private var section2List: [MKLoRaSwiftReportTimePointCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private var connectTimer: DispatchSourceTimer?

    private var cmdCount: Int = 0

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromDevice()
    }

    deinit {
        connectTimer?.cancel()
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
            self.connectTimerRun()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        var tempList: [MKLoRaSwiftScanTimePointModel] = []
        for i in 0..<section2List.count {
            let cellModel = section2List[i]
            let pointModel = MKLoRaSwiftScanTimePointModel()
            pointModel.hour = cellModel.hour
            pointModel.minuteGear = cellModel.timeSpace
            tempList.append(pointModel)
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configData(pointList: tempList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
            self.connectTimerRun()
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
            if let tempCell = cell as? MKLoRaSwiftReportTimePointCell {
                if tempCell.canReset() {
                    tempCell.resetCellFrame()
                    canSelected = false
                }
            }
        }
        return canSelected
    }

    public func connectTimerRun() {
        if let connectTimer = connectTimer {
            connectTimer.cancel()
        }
        cmdCount = 0
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        // 开始时间
        timer.schedule(deadline: .now() + .seconds(150), repeating: .seconds(150))
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            if self.cmdCount == 3 {
                self.connectTimer?.cancel()
                return
            }
            self.cmdCount += 1
            let recordTime = Int64(Date().timeIntervalSince1970)
            self.pageProtocol?.configDeviceTime(recordTime: recordTime, sucBlock: {}, failedBlock: { _ in })
        }
        connectTimer = timer
        timer.resume()
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        for _ in 0..<3 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Bluetooth Scan Duration"
        cellModel1.msgFont = MKFont.font(13)
        cellModel1.textPlaceholder = "3 ~ 65535"
        cellModel1.maxLength = 5
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.textFieldValue = pageProtocol?.duration ?? ""
        cellModel1.unit = "s"
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Bluetooth Scan Interval"
        cellModel2.msgFont = MKFont.font(13)
        cellModel2.textPlaceholder = "3 ~ 65535"
        cellModel2.maxLength = 5
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.textFieldValue = pageProtocol?.interval ?? ""
        cellModel2.unit = "s"
        cellModel2.noteMsg = "*The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration."
        cellModel2.noteMsgColor = MKColor.rgb(105, 105, 105)
        section0List.append(cellModel2)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Report Time Point"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let pointList = pageProtocol?.pointList ?? []
        for i in 0..<pointList.count {
            let tempModel = pointList[i]
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hour = tempModel.hour
            cellModel.timeSpace = tempModel.minuteGear
            section2List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Periodic Scan & Timing Report"
        setNavTitleFont(MKFont.font(12))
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
extension MKLoRaSwiftPeriodicTimingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return section0List[indexPath.row].cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 1 {
            return 30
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
extension MKLoRaSwiftPeriodicTimingController: UITableViewDataSource {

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
        if section == 2 {
            return section2List.count
        }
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
            let cell = MKLoRaSwiftTimingModeAddCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKLoRaSwiftReportTimePointCell.initCellWithTableView(tableView)
        cell.minuteGearList = pageProtocol?.timePointMinuteGearList()
        cell.dataModel = section2List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftPeriodicTimingController: MKSwiftTextFieldCellDelegate {

    /// textField内容发送改变时的回调事件
    /// - Parameters:
    ///   - index: 当前cell所在的index
    ///   - textValue: 当前textField的值
    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            // Bluetooth Scan Duration
            pageProtocol?.duration = textValue
            section0List[0].textFieldValue = textValue
            return
        }
        if index == 1 {
            // Bluetooth Scan Interval
            pageProtocol?.interval = textValue
            section0List[1].textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKLoRaSwiftTimingModeAddCellDelegate
extension MKLoRaSwiftPeriodicTimingController: MKLoRaSwiftTimingModeAddCellDelegate {

    public func mk_loraModuleAddButtonPressed() {
        if section2List.count >= 24 {
            // 最多10组
            view.showCentralToast("You can set up to 24 time points!")
            return
        }
        let cellModel = MKLoRaSwiftReportTimePointCellModel()
        cellModel.index = section2List.count
        cellModel.msg = "Time Point \(section2List.count + 1)"
        cellModel.hour = 0
        cellModel.timeSpace = 0
        section2List.append(cellModel)

        tableView.mk_reloadSection(2, with: .none)
    }
}

// MARK: - MKLoRaSwiftReportTimePointCellDelegate
extension MKLoRaSwiftPeriodicTimingController: MKLoRaSwiftReportTimePointCellDelegate {

    public func mk_loraModuleCellDeleteButtonPressed(_ index: Int) {
        if index > section2List.count - 1 {
            return
        }
        section2List.remove(at: index)

        for i in 0..<section2List.count {
            let cellModel = section2List[i]
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
        }

        tableView.mk_reloadSection(2, with: .none)
    }

    /// 用户选择了hour事件
    public func mk_loraModuleHourButtonPressed(_ index: Int, hour: Int) {
        if !cellCanSelected() {
            return
        }
        let cellModel = section2List[index]
        cellModel.hour = hour
    }

    /// 用户选择了时间间隔事件
    public func mk_loraModuleTimeSpaceButtonPressed(_ index: Int, timeSpace: Int) {
        if !cellCanSelected() {
            return
        }
        let cellModel = section2List[index]
        cellModel.timeSpace = timeSpace
    }

    /// 重新设置cell的子控件位置，主要是删除按钮方面的处理
    public func mk_loraModuleCellResetFrame() {
        _ = cellCanSelected()
    }

    /// cell的点击事件，用来重置cell的布局
    public func mk_loraModuleCellTapAction() {
        _ = cellCanSelected()
    }
}

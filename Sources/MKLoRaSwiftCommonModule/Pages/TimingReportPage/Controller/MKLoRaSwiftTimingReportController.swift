//
//  MKLoRaSwiftTimingReportController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 上报时间点cell的index在扫描时间点的基础上偏移，用于区分两个section的回调
private let MKLoRaSwiftTimingReportPointOffset = 1000

// MARK: - Add Cell Proxy
private final class MKLoRaSwiftTimingReportAddCellProxy: MKLoRaSwiftTimingModeAddCellDelegate {

    weak var owner: MKLoRaSwiftTimingReportController?

    var type: Int = 0

    func mk_loraModuleAddButtonPressed() {
        owner?.addTimePoint(type: type)
    }
}

public class MKLoRaSwiftTimingReportController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftTimingReportPageProtocol?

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

    private var section3List: [MKLoRaSwiftTimingModeAddCellModel] = []

    private var section4List: [MKLoRaSwiftReportTimePointCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var scanAddProxy: MKLoRaSwiftTimingReportAddCellProxy = {
        let proxy = MKLoRaSwiftTimingReportAddCellProxy()
        proxy.owner = self
        proxy.type = 0
        return proxy
    }()

    private lazy var reportAddProxy: MKLoRaSwiftTimingReportAddCellProxy = {
        let proxy = MKLoRaSwiftTimingReportAddCellProxy()
        proxy.owner = self
        proxy.type = 1
        return proxy
    }()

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

    // MARK: - add button

    fileprivate func addTimePoint(type: Int) {
        if type == 0 {
            // Bluetooth Scan Time Point
            if section2List.count >= 48 {
                // 最多10组
                view.showCentralToast("You can set up to 48 time points!")
                return
            }
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = section2List.count
            cellModel.msg = "Time Point \(section2List.count + 1)"
            cellModel.hour = 0
            cellModel.timeSpace = 0
            section2List.append(cellModel)

            tableView.mk_reloadSection(2, with: .none)
            return
        }
        if type == 1 {
            // Report Time Point
            if section4List.count >= 24 {
                // 最多10组
                view.showCentralToast("You can set up to 24 time points!")
                return
            }
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = MKLoRaSwiftTimingReportPointOffset + section4List.count
            cellModel.msg = "Time Point \(section4List.count + 1)"
            cellModel.hour = 0
            cellModel.timeSpace = 0
            section4List.append(cellModel)

            tableView.mk_reloadSection(4, with: .none)
            return
        }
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
        var scanList: [MKLoRaSwiftScanTimePointModel] = []
        for i in 0..<section2List.count {
            let cellModel = section2List[i]
            let pointModel = MKLoRaSwiftScanTimePointModel()
            pointModel.hour = cellModel.hour
            pointModel.minuteGear = cellModel.timeSpace
            scanList.append(pointModel)
        }
        var reportList: [MKLoRaSwiftScanTimePointModel] = []
        for i in 0..<section4List.count {
            let cellModel = section4List[i]
            let pointModel = MKLoRaSwiftScanTimePointModel()
            pointModel.hour = cellModel.hour
            pointModel.minuteGear = cellModel.timeSpace
            reportList.append(pointModel)
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.configScanPointList(scanList: scanList, reportPointList: reportList, sucBlock: { [weak self] in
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

    private func pointCellModel(index: Int) -> MKLoRaSwiftReportTimePointCellModel? {
        if index >= MKLoRaSwiftTimingReportPointOffset {
            let row = index - MKLoRaSwiftTimingReportPointOffset
            if row > section4List.count - 1 {
                return nil
            }
            return section4List[row]
        }
        if index > section2List.count - 1 {
            return nil
        }
        return section2List[index]
    }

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
        loadSection3Datas()
        loadSection4Datas()

        for _ in 0..<5 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Bluetooth Scan Duration"
        cellModel.msgFont = MKFont.font(13)
        cellModel.textPlaceholder = "3 ~ 65535"
        cellModel.maxLength = 5
        cellModel.textFieldType = .realNumberOnly
        cellModel.textFieldValue = pageProtocol?.duration ?? ""
        cellModel.unit = "s"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Bluetooth Scan Time Point"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let scanPointList = pageProtocol?.scanPointList ?? []
        for i in 0..<scanPointList.count {
            let tempModel = scanPointList[i]
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hour = tempModel.hour
            cellModel.timeSpace = tempModel.minuteGear
            section2List.append(cellModel)
        }
    }

    private func loadSection3Datas() {
        let cellModel = MKLoRaSwiftTimingModeAddCellModel()
        cellModel.msg = "Report Time Point"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let reportPointList = pageProtocol?.reportPointList ?? []
        for i in 0..<reportPointList.count {
            let tempModel = reportPointList[i]
            let cellModel = MKLoRaSwiftReportTimePointCellModel()
            cellModel.index = MKLoRaSwiftTimingReportPointOffset + i
            cellModel.msg = "Time Point \(i + 1)"
            cellModel.hour = tempModel.hour
            cellModel.timeSpace = tempModel.minuteGear
            section4List.append(cellModel)
        }
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Timing Scan & Timing Report"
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
extension MKLoRaSwiftTimingReportController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 44
        }
        return 30
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1 || section == 3 {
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
extension MKLoRaSwiftTimingReportController: UITableViewDataSource {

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
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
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
            cell.delegate = scanAddProxy
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKLoRaSwiftReportTimePointCell.initCellWithTableView(tableView)
            cell.minuteGearList = pageProtocol?.timePointMinuteGearList()
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            cell.resetFlagForFrame()
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKLoRaSwiftTimingModeAddCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = reportAddProxy
            return cell
        }
        let cell = MKLoRaSwiftReportTimePointCell.initCellWithTableView(tableView)
        cell.minuteGearList = pageProtocol?.timePointMinuteGearList()
        cell.dataModel = section4List[indexPath.row]
        cell.delegate = self
        cell.resetFlagForFrame()
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
extension MKLoRaSwiftTimingReportController: MKSwiftTextFieldCellDelegate {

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
    }
}

// MARK: - MKLoRaSwiftReportTimePointCellDelegate
extension MKLoRaSwiftTimingReportController: MKLoRaSwiftReportTimePointCellDelegate {

    public func mk_loraModuleCellDeleteButtonPressed(_ index: Int) {
        if index >= MKLoRaSwiftTimingReportPointOffset {
            // Report Time Point
            let row = index - MKLoRaSwiftTimingReportPointOffset
            if row > section4List.count - 1 {
                return
            }
            section4List.remove(at: row)

            for i in 0..<section4List.count {
                let cellModel = section4List[i]
                cellModel.index = MKLoRaSwiftTimingReportPointOffset + i
                cellModel.msg = "Time Point \(i + 1)"
            }

            tableView.mk_reloadSection(4, with: .none)
            return
        }
        // Bluetooth Scan Time Point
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
        guard let cellModel = pointCellModel(index: index) else {
            return
        }
        cellModel.hour = hour
    }

    /// 用户选择了时间间隔事件
    public func mk_loraModuleTimeSpaceButtonPressed(_ index: Int, timeSpace: Int) {
        if !cellCanSelected() {
            return
        }
        guard let cellModel = pointCellModel(index: index) else {
            return
        }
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

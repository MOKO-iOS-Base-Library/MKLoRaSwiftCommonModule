//
//  MKLoRaSwiftSynDataController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import MessageUI
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let mk_loraModule_common_synParseDataInterval: TimeInterval = 0.1
private let mk_loraModule_common_synDataTimerInterval: TimeInterval = 30

private let mk_loraModule_common_synIconAnimationKey = "synIconAnimationKey"

public class MKLoRaSwiftSynDataController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftSynDataPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self

        tableView.tableHeaderView = self.headerView
        return tableView
    }()

    private var dataList: [[String: Any]] = []

    private var contentList: [String] = []

    private lazy var headerView: MKLoRaSwiftSynTableHeaderView = {
        let headerView = MKLoRaSwiftSynTableHeaderView(frame: CGRect(x: 0, y: 0, width: MKScreen.width, height: 100))
        headerView.startButton.addTarget(self, action: #selector(startButtonPressed), for: .touchUpInside)
        headerView.synButton.addTarget(self, action: #selector(synButtonPressed), for: .touchUpInside)
        headerView.emptyButton.addTarget(self, action: #selector(emptyButtonPressed), for: .touchUpInside)
        headerView.exportButton.addTarget(self, action: #selector(exportButtonPressed), for: .touchUpInside)
        return headerView
    }()

    /// 定时解析数据
    private var parseTimer: DispatchSourceTimer?

    /// 返回延时定时器
    private var backTimer: DispatchSourceTimer?

    /// 点击了返回按钮，先发送暂停命令给设备，然后2s中没有需要解析的数据了，认为可以返回了
    private var backCount: Int = 0

    /// 为65535时，最近的数据在最上面；为1时，最早的数据在最上面；
    private var isMaxCount: Bool = false

    /// 当用户点击返回按钮时，如果接收到了存储数据的总条数，则需要存储总条数到本地
    private var totalSum: String = ""

    /// 定时通信，防止三分钟不同信断开连接
    private var dataTimer: DispatchSourceTimer?

    deinit {
        dataTimer?.cancel()
        parseTimer?.cancel()
        backTimer?.cancel()
        pageProtocol?.stopReceiveStorageData()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 本页面禁止右划退出手势
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view)
        loadSubViews()
        readDataFromLocal()
        pageProtocol?.startReceiveStorageData(handler: { [weak self] content in
            guard let self = self else { return }
            self.receiveStorageData(content)
        })
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        if !pauseOnBack {
            super.leftButtonMethod()
            return
        }
        headerView.synButton.topIcon.layer.removeAnimation(forKey: mk_loraModule_common_synIconAnimationKey)
        headerView.synButton.msgLabel.text = "SYNC"
        MKSwiftHudManager.shared.showHUD(with: "Waiting...", in: view, isPenetration: false)
        pageProtocol?.pauseSendLocalData(true, sucBlock: { [weak self] in
            guard let self = self else { return }
            self.startBackTimer()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            self.startBackTimer()
        })
    }

    // MARK: - 设备数据

    private func receiveStorageData(_ content: String) {
        guard let summary = pageProtocol?.parseSynDataSummary(content) else { return }
        let number = integerValue(summary["dataNumber"])
        if number == 0 {
            // 最后一条数据
            totalSum = MKValid.safeString(summary["totalSum"])
            headerView.sumLabel.text = "Sum:\(totalSum)"
            if integerValue(totalSum) == 0 {
                headerView.countLabel.text = "Count:0"
            }
            // 开启防无通信断开连接
            addDataTimer()
            return
        }
        contentList.append(content)
    }

    // MARK: - event method

    @objc private func startButtonPressed() {
        let text = headerView.textField.text ?? ""
        let days = integerValue(text)
        if !MKValid.isStringValid(text) || days < 1 || days > 65535 {
            view.showCentralToast("Time must be 1 ~ 65535")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.readNumberOfDaysStoredData(days: days, sucBlock: { [weak self] in
            guard let self = self else { return }
            self.isMaxCount = (days == 65535)
            let daysKey = self.daysKey
            if MKValid.isStringValid(daysKey) {
                UserDefaults.standard.set(text, forKey: daysKey)
            }
            MKSwiftHudManager.shared.hide()
            self.startButtonMethod()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    @objc private func synButtonPressed() {
        syncButtonStateUpdate()
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.pauseSendLocalData(!headerView.synButton.isSelected, sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    @objc private func emptyButtonPressed() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        pageProtocol?.clearAllDatas(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataList.removeAll()
            self.contentList.removeAll()
            self.stopParseTimer()
            self.headerView.sumLabel.text = "Sum:0"
            self.headerView.countLabel.text = "Count:0"
            self.tableView.reloadData()
            self.emptyButtonMethod()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    @objc private func exportButtonPressed() {
        guard MFMailComposeViewController.canSendMail() else {
            // 如果是未绑定有效的邮箱，则跳转到系统自带的邮箱去处理
            if let url = URL(string: "MESSAGE://") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
            return
        }
        guard !dataList.isEmpty else {
            view.showCentralToast("No data to send")
            return
        }
        var emailData = Data()
        for dic in dataList {
            let timeString = "Time: " + MKLoRaSwiftSynDataCell.timeStringWithData(dic)
            var rawData = "Raw Data: N/A"
            if MKValid.isStringValid(dic["rawData"]) {
                rawData = "Raw Data: " + MKValid.safeString(dic["rawData"])
            }
            var stringToWrite = ""
            if exportDetail {
                var macString = "MAC: N/A"
                if MKValid.isStringValid(dic["macAddress"]) {
                    macString = "MAC: " + MKValid.safeString(dic["macAddress"])
                }
                var rssi = "RSSI: N/A"
                if MKValid.isStringValid(dic["rssi"]) || MKValid.isNumberValid(dic["rssi"]) {
                    rssi = "RSSI: \(stringValue(dic["rssi"]))dBm"
                }
                stringToWrite = "\n\(timeString)\n\(macString)\n\(rssi)\n\(rawData)"
            } else {
                stringToWrite = "\n\(timeString)\n\(rawData)"
            }
            guard let stringData = stringToWrite.data(using: .utf8) else { continue }
            emailData.append(stringData)
        }
        guard !emailData.isEmpty else {
            view.showCentralToast("Log data error")
            return
        }
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let bodyMsg = "APP Version: \(version) + + OS: \(UIDevice.current.systemVersion)"
        let mailComposer = MFMailComposeViewController()
        mailComposer.mailComposeDelegate = self

        // 收件人
        mailComposer.setToRecipients(["Development@mokotechnology.com"])
        // 邮件主题
        mailComposer.setSubject("Feedback of mail")
        mailComposer.addAttachmentData(emailData, mimeType: "application/txt", fileName: exportFileName)
        mailComposer.setMessageBody(bodyMsg, isHTML: false)
        present(mailComposer, animated: true, completion: nil)
    }

    // MARK: - 数据库

    private func readDataFromLocal() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.readLocalData(sucBlock: { [weak self] dataList in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataList.append(contentsOf: dataList)
            self.processStatus()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func processStatus() {
        let daysKey = self.daysKey
        if MKValid.isStringValid(daysKey) {
            headerView.textField.text = UserDefaults.standard.string(forKey: daysKey)
        }
        let totalSumKey = self.totalSumKey
        if MKValid.isStringValid(totalSumKey) {
            totalSum = UserDefaults.standard.string(forKey: totalSumKey) ?? ""
        }
        if MKValid.isStringValid(totalSum) {
            headerView.sumLabel.text = "Sum:\(totalSum)"
        } else {
            headerView.sumLabel.text = "Sum:N/A"
        }

        if dataList.count > 0 {
            headerView.countLabel.text = "Count:\(dataList.count)"
            refreshStartButton(true)
            refreshSynButton(true)
            refreshEmptyButton(true)
            refreshExportButton(true)
        } else {
            // 本地没有存储数据，则start、empty、sync不可用
            headerView.countLabel.text = "Count:N/A"
            refreshStartButton(true)
            refreshSynButton(false)
            refreshEmptyButton(false)
            refreshExportButton(false)
        }

        tableView.reloadData()
    }

    // MARK: - 按钮刷新UI事件

    private func startButtonMethod() {
        // 用户发送给设备开始读取数据了
        // 清除数据库数据和数据列表数据
        stopParseTimer()
        dataList.removeAll()
        contentList.removeAll()
        tableView.reloadData()

        // start按钮置灰、empty、export都不可用
        refreshStartButton(false)

        headerView.emptyButton.isEnabled = false
        refreshEmptyButton(false)

        refreshExportButton(false)

        // sync按钮可用，选中状态，开启动画
        refreshSynButton(true)
        headerView.synButton.isSelected = true
        headerView.synButton.topIcon.layer.removeAnimation(forKey: mk_loraModule_common_synIconAnimationKey)
        // 开始旋转
        headerView.synButton.topIcon.layer.add(refreshAnimation(2), forKey: mk_loraModule_common_synIconAnimationKey)
        headerView.synButton.msgLabel.text = "STOP"
        headerView.sumLabel.text = "Sum:N/A"
        totalSum = ""
        addTimerForRefresh()
    }

    private func syncButtonStateUpdate() {
        headerView.synButton.isSelected = !headerView.synButton.isSelected
        headerView.synButton.topIcon.layer.removeAnimation(forKey: mk_loraModule_common_synIconAnimationKey)
        if headerView.synButton.isSelected {
            // 如果监听数据，start按钮置灰、empty、export都不可用
            refreshEmptyButton(false)
            refreshExportButton(false)

            // 开始旋转
            headerView.synButton.topIcon.layer.add(refreshAnimation(2), forKey: mk_loraModule_common_synIconAnimationKey)
            headerView.synButton.msgLabel.text = "STOP"
            totalSum = ""
            addTimerForRefresh()
        } else {
            // 停止监听数据，start按钮恢复正常状态,本地如果有数据,empty、export都可用，如果没有则empty、export都不可用
            refreshStartButton(true)

            let enable = (dataList.count > 0)
            refreshEmptyButton(enable)
            refreshExportButton(enable)

            headerView.synButton.msgLabel.text = "SYNC"
            stopParseTimer()
        }
    }

    private func emptyButtonMethod() {
        refreshStartButton(true)

        refreshSynButton(false)

        refreshEmptyButton(true)

        refreshExportButton(true)
    }

    private func startBackTimer() {
        backTimer?.cancel()
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        timer.schedule(deadline: .now() + 0.5, repeating: 0.5)
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            self.backCount += 1
            if self.backCount == 4 {
                // 数据全部解析完成,把所有数据缓存到本地
                MKLoRaSwiftDispatchMainSafe {
                    self.backTimer?.cancel()
                    self.backTimer = nil
                    self.saveDataToLocal()
                }
            }
        }
        backTimer = timer
        timer.resume()
    }

    private func saveDataToLocal() {
        pageProtocol?.clearLocalData()
        let totalSumKey = self.totalSumKey
        if MKValid.isStringValid(totalSumKey) {
            UserDefaults.standard.set(MKValid.safeString(totalSum), forKey: totalSumKey)
        }
        if dataList.count == 0 {
            MKSwiftHudManager.shared.hide()
            popToPreviousPage()
            return
        }
        pageProtocol?.saveLocalDataList(dataList, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.popToPreviousPage()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - 维持通信

    private func addDataTimer() {
        dataTimer?.cancel()
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        timer.schedule(deadline: .now(), repeating: mk_loraModule_common_synDataTimerInterval)
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            MKLoRaSwiftDispatchMainSafe {
                self.pageProtocol?.keepAlive()
            }
        }
        dataTimer = timer
        timer.resume()
    }

    // MARK: - 刷新

    private func addTimerForRefresh() {
        stopParseTimer()
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        timer.schedule(deadline: .now(), repeating: mk_loraModule_common_synParseDataInterval)
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            MKLoRaSwiftDispatchMainSafe {
                self.parseContentDatas()
            }
        }
        parseTimer = timer
        timer.resume()
    }

    private func stopParseTimer() {
        parseTimer?.cancel()
        parseTimer = nil
    }

    private func parseContentDatas() {
        if contentList.count == 0 {
            let tempNumber = dataList.count
            if MKValid.isStringValid(totalSum) && integerValue(totalSum) == tempNumber {
                // 解析完成
                stopParseTimer()
            }
            headerView.countLabel.text = "Count:\(tempNumber)"
            return
        }
        let firstContent = contentList[0]
        let tempList = pageProtocol?.parseSynDataContent(firstContent) ?? []
        contentList.removeFirst()
        // 业务需求最近的数据在最上面
        if isMaxCount && dataList.count > 0 {
            for dic in tempList {
                dataList.insert(dic, at: 0)
            }
        } else {
            dataList.append(contentsOf: tempList)
        }
        var number = dataList.count
        if MKValid.isStringValid(totalSum) && integerValue(totalSum) < number {
            number = integerValue(totalSum)
        }
        headerView.countLabel.text = "Count:\(number)"
        tableView.reloadData()
    }

    // MARK: - 按钮状态

    private func refreshStartButton(_ enable: Bool) {
        headerView.startButton.isEnabled = enable
        headerView.startButton.backgroundColor = enable ? MKColor.navBar : .gray
        headerView.startButton.setTitleColor(enable ? .white : MKColor.defaultText, for: .normal)
    }

    private func refreshSynButton(_ enable: Bool) {
        headerView.synButton.isEnabled = enable
        headerView.synButton.topIcon.image = iconWithType(enable ? .syncEnable : .syncDisable)
        headerView.synButton.setNeedsLayout()
    }

    private func refreshEmptyButton(_ enable: Bool) {
        headerView.emptyButton.isEnabled = enable
        headerView.emptyButton.topIcon.image = iconWithType(enable ? .deleteEnable : .deleteDisable)
        headerView.emptyButton.setNeedsLayout()
    }

    private func refreshExportButton(_ enable: Bool) {
        headerView.exportButton.isEnabled = enable
        headerView.exportButton.topIcon.image = iconWithType(enable ? .exportEnable : .exportDisable)
        headerView.exportButton.setNeedsLayout()
    }

    // MARK: - private method

    private func popToPreviousPage() {
        super.leftButtonMethod()
    }

    private func refreshAnimation(_ duration: CFTimeInterval) -> CABasicAnimation {
        let transformAnima = CABasicAnimation(keyPath: "transform.rotation.z")
        transformAnima.duration = duration
        transformAnima.fromValue = 0
        transformAnima.toValue = 2 * Double.pi
        transformAnima.autoreverses = false
        transformAnima.repeatCount = .greatestFiniteMagnitude
        transformAnima.isRemovedOnCompletion = false
        return transformAnima
    }

    private func integerValue(_ value: Any?) -> Int {
        if let string = value as? String {
            return Int(string) ?? 0
        }
        if let number = value as? NSNumber {
            return number.intValue
        }
        return 0
    }

    private func stringValue(_ value: Any?) -> String {
        if let string = value as? String {
            return string
        }
        if let number = value as? NSNumber {
            return number.stringValue
        }
        return ""
    }

    // MARK: - 页面配置

    private var pageTitle: String {
        let title = pageProtocol?.synDataPageTitle ?? ""
        if MKValid.isStringValid(title) {
            return title
        }
        return "Local Data Sync"
    }

    private var exportFileName: String {
        let fileName = pageProtocol?.synDataPageExportFileName ?? ""
        if MKValid.isStringValid(fileName) {
            return fileName
        }
        return "LoRaWAN Data.txt"
    }

    private var daysKey: String {
        pageProtocol?.synDataPageDaysKey ?? ""
    }

    private var totalSumKey: String {
        pageProtocol?.synDataPageTotalSumKey ?? ""
    }

    private var showMacAddress: Bool {
        pageProtocol?.synDataPageShowMacAddress ?? false
    }

    private var showRSSI: Bool {
        pageProtocol?.synDataPageShowRSSI ?? false
    }

    private var showDeviceType: Bool {
        pageProtocol?.synDataPageShowDeviceType ?? false
    }

    private var exportDetail: Bool {
        pageProtocol?.synDataPageExportDetail ?? false
    }

    private var pauseOnBack: Bool {
        pageProtocol?.synDataPagePauseOnBack ?? true
    }

    private var macTitle: String {
        let title = pageProtocol?.synDataPageMacTitle ?? ""
        if MKValid.isStringValid(title) {
            return title
        }
        return "MAC Address:"
    }

    private func iconWithType(_ type: MKLoRaSwiftSynDataPageIconType) -> UIImage? {
        pageProtocol?.synDataPageIcon(type: type)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = pageTitle
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftSynDataController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        MKLoRaSwiftSynDataCell.fetchCellHeight(dataList[indexPath.row],
                                               showMac: showMacAddress,
                                               showRSSI: showRSSI,
                                               showDeviceType: showDeviceType)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftSynDataController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKLoRaSwiftSynDataCell.initCellWithTableView(tableView)
        cell.showMacAddress = showMacAddress
        cell.showRSSI = showRSSI
        cell.showDeviceType = showDeviceType
        cell.macTitle = macTitle
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}

// MARK: - MFMailComposeViewControllerDelegate
extension MKLoRaSwiftSynDataController: MFMailComposeViewControllerDelegate {

    public func mailComposeController(_ controller: MFMailComposeViewController,
                                      didFinishWith result: MFMailComposeResult,
                                      error: Error?) {
        switch result {
        case .cancelled:    // 取消
            break
        case .saved:        // 用户保存
            break
        case .sent:         // 用户点击发送
            view.showCentralToast("send success")
            break
        case .failed:       // 用户尝试保存或发送邮件失败
            break
        @unknown default:
            break
        }
        dismiss(animated: true, completion: nil)
    }
}

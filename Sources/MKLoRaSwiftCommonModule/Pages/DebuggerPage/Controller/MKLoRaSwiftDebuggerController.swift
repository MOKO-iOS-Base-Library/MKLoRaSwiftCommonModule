//
//  MKLoRaSwiftDebuggerController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import MessageUI
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

private let mk_loraModule_common_peripheralConnectStateChangedNotification = "mk_loraModule_common_peripheralConnectStateChangedNotification"
private let mk_loraModule_common_needDismissAlert = "mk_loraModule_common_needDismissAlert"
private let mk_loraModule_common_startDebuggerMode = "mk_loraModule_common_startDebuggerMode"
private let mk_loraModule_common_stopDebuggerMode = "mk_loraModule_common_stopDebuggerMode"
private let mk_loraModule_common_popToRootViewControllerNotification = "mk_loraModule_common_popToRootViewControllerNotification"

public class MKLoRaSwiftDebuggerController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftDebuggerPageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self

        tableView.backgroundColor = .white

        tableView.layer.masksToBounds = true
        tableView.layer.borderColor = MKLine.color.cgColor
        tableView.layer.borderWidth = MKLine.height
        tableView.layer.cornerRadius = 5
        return tableView
    }()

    private var dataList: [MKLoRaSwiftDebuggerCellModel] = []

    private var contentList: [String] = []

    private lazy var startButton: UIButton = {
        let startButton = MKSwiftUIAdaptor.createRoundedButton(title: "Start",
                                                               target: self,
                                                               action: #selector(startButtonPressed))
        return startButton
    }()

    private lazy var syncIcon: UIImageView = {
        let syncIcon = UIImageView()
        syncIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_sync_disableIcon")
        return syncIcon
    }()

    private lazy var deleteButton: MKLoRaSwiftDebuggerButton = {
        let deleteButton = MKLoRaSwiftDebuggerButton()
        deleteButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_delete_disableIcon")
        deleteButton.msgLabel.text = "Delete"
        deleteButton.isEnabled = false
        deleteButton.addTarget(self, action: #selector(deleteButtonPressed), for: .touchUpInside)
        return deleteButton
    }()

    private lazy var exportButton: MKLoRaSwiftDebuggerButton = {
        let exportButton = MKLoRaSwiftDebuggerButton()
        exportButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_export_disableIcon")
        exportButton.msgLabel.text = "Export"
        exportButton.isEnabled = false
        exportButton.addTarget(self, action: #selector(exportButtonPressed), for: .touchUpInside)
        return exportButton
    }()

    private var isLoading: Bool = false

    private lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY-MM-dd HH:mm:ss"
        return formatter
    }()

    private var logStartTime: String = ""

    /// 用户是否是点击了返回按钮
    private var leftAction: Bool = false

    deinit {
        NotificationCenter.default.post(name: NSNotification.Name(mk_loraModule_common_stopDebuggerMode), object: nil)
        if let name = pageProtocol?.debuggerModeStopNotificationName() {
            postNotification(withName: name)
        }
        NotificationCenter.default.removeObserver(self)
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
        loadSubViews()
        readDataFromLocal()
        // 进入debugger模式之后，即使设备断开连接，也要停留在当前页面
        NotificationCenter.default.post(name: NSNotification.Name(mk_loraModule_common_startDebuggerMode), object: nil)
        if let name = pageProtocol?.debuggerModeStartNotificationName() {
            postNotification(withName: name)
        }
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceDisconnect),
                                               name: NSNotification.Name(mk_loraModule_common_peripheralConnectStateChangedNotification),
                                               object: nil)
        if let notificationName = pageProtocol?.peripheralConnectStateChangedNotificationName(),
           MKValid.isStringValid(notificationName) {
            NotificationCenter.default.addObserver(self,
                                                   selector: #selector(deviceDisconnect),
                                                   name: NSNotification.Name(notificationName),
                                                   object: nil)
        }
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        let isConnected = pageProtocol?.isDeviceConnected ?? false
        if !isConnected {
            // 当前设备已经断开连接，则返回扫描页面
            NotificationCenter.default.post(name: NSNotification.Name(mk_loraModule_common_popToRootViewControllerNotification), object: nil)
            if let name = pageProtocol?.popToRootViewControllerNotificationName() {
                postNotification(withName: name)
            }
            return
        }
        // 当前设备正常连接，返回上一级页面
        leftAction = true
        pageProtocol?.stopDebuggerMode()
        if contentList.count > 0 {
            // 将当前contentList数据保存到本地
            saveConteneDatas()
        } else {
            // 当前没有需要保存的数据，则直接返回
            super.leftButtonMethod()
        }
    }

    // MARK: - note

    @objc private func deviceDisconnect() {
        // 设备断开连接
        startButton.isSelected = false
        syncIcon.layer.removeAnimation(forKey: "mk_loraModule_common_syncAnimation")
        isLoading = false
        startButton.setTitle("Start", for: .normal)
        pageProtocol?.stopDebuggerMode()
        if contentList.count > 0 {
            // 将当前contentList数据保存到本地
            saveConteneDatas()
        }
    }

    // MARK: - event method

    @objc private func startButtonPressed() {
        if dataList.count >= 10 {
            showTipsAlert("Up to 10 log files can be stored, please delete the useless logs first!")
            return
        }
        if pageProtocol?.isDeviceConnected != true {
            showTipsAlert("The device is disconnected.")
            return
        }
        startButton.isSelected = !startButton.isSelected
        syncIcon.layer.removeAnimation(forKey: "mk_loraModule_common_syncAnimation")
        isLoading = startButton.isSelected
        if !startButton.isSelected {
            // 停止
            startButton.setTitle("Start", for: .normal)
            pageProtocol?.stopDebuggerMode()
            // 将当前contentList数据保存到本地
            saveConteneDatas()
            return
        }
        // 开始监听
        logStartTime = formatter.string(from: Date())
        deleteButton.isEnabled = false
        exportButton.isEnabled = false
        deleteButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_delete_disableIcon")
        exportButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_export_disableIcon")
        startButton.setTitle("Stop", for: .normal)
        contentList.removeAll()
        pageProtocol?.startDebuggerMode(logBlock: { [weak self] log in
            guard let self = self else { return }
            if self.isLoading && MKValid.isStringValid(log) {
                self.contentList.append(log)
            }
        })
        syncIcon.layer.add(refreshAnimation(1), forKey: "mk_loraModule_common_syncAnimation")
    }

    @objc private func deleteButtonPressed() {
        MKSwiftHudManager.shared.showHUD(with: "Waiting...", in: view, isPenetration: false)
        pageProtocol?.deleteAllLogs(sucBlock: { [weak self] in
            guard let self = self else { return }
            var tempList: [MKLoRaSwiftDebuggerCellModel] = []
            for cellModel in self.dataList {
                if !cellModel.selected {
                    // 未选中的就是保留的
                    cellModel.index = tempList.count
                    tempList.append(cellModel)
                }
            }
            self.dataList.removeAll()
            self.dataList.append(contentsOf: tempList)
            self.saveDataListToLocal()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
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
        let infoDictionary = Bundle.main.infoDictionary
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        let bodyMsg = "APP Version: \(version) + + OS: \(UIDevice.current.systemVersion)"
        let mailComposer = MFMailComposeViewController()
        mailComposer.mailComposeDelegate = self

        // 收件人
        mailComposer.setToRecipients(["Development@mokotechnology.com"])
        // 邮件主题
        mailComposer.setSubject("Feedback of mail")
        mailComposer.setMessageBody(bodyMsg, isHTML: false)
        let macAddress = pageProtocol?.macAddress ?? ""
        for cellModel in dataList {
            if cellModel.selected {
                // 选中要发送的数据
                let stringToWrite = cellModel.logInfo
                guard let stringData = stringToWrite.data(using: .utf8) else { continue }
                let fileName = "\(macAddress) \(cellModel.timeMsg).txt"
                mailComposer.addAttachmentData(stringData, mimeType: "application/txt", fileName: fileName)
            }
        }
        present(mailComposer, animated: true, completion: nil)
    }

    // MARK: - private method

    private func popToPreviousPage() {
        super.leftButtonMethod()
    }

    private func postNotification(withName name: String) {
        if !MKValid.isStringValid(name) {
            return
        }
        NotificationCenter.default.post(name: NSNotification.Name(name), object: nil)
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

    private func readDataFromLocal() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        pageProtocol?.fetchLogData(sucBlock: { [weak self] logList in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadTableViewDatas(logList)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadTableViewDatas(_ logList: [[String: Any]]) {
        var tempDataList: [MKLoRaSwiftDebuggerCellModel] = []
        for (i, dic) in logList.enumerated() {
            let cellModel = MKLoRaSwiftDebuggerCellModel()
            cellModel.index = logList.count - 1 - i
            cellModel.logInfo = dic["logDetails"] as? String ?? ""
            cellModel.timeMsg = dic["date"] as? String ?? ""
            tempDataList.append(cellModel)
        }

        let tempArray = tempDataList.sorted { $0.timeMsg < $1.timeMsg }
        dataList.append(contentsOf: tempArray)

        tableView.reloadData()
    }

    private func saveConteneDatas() {
        if contentList.count == 0 {
            showTipsAlert("No debug logs are sent during this process!")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Waiting...", in: view, isPenetration: false)
        var text = ""
        for content in contentList {
            let tempString = "\n\(content)"
            text += tempString
        }
        let cellModel = MKLoRaSwiftDebuggerCellModel()
        cellModel.index = dataList.count
        cellModel.selected = false
        cellModel.logInfo = text
        cellModel.timeMsg = logStartTime
        dataList.append(cellModel)
        saveDataListToLocal()
        contentList.removeAll()
    }

    private func saveDataListToLocal() {
        var tempList: [[String: Any]] = []
        for cellModel in dataList {
            let dic: [String: Any] = [
                "date": cellModel.timeMsg,
                "logDetails": cellModel.logInfo,
            ]
            tempList.append(dic)
        }
        pageProtocol?.insertLogDatas(tempList, macAddress: pageProtocol?.macAddress ?? "", sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            if self.leftAction {
                // 用户点击返回按钮，由于有未保存的数据，所以走数据保存流程，保存成功才会返回上一级页面
                self.popToPreviousPage()
            } else {
                self.updateTopButtonState()
                self.tableView.reloadData()
            }
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateTopButtonState() {
        var enable = false
        for cellModel in dataList {
            if cellModel.selected {
                enable = true
                break
            }
        }
        deleteButton.isEnabled = enable
        exportButton.isEnabled = enable
        if enable {
            // 选中了，可以删除或者导出
            deleteButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_delete_enableIcon")
            exportButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_export_enableIcon")
            return
        }
        // 不存在选中的
        deleteButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_delete_disableIcon")
        exportButton.topIcon.image = MKLoRaSwiftResource.icon(name: "mk_loraModule_common_export_disableIcon")
    }

    private func showTipsAlert(_ msg: String) {
        let cancelAction = MKSwiftAlertViewAction(title: "OK", handler: {
        })
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.showAlert(title: "Tips!", message: msg, notificationName: mk_loraModule_common_needDismissAlert)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Debugger Mode"
        let headerView = tableHeaderView()
        view.addSubview(headerView)
        headerView.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.height.equalTo(90)
        }
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(headerView.snp.bottom)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func tableHeaderView() -> UIView {
        let headerViewHeight: CGFloat = 90
        let tableHeaderView = UIView(frame: CGRect(x: 0, y: 0, width: MKScreen.width, height: headerViewHeight))
        tableHeaderView.backgroundColor = .white

        let buttonIconWidth: CGFloat = 70
        let buttonIconHeight: CGFloat = 45

        tableHeaderView.addSubview(startButton)
        startButton.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.width.equalTo(80)
            make.height.equalTo(40)
            make.centerY.equalToSuperview()
        }

        tableHeaderView.addSubview(syncIcon)
        syncIcon.snp.makeConstraints { make in
            make.left.equalTo(20 + 80 + 20)
            make.width.height.equalTo(25)
            make.centerY.equalToSuperview()
        }

        tableHeaderView.addSubview(deleteButton)
        deleteButton.snp.makeConstraints { make in
            make.left.equalTo(20 + 80 + 20 + 25 + 20)
            make.width.equalTo(buttonIconWidth)
            make.height.equalTo(buttonIconHeight)
            make.centerY.equalToSuperview()
        }

        tableHeaderView.addSubview(exportButton)
        exportButton.snp.makeConstraints { make in
            make.left.equalTo(20 + 80 + 20 + 25 + 20 + buttonIconHeight + 20)
            make.width.equalTo(buttonIconWidth)
            make.height.equalTo(buttonIconHeight)
            make.centerY.equalToSuperview()
        }

        return tableHeaderView
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftDebuggerController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftDebuggerController: UITableViewDataSource {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKLoRaSwiftDebuggerCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKLoRaSwiftDebuggerCellDelegate
extension MKLoRaSwiftDebuggerController: MKLoRaSwiftDebuggerCellDelegate {

    public func mk_loraModuleDebuggerCellSelectedChanged(_ index: Int, selected: Bool) {
        if isLoading {
            // 正在加载，不允许操作
            tableView.reloadData()
            return
        }
        guard index < dataList.count else { return }
        let cellModel = dataList[index]
        cellModel.selected = selected
        updateTopButtonState()
    }
}

// MARK: - MFMailComposeViewControllerDelegate
extension MKLoRaSwiftDebuggerController: MFMailComposeViewControllerDelegate {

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

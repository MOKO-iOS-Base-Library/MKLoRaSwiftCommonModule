//
//  MKLoRaSwiftUpdateController.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import UIKit
import UniformTypeIdentifiers
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// OTA 升级页面
public class MKLoRaSwiftUpdateController: MKSwiftBaseViewController {

    public var pageProtocol: MKLoRaSwiftUpdatePageProtocol?

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = tableHeader()
        return tableView
    }()

    private var dataList: [MKSwiftNormalTextCellModel] = []

    private lazy var nordicDFUModule: MKLoRaSwiftNordicDFUModule = {
        MKLoRaSwiftNordicDFUModule()
    }()

    private lazy var wapperDFUModule: MKLoRaSwiftWapperDFUModule = {
        MKLoRaSwiftWapperDFUModule()
    }()

    private var monitorQueue: DispatchQueue?

    private var monitorSource: DispatchSourceFileSystemObject?

    deinit {
        monitorSource?.cancel()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadFileList()
        startMonitoringDFUFiles()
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

    // MARK: - Event method

    @objc private func selectBtnPressed() {
        let dataType = UTType("public.data") ?? .data
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [dataType])
        documentPicker.delegate = self
        documentPicker.allowsMultipleSelection = false
        present(documentPicker, animated: true, completion: nil)
    }

    // MARK: - DFU

    private func startDFUWithFilePath(_ filePath: String) {
        if !MKValid.isStringValid(filePath) {
            view.showCentralToast("Firmware cannot be empty!")
            return
        }
        guard let pageProtocol = pageProtocol else {
            view.showCentralToast("The protocol cannot be empty!")
            return
        }
        // 抛出该通知，设备信息页面再次返回不需要读取任何数据了，防止出现读取错误
        if let notificationName = pageProtocol.mk_lora_update_startDfuNotificationName(),
           MKValid.isStringValid(notificationName) {
            NotificationCenter.default.post(name: Notification.Name(notificationName), object: nil)
        }
        leftButton.isEnabled = false
        MKSwiftHudManager.shared.showHUD(with: "Waiting...", in: view, isPenetration: false)
        let peripheral = pageProtocol.mk_lora_update_peripheral()
        if pageProtocol.mk_lora_update_useDFUWapper() {
            // MKDFUWapper升级
            if let notificationName = pageProtocol.mk_lora_update_dfuStateChangedNotificationName() {
                wapperDFUModule.stateChangedNotificationName = notificationName
            }
            wapperDFUModule.update(peripheral: peripheral, disconnectBlock: { [weak self] in
                self?.pageProtocol?.mk_lora_update_disconnect()
            }, filePath: filePath, progressBlock: { _ in

            }, sucBlock: { [weak self] in
                self?.updateSuccess()
            }, failedBlock: { [weak self] _ in
                self?.updateFailed()
            })
            return
        }
        // NordicDFU升级
        nordicDFUModule.update(peripheral: peripheral, filePath: filePath, progressBlock: { _ in

        }, sucBlock: { [weak self] in
            self?.updateSuccess()
        }, failedBlock: { [weak self] _ in
            self?.updateFailed()
        }, centralDeallocBlock: { [weak self] in
            self?.pageProtocol?.mk_lora_update_centralManagerDealloc()
        })
    }

    private func updateSuccess() {
        MKSwiftHudManager.shared.showHUD(with: "Update firmware successfully!", in: view, isPenetration: false)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
            self?.updateComplete()
        }
    }

    private func updateFailed() {
        MKSwiftHudManager.shared.showHUD(with: "Opps!DFU Failed. Please try again!", in: view, isPenetration: false)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.updateComplete()
        }
    }

    private func updateComplete() {
        leftButton.isEnabled = true
        MKSwiftHudManager.shared.hide()
        pageProtocol?.mk_lora_update_cleanUpAfterUpdate()
        navigationController?.popToRootViewController(animated: true)
    }

    // MARK: - 监听文件

    private func startMonitoringDFUFiles() {
        let directoryPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).last ?? ""
        let filedes = open(directoryPath, O_EVTONLY)
        if filedes < 0 {
            return
        }
        // 创建 dispatch queue, 当文件改变事件发生时会发送到该 queue
        let monitorQueue = DispatchQueue(label: "ZFileMonitorQueue")
        self.monitorQueue = monitorQueue

        // 创建 GCD source. 将用于监听 file descriptor 来判断是否有文件写入操作
        let monitorSource = DispatchSource.makeFileSystemObjectSource(fileDescriptor: filedes,
                                                                     eventMask: .write,
                                                                     queue: monitorQueue)
        // 当文件发生改变时会调用该 block
        monitorSource.setEventHandler { [weak self] in
            // 在文件发生改变时发出通知
            DispatchQueue.main.async {
                // 监听到有文件了
                self?.loadFileList()
            }
        }
        // 当文件监听停止时会调用该 block
        monitorSource.setCancelHandler {
            // 关闭文件监听时, 关闭该 file descriptor
            close(filedes)
        }
        // 开始监听文件
        monitorSource.resume()
        self.monitorSource = monitorSource
    }

    private func currentFileList() -> [String]? {
        // 获取指定路径对应文件夹下的所有文件
        let document = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).last ?? ""
        return try? FileManager.default.contentsOfDirectory(atPath: document)
    }

    private func loadFileList() {
        guard let list = currentFileList(), MKValid.isArrayValid(list) else { return }
        dataList.removeAll()
        for fileName in list {
            let model = MKSwiftNormalTextCellModel()
            model.leftMsg = fileName
            dataList.append(model)
        }
        tableView.reloadData()
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "OTA"
        rightButton.isHidden = true
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    private func tableHeader() -> UIView {
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: MKScreen.width, height: 60))
        headerView.backgroundColor = .white

        let selectBtn = MKSwiftUIAdaptor.createRoundedButton(title: "Select Firmware",
                                                             target: self,
                                                             action: #selector(selectBtnPressed))
        selectBtn.frame = CGRect(x: (MKScreen.width - 200) / 2, y: 10, width: 200, height: 40)
        headerView.addSubview(selectBtn)

        return headerView
    }
}

// MARK: - UITableViewDelegate
extension MKLoRaSwiftUpdateController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let firmwareModel = dataList[indexPath.row]
        if !MKValid.isStringValid(firmwareModel.leftMsg) {
            view.showCentralToast("Firmware cannot be empty!")
            return
        }
        let document = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).last ?? ""
        let filePath = (document as NSString).appendingPathComponent(firmwareModel.leftMsg)
        startDFUWithFilePath(filePath)
    }
}

// MARK: - UITableViewDataSource
extension MKLoRaSwiftUpdateController: UITableViewDataSource {

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        return cell
    }
}

// MARK: - UIDocumentPickerDelegate
extension MKLoRaSwiftUpdateController: UIDocumentPickerDelegate {

    public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let sourceURL = urls.first else {
            return
        }
        let documentDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).last ?? ""
        let fileName = sourceURL.lastPathComponent
        let destPath = (documentDir as NSString).appendingPathComponent(fileName)

        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: destPath) {
            try? fileManager.removeItem(atPath: destPath)
        }

        var success = false
        if sourceURL.startAccessingSecurityScopedResource() {
            do {
                try fileManager.copyItem(at: sourceURL, to: URL(fileURLWithPath: destPath))
                success = true
            } catch {
                success = false
            }
            sourceURL.stopAccessingSecurityScopedResource()
        }

        if success {
            startDFUWithFilePath(destPath)
        } else {
            view.showCentralToast("Failed to import firmware file!")
        }
    }

    public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // 用户取消选择，无需处理
    }
}

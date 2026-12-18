//
//  MKLoRaSwiftLogDatabaseManager.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

/// 设备日志数据库管理
public class MKLoRaSwiftLogDatabaseManager {

    /// 插入设备日志
    /// - Parameters:
    ///   - logList: 日志列表
    ///   - macAddress: 设备的 mac 地址，作为数据库前缀名字区分不同设备
    ///   - databaseName: 数据库名称
    ///   - tableName: 日志表名称
    public class func insertLogDatas(_ logList: [[String: Any]]?,
                                     macAddress: String,
                                     databaseName: String,
                                     tableName: String,
                                     sucBlock: (() -> Void)?,
                                     failedBlock: ((NSError) -> Void)?) {
        guard let logList = logList else {
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        let dbPath = MKPath.filePath(databaseName)
        guard let db = MKLoRaSwiftSQLiteDatabase(path: dbPath) else {
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        let sqlCreateTable = "create table if not exists \(tableName) (macAddress text,date text,logDetails text)"
        guard db.execute(sqlCreateTable) else {
            db.close()
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        for logDic in logList {
            let date = MKValid.safeString(logDic["date"])
            let existList = db.query("select * from \(tableName) where macAddress = ? and date = ?",
                                     params: [macAddress, date])
            if !existList.isEmpty {
                // 存在该设备，更新设备
                db.execute("UPDATE \(tableName) SET logDetails = ? where macAddress = ?",
                           params: [MKValid.safeString(logDic["logDetails"]), macAddress])
            } else {
                // 不存在，插入设备
                db.execute("INSERT INTO \(tableName) (macAddress,date,logDetails) VALUES (?,?,?)",
                           params: [macAddress, date, MKValid.safeString(logDic["logDetails"])])
            }
        }
        db.close()
        if let sucBlock = sucBlock {
            MKLoRaSwiftDispatchMainSafe {
                sucBlock()
            }
        }
    }

    /// 读取本地日志
    public class func readLocalLogs(macAddress: String,
                                    databaseName: String,
                                    tableName: String,
                                    sucBlock: (([[String: String]]) -> Void)?,
                                    failedBlock: ((NSError) -> Void)?) {
        let dbPath = MKPath.filePath(databaseName)
        guard let db = MKLoRaSwiftSQLiteDatabase(path: dbPath) else {
            operationFailedBlock(failedBlock, msg: "get data error")
            return
        }
        var tempDataList: [[String: String]] = []
        let result = db.query("SELECT * FROM \(tableName) where macAddress = ?", params: [macAddress])
        for dic in result {
            tempDataList.append([
                "macAddress": MKValid.safeString(dic["macAddress"]),
                "logDetails": MKValid.safeString(dic["logDetails"]),
                "date": MKValid.safeString(dic["date"]),
            ])
        }
        db.close()
        if let sucBlock = sucBlock {
            MKLoRaSwiftDispatchMainSafe {
                sucBlock(tempDataList)
            }
        }
    }

    /// 删除本地日志
    public class func deleteDatas(macAddress: String,
                                  databaseName: String,
                                  tableName: String,
                                  sucBlock: (() -> Void)?,
                                  failedBlock: ((NSError) -> Void)?) {
        let dbPath = MKPath.filePath(databaseName)
        guard let db = MKLoRaSwiftSQLiteDatabase(path: dbPath) else {
            operationFailedBlock(failedBlock, msg: "fail to delete")
            return
        }
        let result = db.execute("DELETE FROM \(tableName) where macAddress = ?", params: [macAddress])
        db.close()
        guard result else {
            operationFailedBlock(failedBlock, msg: "fail to delete")
            return
        }
        if let sucBlock = sucBlock {
            MKLoRaSwiftDispatchMainSafe {
                sucBlock()
            }
        }
    }

    private class func operationFailedBlock(_ block: ((NSError) -> Void)?, msg: String) {
        guard let block = block else { return }
        let error = NSError(domain: "com.moko.databaseOperation",
                            code: -111111,
                            userInfo: ["errorInfo": msg])
        MKLoRaSwiftDispatchMainSafe {
            block(error)
        }
    }
}

//
//  MKLoRaSwiftSQLiteHelper.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation
import SQLite3

/// 轻量 SQLite 封装，替代 OC 版对 FMDB 的依赖。
final class MKLoRaSwiftSQLiteDatabase {

    private var db: OpaquePointer?

    init?(path: String) {
        guard sqlite3_open(path, &db) == SQLITE_OK else {
            sqlite3_close(db)
            db = nil
            return nil
        }
    }

    func close() {
        guard let db = db else { return }
        sqlite3_close(db)
        self.db = nil
    }

    deinit {
        close()
    }

    /// 执行无返回值 SQL（建表 / 插入 / 更新 / 删除）
    @discardableResult
    func execute(_ sql: String, params: [String] = []) -> Bool {
        guard let db = db, let stmt = prepare(sql: sql, params: params) else { return false }
        defer { sqlite3_finalize(stmt) }
        return sqlite3_step(stmt) == SQLITE_DONE
    }

    /// 查询 SQL，返回字典数组，key 为列名
    func query(_ sql: String, params: [String] = []) -> [[String: String]] {
        guard let db = db, let stmt = prepare(sql: sql, params: params) else { return [] }
        defer { sqlite3_finalize(stmt) }
        var results: [[String: String]] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            var row: [String: String] = [:]
            let count = sqlite3_column_count(stmt)
            for index in 0..<count {
                guard let namePtr = sqlite3_column_name(stmt, index) else { continue }
                let key = String(cString: namePtr)
                if let valuePtr = sqlite3_column_text(stmt, index) {
                    row[key] = String(cString: valuePtr)
                } else {
                    row[key] = ""
                }
            }
            results.append(row)
        }
        return results
    }

    private func prepare(sql: String, params: [String]) -> OpaquePointer? {
        guard let db = db else { return nil }
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return nil }
        for (index, value) in params.enumerated() {
            sqlite3_bind_text(stmt, Int32(index + 1), (value as NSString).utf8String, -1, nil)
        }
        return stmt
    }
}

/// 主线程安全回调（需在非隔离上下文使用）
func MKLoRaSwiftDispatchMainSafe(_ closure: @escaping () -> Void) {
    if Thread.isMainThread {
        closure()
    } else {
        DispatchQueue.main.async(execute: closure)
    }
}

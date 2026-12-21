//
//  MKADSwiftOperation.swift
//  MKLoRaWANADSwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信任务（对应 OC `MKADOperation`）
public final class MKADSwiftOperation: Operation, MKSwiftBleOperationProtocol, @unchecked Sendable {

    public typealias CompleteBlock = (Error?, Any?) -> Void

    // MARK: - Property

    /// 超过 2s 没有接收到新的数据，超时
    private var receiveTimer: DispatchSourceTimer?

    /// 线程 ID
    private let operationID: MKADSwiftTaskOperationID

    /// 线程结束时候的回调
    private let completeBlock: CompleteBlock?

    /// 发送命令回调
    private let commandBlock: (() -> Void)?

    /// 超时标志
    private var timeout: Bool = false

    /// 接受数据超时个数
    private var receiveTimerCount: Int = 0

    /// 分帧数据使用
    private var dataList: [Data] = []

    private let lock = NSLock()

    private var _executing: Bool = false
    private var _finished: Bool = false

    // MARK: - Init

    /// 初始化通信线程
    /// - Parameters:
    ///   - operationID: 当前线程的任务 ID
    ///   - commandBlock: 发送命令回调
    ///   - completeBlock: 数据通信完成回调
    public init(operationID: MKADSwiftTaskOperationID,
                commandBlock: @escaping () -> Void,
                completeBlock: @escaping CompleteBlock) {
        self.operationID = operationID
        self.commandBlock = commandBlock
        self.completeBlock = completeBlock
        super.init()
    }

    deinit {
        receiveTimer?.cancel()
        receiveTimer = nil
    }

    // MARK: - Operation

    public override var isAsynchronous: Bool { true }

    public override var isExecuting: Bool { _executing }

    public override var isFinished: Bool { _finished }

    public override func start() {
        if isFinished || isCancelled {
            willChangeValue(forKey: "isFinished")
            _finished = true
            didChangeValue(forKey: "isFinished")
            return
        }
        willChangeValue(forKey: "isExecuting")
        _executing = true
        didChangeValue(forKey: "isExecuting")
        startCommunication()
    }

    // MARK: - MKSwiftBleOperationProtocol

    public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic) {
        dataParserReceivedData(MKADSwiftTaskAdopter.parseReadData(with: characteristic))
    }

    public func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic) {
        dataParserReceivedData(MKADSwiftTaskAdopter.parseWriteData(with: characteristic))
    }

    // MARK: - Private method

    private func startCommunication() {
        if isCancelled {
            return
        }
        commandBlock?()
        startReceiveTimer()
    }

    /// 当 5s 内没有接收到新的数据的时候，也认为是接受超时
    private func startReceiveTimer() {
        let queue = DispatchQueue.global(qos: .default)
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now(), repeating: .milliseconds(100))
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            self.lock.lock()
            let isTimeout = self.timeout
            let count = self.receiveTimerCount
            if isTimeout || count >= 50 {
                self.receiveTimerCount = 0
                self.lock.unlock()
                self.communicationTimeout()
                return
            }
            self.receiveTimerCount += 1
            self.lock.unlock()
        }
        if isCancelled {
            return
        }
        timer.resume()
        receiveTimer = timer
    }

    private func finishOperation() {
        willChangeValue(forKey: "isExecuting")
        _executing = false
        didChangeValue(forKey: "isExecuting")
        willChangeValue(forKey: "isFinished")
        _finished = true
        didChangeValue(forKey: "isFinished")
    }

    private func communicationTimeout() {
        lock.lock()
        timeout = true
        lock.unlock()
        receiveTimer?.cancel()
        receiveTimer = nil
        finishOperation()
        completeBlock?(MKADSwiftError.operation("Communication timeout"), nil)
    }

    private func dataParserReceivedData(_ dataDic: [String: Any]) {
        if isCancelled || !_executing || dataDic.isEmpty || timeout {
            return
        }
        guard let operationIDValue = dataDic["operationID"] as? Int,
              let currentID = MKADSwiftTaskOperationID(rawValue: operationIDValue) else {
            return
        }
        if currentID == .default || currentID != operationID {
            return
        }
        guard let returnData = dataDic["returnData"] as? [String: Any], !returnData.isEmpty else {
            return
        }
        // 分帧数据
        if let totalNum = returnData[MKADSwiftTaskAdopterKey.totalNum] as? String, !totalNum.isEmpty {
            lock.lock()
            receiveTimerCount = 0
            lock.unlock()
            if let data = returnData[MKADSwiftTaskAdopterKey.content] as? Data {
                dataList.append(data)
            }
            if dataList.count == (Int(totalNum) ?? 0) {
                receiveTimer?.cancel()
                receiveTimer = nil
                finishOperation()
                completeBlock?(nil, dataList)
            }
            return
        }
        receiveTimer?.cancel()
        receiveTimer = nil
        finishOperation()
        completeBlock?(nil, returnData)
    }
}

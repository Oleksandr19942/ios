//
//  AudioConverter.swift
//  2ndOpinion
//
//  Created by Oleksandr Metelev on 31.03.2025.
//

import Foundation

class AudioConverter {
    static func convert(_ audioData: Data, fromSampleRate: Double, toSampleRate: Double) -> Data {
        let sampleCount = audioData.count / MemoryLayout<Int16>.size
        let newSampleCount = Int(Double(sampleCount) * toSampleRate / fromSampleRate)
        var newData = Data(capacity: newSampleCount * MemoryLayout<Int16>.size)
        
        audioData.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
            let samples = buffer.bindMemory(to: Int16.self)
            for i in 0..<newSampleCount {
                let oldIndex = Double(i) * fromSampleRate / toSampleRate
                let lowerIndex = Int(oldIndex)
                let fraction = oldIndex - Double(lowerIndex)
                
                if lowerIndex + 1 < sampleCount {
                    let lowerSample = Double(samples[lowerIndex])
                    let upperSample = Double(samples[lowerIndex + 1])
                    let interpolatedSample = Int16(lowerSample + (upperSample - lowerSample) * fraction)
                    newData.append(contentsOf: withUnsafeBytes(of: interpolatedSample) { Array($0) })
                } else if lowerIndex < sampleCount {
                    newData.append(contentsOf: withUnsafeBytes(of: samples[lowerIndex]) { Array($0) })
                }
            }
        }
        return newData
    }
}

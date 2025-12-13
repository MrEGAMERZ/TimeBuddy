import Foundation
import AVFoundation

class BackgroundAudioManager {
    static let shared = BackgroundAudioManager()
    
    private var audioPlayer: AVAudioPlayer?
    
    private init() {
        setupAudioSession()
    }
    
    func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error)")
        }
    }
    
    func startBackgroundAudio() {
        // Create a silent audio file in memory
        guard let silentAudioURL = createSilentAudio() else {
            print("Failed to create silent audio")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: silentAudioURL)
            audioPlayer?.numberOfLoops = -1 // Loop indefinitely
            audioPlayer?.volume = 0.01 // Nearly silent
            audioPlayer?.play()
            print("✅ Background audio started")
        } catch {
            print("Failed to play silent audio: \(error)")
        }
    }
    
    func stopBackgroundAudio() {
        audioPlayer?.stop()
        audioPlayer = nil
        print("🛑 Background audio stopped")
    }
    
    private func createSilentAudio() -> URL? {
        let fileName = "silence.wav"
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let audioURL = paths[0].appendingPathComponent(fileName)
        
        // Check if file already exists
        if FileManager.default.fileExists(atPath: audioURL.path) {
            return audioURL
        }
        
        // Create a 1-second silent audio file
        let sampleRate = 44100.0
        let duration = 1.0
        let numSamples = Int(sampleRate * duration)
        
        var samples = [Int16](repeating: 0, count: numSamples)
        
        let audioFormat = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: sampleRate, channels: 1, interleaved: false)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat!, frameCapacity: AVAudioFrameCount(numSamples)) else {
            return nil
        }
        
        buffer.frameLength = AVAudioFrameCount(numSamples)
        
        // Write silent samples
        if let channelData = buffer.int16ChannelData {
            for i in 0..<numSamples {
                channelData[0][i] = samples[i]
            }
        }
        
        // Save to file
        do {
            let audioFile = try AVAudioFile(forWriting: audioURL, settings: audioFormat!.settings)
            try audioFile.write(from: buffer)
            return audioURL
        } catch {
            print("Error creating silent audio file: \(error)")
            return nil
        }
    }
}

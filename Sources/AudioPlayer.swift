import SwiftUI
import AVFoundation

struct MusicTrack: Identifiable {
    let id = UUID()
    let url: URL

    var title: String {
        url.deletingPathExtension().lastPathComponent
    }
}

class AudioPlayer: ObservableObject {
    @Published var tracks: [MusicTrack] = []
    @Published var currentIndex = 0
    @Published var isPlaying = false
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0

    private var player: AVAudioPlayer?
    private var timer: Timer?

    var currentTrack: MusicTrack? {
        guard tracks.indices.contains(currentIndex) else {
            return nil
        }
        return tracks[currentIndex]
    }

    init() {
        try? AVAudioSession.sharedInstance().setCategory(
            .playback,
            mode: .default
        )
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func addTrack(url: URL) {
        let destination = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent(url.lastPathComponent)

        do {
            if !FileManager.default.fileExists(
                atPath: destination.path
            ) {
                try FileManager.default.copyItem(
                    at: url,
                    to: destination
                )
            }

            tracks.append(MusicTrack(url: destination))

        } catch {
            print("Import error:", error)
        }
    }

    func play(index: Int) {
        guard tracks.indices.contains(index) else { return }

        currentIndex = index

        do {
            player = try AVAudioPlayer(
                contentsOf: tracks[index].url
            )

            player?.prepareToPlay()
            player?.play()

            duration = player?.duration ?? 0
            isPlaying = true

            startTimer()

        } catch {
            print("Playback error:", error)
        }
    }

    func togglePlayback() {
        guard let player = player else {
            if !tracks.isEmpty {
                play(index: currentIndex)
            }
            return
        }

        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
        }
    }

    func next() {
        guard !tracks.isEmpty else { return }
        play(index: (currentIndex + 1) % tracks.count)
    }

    func previous() {
        guard !tracks.isEmpty else { return }
        play(index: (currentIndex - 1 + tracks.count) % tracks.count)
    }

    func seek(to value: Double) {
        player?.currentTime = value
        currentTime = value
    }

    private func startTimer() {
        timer?.invalidate()

        timer = Timer.scheduledTimer(
            withTimeInterval: 0.5,
            repeats: true
        ) { [weak self] _ in
            guard let self = self else { return }

            self.currentTime = self.player?.currentTime ?? 0

            if let player = self.player,
               !player.isPlaying,
               self.isPlaying,
               player.currentTime >= player.duration {
                self.next()
            }
        }
    }
}

import Foundation
import Speech
import AVFoundation

// usage: swift transcribe.swift <audio> <out.json>
let args = CommandLine.arguments
let inURL = URL(fileURLWithPath: args[1])
let outURL = URL(fileURLWithPath: args[2])

struct Word: Codable { let text: String; let start: Double; let end: Double }
struct Seg: Codable { let text: String; let start: Double; let end: Double; let words: [Word] }

@main
struct Main {
  static func main() async {
    do {
      let locale = Locale(identifier: "zh-CN")
      guard let supported = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
        print("zh-CN not supported"); exit(2)
      }
      print("locale:", supported.identifier)
      let transcriber = SpeechTranscriber(locale: supported, transcriptionOptions: [], reportingOptions: [], attributeOptions: [.audioTimeRange])
      if let req = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
        print("downloading speech assets..."); try await req.downloadAndInstall(); print("assets ready")
      }
      let analyzer = SpeechAnalyzer(modules: [transcriber])
      let file = try AVAudioFile(forReading: inURL)
      var segs: [Seg] = []
      let collector = Task {
        for try await r in transcriber.results {
          var words: [Word] = []
          var s = Double.greatestFiniteMagnitude, e = 0.0
          for run in r.text.runs {
            let t = String(r.text[run.range].characters)
            if let tr = run.audioTimeRange {
              let a = tr.start.seconds, b = tr.end.seconds
              words.append(Word(text: t, start: a, end: b)); s = min(s, a); e = max(e, b)
            }
          }
          let txt = String(r.text.characters)
          print(String(format: "[%.2f-%.2f] ", s, e) + txt)
          segs.append(Seg(text: txt, start: s, end: e, words: words))
        }
      }
      if let last = try await analyzer.analyzeSequence(from: file) {
        try await analyzer.finalizeAndFinish(through: last)
      } else { await analyzer.cancelAndFinishNow() }
      try await collector.value
      let enc = JSONEncoder(); enc.outputFormatting = [.prettyPrinted, .withoutEscapingSlashes]
      try enc.encode(segs).write(to: outURL)
      print("done", segs.count)
    } catch { print("ERROR:", error); exit(1) }
  }
}

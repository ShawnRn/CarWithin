import Foundation

/// Yadea's TCP control and UDP JPEG framing, expressed using CarWithin's existing protocol engine.
enum YadeaInstrumentProfile: String, CaseIterable {
    case fourThree = "4-3"
    case five = "5"
    case six = "6"
    case sharkII90 = "shark-ii-90"
    case seven = "7"

    static let defaultAddress = "192.168.7.1"

    var name: String {
        switch self {
        case .fourThree: return CWL("雅迪 4.3 寸")
        case .five: return CWL("雅迪 5 寸")
        case .six: return CWL("雅迪 6 寸")
        case .sharkII90: return CWL("雅迪白鲨二代 90")
        case .seven: return CWL("雅迪 7 寸星舰")
        }
    }

    var canvas: VehiclePreset.Canvas {
        switch self {
        // Double the 4.3-inch dimensions to satisfy the minimum CarPlay height.
        case .fourThree: return .init(width: 960, height: 544)
        case .five: return .init(width: 800, height: 384)
        case .six, .sharkII90: return .init(width: 960, height: 384)
        case .seven: return .init(width: 1024, height: 448)
        }
    }

    var display: DeclaredJPEGProtocol.Display {
        self == .fourThree
            ? .init(width: 480, height: 272, fps: 10)
            : .init(width: canvas.width, height: canvas.height, fps: 10)
    }

    func preset(address: String) -> VehiclePreset {
        let heartbeat = DeclaredJPEGProtocol.Exchange(sendHex: "", sendTemplate: [
            "hex:59 44 3C 00 00 00 10 1F 00 00 00 08",
            "u8:year", "u8:month", "u8:day", "u8:hour", "u8:minute", "u8:second",
            "hex:FF FF", "u8:packetSum8@2", "hex:4B 4A"
        ], reply: nil, waitMilliseconds: nil)
        let reply = DeclaredJPEGProtocol.Reply(
            bytes: 23, prefixHex: "59 44 4C", suffixHex: "4B 4A",
            lengthField: .init(headerBytes: 7, offset: 3, bytes: 4, bigEndian: true, adjustment: nil),
            minimumBytes: true, match: [.init(offset: 7, hex: "20")], counterOffset: nil
        )
        let start = DeclaredJPEGProtocol.Exchange(
            sendHex: "59 44 3C 00 00 00 10 10 00 00 00 08 05 9A F0 FF 00 00 05 9A 91 4B 4A",
            sendTemplate: nil, reply: reply, waitMilliseconds: nil
        )
        let end = DeclaredJPEGProtocol.Exchange(
            sendHex: "59 44 3C 00 00 00 10 13 00 00 00 08 02 FF FF FF FF FF FF FF 62 4B 4A",
            sendTemplate: nil, reply: nil, waitMilliseconds: nil
        )
        let rules = DeclaredJPEGProtocol(
            version: 1, start: [heartbeat, start], heartbeat: .init(intervalMilliseconds: 1000, exchange: heartbeat),
            end: end, output: display,
            displayReply: .init(step: 1, widthOffset: 12, heightOffset: 14, fpsOffset: 19, bigEndian: true),
            chunkBytes: 1434, frameLimit: 81_920, packetHeader: [
                "hex:59 44 3C", "u32be:chunkBytes+28", "hex:12", "u32be:chunkBytes+20",
                "u16le:frameCRC16Modbus", "u16be:chunkBytes", "u32be:frame", "u32be:frameBytes",
                "u32be:offset", "u32be:timestamp"
            ], packetTrailer: ["u8:packetSum8@2", "hex:4B 4A"],
            udpControl: nil, passthroughH264: nil, h264Bitrate: nil, repeatKeyframe: nil,
            initialSequence: 1, coalesceStartWrites: true, startTimeoutMilliseconds: 8000
        )
        return VehiclePreset(schemaVersion: 1, id: "carwithin.yadea-" + rawValue, revision: 1, name: name,
                             engine: .declaredJPEGV1, address: address, controlPort: 8888, videoPort: 8889,
                             updateRepository: nil, sourceCanvas: canvas, experimental: true, protocolRules: rules)
    }
}

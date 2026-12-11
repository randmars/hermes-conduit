import Foundation

/// An unset Watch asks the phone for the current hands-free target's default
/// on each new call. Application context (even newly delivered) is just a
/// cached snapshot and can never authorize capture.
struct WatchHostDefaultStart {
    static let phoneContextWait: TimeInterval = 3
    private static let requestKey = "watchHostDefaultRequest"
    private static let replyKey = "watchHostDefaultReply"
    private static let reservationKey = "watchHostDefaultReservation"

    /// Only starts that used a recommendation carry its reservation.
    /// Explicit modes and the old/unreachable phone fallback use the old wire.
    static func encodeStart(_ message: WatchVoiceWire.Message, reservation: UUID?) -> [String: Any] {
        var payload = WatchVoiceWire.encode(message)
        if let reservation { payload[reservationKey] = reservation.uuidString }
        return payload
    }

    static func reservationID(_ message: [String: Any]) -> UUID? {
        (message[reservationKey] as? String).flatMap(UUID.init(uuidString:))
    }
    let id = UUID()

    private struct Reply: Codable {
        let id: UUID
        let defaultsToLocalLive: Bool
    }

    var request: [String: Any] { [Self.requestKey: id.uuidString] }

    static func requestID(_ message: [String: Any]) -> UUID? {
        (message[requestKey] as? String).flatMap(UUID.init(uuidString:))
    }

    static func reply(to id: UUID, defaultsToLocalLive: Bool) -> [String: Any] {
        guard let data = try? JSONEncoder().encode(Reply(id: id, defaultsToLocalLive: defaultsToLocalLive)) else { return [:] }
        return [replyKey: data]
    }

    /// Nil keeps capture pending. With no current reply at the deadline,
    /// use the pre-feature fallback, not an old recommendation.
    func engineRawValue(reply: [String: Any], timedOut: Bool = false) -> String? {
        if let data = reply[Self.replyKey] as? Data,
           let answer = try? JSONDecoder().decode(Reply.self, from: data), answer.id == id {
            return answer.defaultsToLocalLive ? "localLive" : "geminiLive"
        }
        return timedOut ? "geminiLive" : nil
    }
}

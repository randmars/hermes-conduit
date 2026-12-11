//
//  WatchHostDefaultStart.swift
//  Conduit and the Conduit Watch app
//
//  Cold-start gate for the host's Local Live default on the Watch: an
//  unconfigured Watch must not open the microphone until the iPhone's
//  phone context arrives (or a short wait ends), so start-on-open does not
//  race Gemini in before `defaultLocalLive` is applied.
//

import Foundation

/// When a Watch call may start relative to the iPhone's host-default context.
enum WatchHostDefaultStart {
    /// How long start-on-open / start waits for the iPhone's context on a
    /// first launch before falling back to Gemini (older phone or none).
    static let phoneContextWait: TimeInterval = 3

    /// Capture must wait: no user pick, no remembered host default, and the
    /// phone context (or the wait's end) has not settled yet.
    static func shouldWaitBeforeCapture(
        userChoseEngine: Bool,
        hostDefaultKnown: Bool,
        phoneContextSettled: Bool,
        waitExpired: Bool
    ) -> Bool {
        if userChoseEngine || hostDefaultKnown || phoneContextSettled || waitExpired {
            return false
        }
        return true
    }

    /// Any decoded phone context ends the wait. Missing `defaultLocalLive`
    /// means an older iPhone app, which keeps Gemini as before.
    static func phoneContextSettlesWait(contextPresent: Bool) -> Bool {
        contextPresent
    }

    /// Engine raw value once the host says whether Local Live is the default.
    static func engineRawValue(defaultsToLocalLive: Bool) -> String {
        defaultsToLocalLive ? "localLive" : "geminiLive"
    }
}

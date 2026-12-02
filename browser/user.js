// Resist Fingerprinting & WebRTC IP leak block
user_pref("privacy.resistFingerprinting", true);
user_pref("privacy.resistFingerprinting.letterboxing", true);
user_pref("media.peerconnection.enabled", false);
user_pref("media.navigator.enabled", false);

// Strict DNS-over-HTTPS (TRR Mode 3 = DoH only, no fallback)
user_pref("network.trr.mode", 3);
user_pref("network.trr.uri", "https://dns.quad9.net/dns-query");

// Isolated container tabs & first-party isolation
user_pref("privacy.userContext.enabled", true);
user_pref("privacy.userContext.ui.enabled", true);
user_pref("privacy.firstparty.isolate", true);

// Zero telemetry / speculative preconnects
user_pref("network.dns.disablePrefetch", true);
user_pref("network.prefetch-next", false);
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("toolkit.telemetry.enabled", false);

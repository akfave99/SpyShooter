# SpyShooter desktop (development)

The release candidate is Developer ID signed but not notarized. Gatekeeper can report it as unnotarized. A local Homebrew test installation has been exercised; the public GitHub download cannot be tested until the release is published. Notification delivery and privileged Little Snitch collection still need an interactive check on the target Mac. This build targets Apple Silicon and macOS 26 or later.

Closing the window leaves SpyShooter running in the menu bar. Reopen the app
from Finder or choose **Open SpyShooter** from its menu to restore the window.
Choose **Quit SpyShooter** from that menu to stop the app and its live capture;
the unsaved live summary is cleared when the app quits.

## Explain what's happening

Choose **Live Wireshark traffic** or **Saved Wireshark capture** at the top of the window and click **Explain what's happening**. Live mode reviews the previous hour using the current session's retained packet metadata. Saved mode uses the last analyzed capture, or asks you to select one, and reviews the capture's observed time range plus five minutes at each end. The saved-file reader examines at most the first 100,000 frames and reports its SHA-256 fingerprint. A file that changes during or after analysis is marked provisional.

The button requests Little Snitch's `log-traffic` CSV for the selected period; macOS may ask for administrator authorization, and Little Snitch's **Allow access via Terminal** setting must be enabled. **Skip Little Snitch** still produces an explanation using available Wireshark and Micro Snitch evidence. Micro Snitch is read from `~/Library/Logs/Micro Snitch.log`, scanning at most the last 8 MiB. Timestamp formats that cannot be understood are counted and excluded; timestamps without an offset are interpreted in the Mac's local time zone and can be ambiguous around clock changes. Micro Snitch activity is not attributed to a process by this report.

The report keeps sources separate. Little Snitch supplies interval-start times, process and responsible-app names, destinations, ports, protocols, and counts. For outgoing TCP/UDP rows only, the report compares the remote IP, remote port, transport, and a packet timestamp within **±5 minutes** of the Little Snitch interval start. This is a possible association, not a unique connection or causal attribution. Nearby Micro Snitch activation events are also time associations. Little Snitch's denied count does not mean a matching captured packet is the denied attempt. The report names a process from packet metadata only when TShark actually supplies it; PIDs can be reused and an associated helper may not be the responsible app.

Process fields are discovered from the installed TShark before use, so unsupported fields do not break collection. Compatible Apple pktap/pcapng captures can include process metadata; ordinary captures may not. Live capture continues to use the default network interface and does **not** enable privileged pktap capture automatically. The recent live packet buffer retains at most 100,000 records; older records may be omitted. The report shows source availability, capture diagnostics, truncation and timestamp limitations. No packet payloads, Little Snitch CSV, or explanation are persisted by this feature.

Method references: [Little Snitch traffic fields](https://developer.obdev.at/resources/documentation/littlesnitch7/admin-command-line), [Micro Snitch activity logging](https://www.obdev.at/products/microsnitch/index.html), and [Wireshark frame fields](https://www.wireshark.org/docs/dfref/f/frame.html).

## Evidence sources

- **SpyShooter:** The findings table reads up to 500 anomalies from the chosen database. Refresh and filter are read-only.
- **Little Snitch:** “Live” asks macOS for administrator authorization to run the vendor's `log-traffic` command for the previous hour. Little Snitch's **Settings > Security > Allow access via Terminal** must be enabled; this setting gives powerful access and should be enabled only while needed. The data is passed to the helper through memory. A CSV exported by the same command can also be selected.
- **Wireshark:** Once the app's integrity is trusted, SpyShooter automatically starts TShark on the current default-route interface. It retries a failed start and checks for interface changes every 30 seconds. The summary reports observed frame counts, source/destination IP pairs, protocol labels, frame bytes, UTC timestamps, and collection diagnostics. Pause and resume are available. SpyShooter does not save packet payloads or a capture file. Capture sees only traffic visible on that interface while the app is running; a VPN, permission problems, dropped packets, or another interface can limit visibility. Capture can be stopped by pausing or quitting the app.
- **Saved captures:** Use **Analyze saved capture** to select a pcap/pcapng/cap file. The app reports its SHA-256 fingerprint, UTC time range, frame counts, and protocol and IP-pair summaries from at most the first 100,000 frames. An optional field counts exact IP addresses or exact TShark protocol labels in that analyzed portion and reports the matching timestamp range. Labels are exact display labels: for example, a TLS-labeled frame is not counted as a TCP-labeled frame. Hostnames are not resolved. A match is an observation, not proof of intent or process ownership; an absent match cannot rule out traffic outside the file, its capture scope, or the analyzed portion. A file whose size, modification time, device, or inode changes during analysis is marked provisional.
- **Micro Snitch:** The explanation reads the activity log as described above. The separate older helper reads macOS unified diagnostic logs and does not claim to access the complete camera or microphone history.

Packet frames are not unique connections. Some captures provide process metadata, but ordinary captures may not, and network activity alone does not establish intent. Live packet addresses and ports are held only in app memory, not written to the SpyShooter database or correlation log. TShark itself requires access to the macOS capture devices; the app does not change those permissions. If capture fails, the status shows diagnostics and retries.

Little Snitch CSV correlations match interval-start timestamps and executable basenames to flagged process snapshots within a time window. Naive timestamps are interpreted in the Mac's local timezone; explicit offsets are honored. Evidence is an association, not proof of causation. Helpers normally use warning/alert findings from the previous 24 hours and append summaries to `logs/correlations.jsonl` when run.

## Encryption

**Activate encryption** creates a SQLCipher database, verifies its schema and typed per-table content hashes against a read snapshot, and marks it active for this version of the CLI, sampler, and helpers. It checks that both known SpyShooter launchd jobs are unloaded and that no process has the plaintext database or its WAL files open. Stop all older SpyShooter writers before starting: older versions do not honor the activation marker, and an independently started old writer can still write to the plaintext backup. The operation refuses to overwrite an existing destination and preserves the original plaintext database. If activation fails after creating the encrypted copy, the copy is left for review; it is not activated.

The user must explicitly approve activation in the app. The CLI equivalent is `spyshooter encrypt-activate`, which asks for confirmation. The random SQLCipher key is stored in macOS Keychain as `spyshooter.database`, with an atomic create-only operation. Keep your normal Keychain backups: a lost key makes the encrypted database unreadable. The database is encrypted; the retained original, snapshots, spreadsheets, logs and exported captures are not encrypted by this feature.

**Encrypt copy** offers a separate non-activating export; **Choose database** can open it. Do not delete the plaintext original until you have independently verified the migrated data and your backup.

## Notifications

With the bundled application running and macOS notification permission granted, new warning and alert records appended to `alerts.jsonl` generate grouped local notifications without a sound. Existing records at startup do not notify. Notifications stop when the app exits; a separately running sampler is needed to generate new findings.

## Development

From the project copy, run `uv sync --group desktop`, then `.venv/bin/python desktop/SpyShooter.py`. `tools/build_release.sh` stages the source, builds the app, signs embedded libraries and the bundle with the specified Developer ID, and creates a new archive. For local build testing, setting `SPYSHOOTER_SIGN_IDENTITY=-` creates an ad hoc signed app without the hardened runtime; that test build is not a Developer ID release. Review and update the cask checksum after rebuilding. The app does not start or reconfigure launchd automatically.

## First use and trust

If the existing Keychain integrity hash belongs to an older build, protected actions are disabled. **Review update trust** verifies the bundle signature, the Developer ID team, and the source manifest, then asks before replacing that Keychain hash. Do not approve if you do not trust the signed build. The Homebrew cask installs a `spyshooter` CLI; after migration and trust review, `spyshooter watch install` can configure the scheduler. The bundled scheduler uses the app's silent notifications, so the app must be running for those notifications to appear. It does not install or unload launchd jobs automatically.

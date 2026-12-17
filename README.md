# VisitLog

A small SwiftUI shop visit logger for iOS 17+. It uses SwiftData for local storage and a UUID-keyed local fake server to demonstrate retry-safe sync. There are no third-party libraries.

## Run

Install Xcode with an iOS Simulator runtime, then run:

```sh
./run.sh
```

To run tests in Xcode or from a terminal:

```sh
xcodebuild -project VisitLog.xcodeproj -scheme VisitLog -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## Use

- Tap **Log visit**, enter the required shop name, choose an outcome, and optionally add a note or photo.
- The app explicitly saves the visit to SwiftData on this phone before starting sync.
- Toggle the switch next to the sync banner to simulate offline mode. New visits remain pending; turning it off starts a retry.
- Pending and failed visits are also retried when the app starts. The list only displays visits from today.
- For this demo, **Shop closed** causes the fake server to fail the sync, while **Not interested** stays pending for follow-up.

## What is unfinished

The sync endpoint is a local in-memory stub, not a real service. Its records do not persist across app launches. The offline switch simulates reachability and does not monitor the device network. Photo bytes are stored in SwiftData, with no upload or image preview. Automated tests cover sync status, idempotent retries, and reopening a disk store, but could not be run in the current restricted environment if Simulator services are unavailable.

## Next steps

Connect a real authenticated backend with UUID-based upsert, upload photos, add network reachability monitoring, and verify the UI on supported iPhone sizes and accessibility settings.

## Prompt completeness review

The supplied prompt covers the main deliverables: screens, local-first persistence, status and retry behavior, tests, code review, run instructions, and an explanation. To make it fully actionable, specify the minimum iOS version, clarify whether the optional photo in the screenshot must work, define the intended behavior of the offline switch, identify supported device sizes, and state whether review findings should be fixed after approval. The implementation uses iOS 17+, includes optional photo selection, and treats the switch as a fake connectivity control.

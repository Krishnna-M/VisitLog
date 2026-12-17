

https://github.com/user-attachments/assets/5cf2721f-446e-48e4-a71c-ff0184b16e6c

# VisitLog

A small SwiftUI shop visit logger for iOS 17+. It uses SwiftData for local storage and a UUID-keyed local fake server to demonstrate retry-safe sync. There are no third-party libraries.

- What the app does: A field agent records shop visits and sees the visits logged today.
- How visits are saved: Each visit is stored on the phone first, so it remains there if the app closes or the network drops.
- How to run the app: Open the Xcode project, or use ./run.sh to build and launch it in the iOS Simulator.
- How to try offline mode: Turn on the offline switch, log a visit, then turn the switch off to let the app try syncing again.
- What the sync demo does: It uses a local fake server, not a real online service. “Shop closed” is set to fail sync, and “Not interested” stays pending.
- How to run tests: Use the provided Xcode test scheme or the test command in the README.
- What’s unfinished: The fake server isn’t a real backend, and photos are saved locally but aren’t uploaded.




https://github.com/user-attachments/assets/090d3aeb-2a65-4ddc-8cdf-6e645578a56e





import PhotosUI
import SwiftData
import SwiftUI

private enum AppScreen { case today, log }

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Visit.createdAt, order: .reverse) private var visits: [Visit]
    @State private var syncService: VisitSyncService?
    @State private var isOffline = false
    @State private var screen: AppScreen = .today
    @State private var showSaveError = false
    private let blue = Color(red: 0.12, green: 0.29, blue: 0.88)
    private var todaysVisits: [Visit] { visits.filter { Calendar.current.isDateInToday($0.createdAt) } }
    private var waitingCount: Int { todaysVisits.filter { $0.syncStatus != VisitSyncStatus.synced.rawValue }.count }

    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.97, blue: 0.98).ignoresSafeArea()
            if screen == .today { todayScreen } else { LogVisitView(onCancel: { screen = .today }, onSave: saveVisit) }
        }
        .task {
            if syncService == nil { syncService = VisitSyncService(context: context) }
            await syncService?.syncAll()
        }
        .onChange(of: isOffline) { oldValue, newValue in
            syncService?.isOffline = newValue
            if oldValue == true && newValue == false { Task { await syncService?.syncAll() } }
        }
        .alert("Could not save visit", isPresented: $showSaveError) {
            Button("OK", role: .cancel) { }
        } message: { Text("The visit could not be saved on this phone. Please try again.") }
    }

    private var todayScreen: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Today’s visits").font(.system(size: 34, weight: .bold)).foregroundStyle(Color(red: 0.09, green: 0.12, blue: 0.16))
            HStack(spacing: 12) {
                Text(isOffline ? "Offline · \(waitingCount) visits waiting to sync" : waitingCount == 0 ? "Online" : "\(waitingCount) visits waiting to sync")
                    .font(.system(size: 15, weight: .medium)).foregroundStyle(Color(red: 0.48, green: 0.25, blue: 0.07))
                Spacer(minLength: 2)
                Toggle("Simulate offline", isOn: $isOffline)
                    .labelsHidden().tint(blue).scaleEffect(0.85)
            }
            .padding(14).background(Color(red: 1, green: 0.95, blue: 0.78), in: RoundedRectangle(cornerRadius: 14))
            if todaysVisits.isEmpty {
                ContentUnavailableView("No visits yet", systemImage: "storefront", description: Text("Log your first shop visit for today."))
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(todaysVisits) { visit in VisitRow(visit: visit) }
                    }
                }
            }
            Spacer(minLength: 0)
            Button { screen = .log } label: {
                Label("Log visit", systemImage: "plus").font(.system(size: 20, weight: .bold)).frame(maxWidth: .infinity).frame(height: 72)
                    .foregroundStyle(.white).background(blue, in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 18)
    }

    private func saveVisit(shopName: String, outcome: String, note: String, photoData: Data?) {
        do {
            try syncService?.save(Visit(shopName: shopName, outcome: outcome, note: note, photoData: photoData))
            screen = .today
            Task { await syncService?.syncAll() }
        } catch { showSaveError = true }
    }
}

private struct VisitRow: View {
    let visit: Visit
    private var color: Color {
        switch visit.syncStatus {
        case VisitSyncStatus.synced.rawValue: Color(red: 0.85, green: 0.91, blue: 1)
        case VisitSyncStatus.failed.rawValue: Color(red: 1, green: 0.87, blue: 0.87)
        default: Color(red: 1, green: 0.95, blue: 0.78)
        }
    }
    private var statusTitle: String {
        switch visit.syncStatus {
        case VisitSyncStatus.synced.rawValue: "Synced"
        case VisitSyncStatus.failed.rawValue: "Failed to sync"
        default: "Pending"
        }
    }
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 5) {
                Text(visit.shopName).font(.system(size: 18, weight: .bold)).foregroundStyle(Color(red: 0.09, green: 0.12, blue: 0.16)).lineLimit(1)
                Text("\(visit.outcome) · \(visit.createdAt.formatted(date: .omitted, time: .shortened))").font(.system(size: 15)).foregroundStyle(.secondary).lineLimit(1)
                if !visit.note.isEmpty { Text(visit.note).font(.footnote).foregroundStyle(.secondary).lineLimit(2) }
            }
            Spacer(minLength: 4)
            Text(statusTitle).font(.system(size: 13, weight: .semibold)).foregroundStyle(visit.syncStatus == VisitSyncStatus.failed.rawValue ? .red : .primary)
                .padding(.horizontal, 12).padding(.vertical, 8).background(color, in: Capsule()).fixedSize()
        }
        .padding(18).background(.white, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct LogVisitView: View {
    let onCancel: () -> Void
    let onSave: (String, String, String, Data?) -> Void
    @State private var shopName = ""
    @State private var outcome = VisitOutcome.orderPlaced.rawValue
    @State private var note = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    private let blue = Color(red: 0.12, green: 0.29, blue: 0.88)
    private var canSave: Bool { !shopName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !outcome.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onCancel) { Label("Back", systemImage: "arrow.left").font(.system(size: 17)) }.padding(.bottom, 28)
            Text("Log a visit").font(.system(size: 34, weight: .bold)).foregroundStyle(Color(red: 0.09, green: 0.12, blue: 0.16)).padding(.bottom, 20)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    fieldLabel("Shop name")
                    TextField("Enter shop name", text: $shopName)
                        .padding(14)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.8), lineWidth: 1)
                        }
                    fieldLabel("Outcome")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                        ForEach(VisitOutcome.allCases) { option in
                            Button { outcome = option.rawValue } label: {
                                Text(option.rawValue).font(.system(size: 15, weight: .medium)).frame(maxWidth: .infinity).frame(height: 54)
                                    .foregroundStyle(outcome == option.rawValue ? .white : Color.primary)
                                    .background(outcome == option.rawValue ? blue : .white, in: RoundedRectangle(cornerRadius: 13))
                                    .overlay(RoundedRectangle(cornerRadius: 13).stroke(outcome == option.rawValue ? blue : .gray.opacity(0.8), lineWidth: 1))
                            }.buttonStyle(.plain)
                        }
                    }
                    fieldLabel("Note")
                    TextField("What happened?", text: $note, axis: .vertical).lineLimit(4...6).padding(14).background(.white, in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(.gray.opacity(0.8), lineWidth: 1))
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack { Spacer(); Text(photoData == nil ? "Add shop photo (optional)" : "Photo added · tap to change"); Spacer() }
                            .font(.system(size: 15)).padding(18).overlay(RoundedRectangle(cornerRadius: 13).stroke(style: StrokeStyle(lineWidth: 1, dash: [5])).foregroundStyle(.secondary))
                    }.foregroundStyle(.primary).onChange(of: selectedPhoto) { _, item in
                        Task { photoData = try? await item?.loadTransferable(type: Data.self) }
                    }
                }
            }
            Button { onSave(shopName.trimmingCharacters(in: .whitespacesAndNewlines), outcome, note, photoData) } label: {
                Text("Save visit").font(.system(size: 20, weight: .bold)).frame(maxWidth: .infinity).frame(height: 72).foregroundStyle(.white).background(blue, in: RoundedRectangle(cornerRadius: 16))
            }.disabled(!canSave).opacity(canSave ? 1 : 0.55).padding(.top, 12)
            Text("Saved on this phone first, synced when online").font(.system(size: 14)).foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(.top, 12)
        }.padding(.horizontal, 20).padding(.top, 26).padding(.bottom, 16)
    }

    private func fieldLabel(_ title: String) -> some View { Text(title).font(.system(size: 16, weight: .semibold)).padding(.bottom, -12) }
}

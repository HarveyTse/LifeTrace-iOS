import SwiftData
import SwiftUI

struct RecordEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [AppSettings]

    let entry: RecordEntry?

    @State private var title = ""
    @State private var note = ""
    @State private var occurredAt = Date()
    @State private var isShowingDeleteConfirmation = false

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(entry: RecordEntry? = nil) {
        self.entry = entry
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("记录")
                            .font(AppTypography.detailFieldLabel)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 16)
                        TextField("记录了什么", text: $title)
                            .font(AppTypography.detailTitleInput)
                            .multilineTextAlignment(.trailing)
                            .padding(.trailing, 6)
                    }
                    .frame(minHeight: 36)

                    HStack {
                        Text("时间")
                            .font(AppTypography.detailFieldLabel)
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 16)
                        DatePicker("", selection: $occurredAt)
                            .environment(\.locale, AppLocale.preferred)
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .frame(minHeight: 36)
                }

                Section("写点什么") {
                    TextField("写点什么", text: $note, axis: .vertical)
                        .font(AppTypography.detailBodyInput)
                        .lineLimit(10...16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if shouldShowLocation, let entry {
                    Section("位置") {
                        if let locationName = entry.locationName, !locationName.isEmpty {
                            Text(locationName)
                        } else {
                            Text("当前位置附近")
                        }

                        if let latitude = entry.latitude, let longitude = entry.longitude {
                            Text("\(latitude, specifier: "%.5f"), \(longitude, specifier: "%.5f")")
                                .font(AppTypography.detailCoordinate)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if entry != nil {
                    Section {
                        Button(role: .destructive) {
                            AppHaptics.soft(intensity: AppTuning.openSurfaceHapticIntensity)
                            isShowingDeleteConfirmation = true
                        } label: {
                            HStack {
                                Spacer()
                                Text("删除记录")
                                    .font(AppTypography.detailDeleteAction)
                                    .foregroundStyle(.red)
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowInsets(EdgeInsets(top: 7, leading: 16, bottom: 7, trailing: 16))
                }
            }
            .listSectionSpacing(12)
            .scrollContentBackground(.hidden)
            .contentMargins(.top, 6, for: .scrollContent)
            .navigationTitle("记录详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text("取消")
                            .topBarCancelActionStyle()
                    }
                    .buttonStyle(.plain)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        save()
                    } label: {
                        Text("保存")
                            .topBarConfirmActionStyle()
                    }
                    .buttonStyle(.plain)
                    .disabled(!canSave)
                }
            }
            .onAppear {
                configureInitialState()
            }
            .background(Color.clear)
            .alert("确认删除记录？", isPresented: $isShowingDeleteConfirmation) {
                Button("取消", role: .cancel) {}
                Button("删除", role: .destructive) {
                    deleteEntry()
                }
            }
        }
    }

    private var shouldShowLocation: Bool {
        settings.first?.recordsLocationEnabled == true &&
            (entry?.locationName != nil || entry?.latitude != nil || entry?.longitude != nil)
    }

    private func configureInitialState() {
        guard title.isEmpty, note.isEmpty else { return }

        if let entry {
            title = entry.title
            note = entry.note
            occurredAt = entry.occurredAt
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        if let entry {
            entry.title = cleanTitle
            entry.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            entry.occurredAt = occurredAt
            entry.updatedAt = .now
        } else {
            let entry = RecordEntry(
                title: cleanTitle,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                occurredAt: occurredAt
            )
            modelContext.insert(entry)
        }
        dismiss()
    }

    private func deleteEntry() {
        guard let entry else { return }
        modelContext.delete(entry)
        dismiss()
    }
}

import SwiftUI
import SwiftData

struct TripEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date().addingTimeInterval(3 * 86400)
    @State private var hasEndDate: Bool = true
    @State private var notes: String = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("旅行名称（如：西安四日游）", text: $name)
                }
                
                Section("日期") {
                    DatePicker("开始日期", selection: $startDate, displayedComponents: .date)
                    Toggle("设置结束日期", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker("结束日期", selection: $endDate, in: startDate..., displayedComponents: .date)
                    }
                }
                
                Section("备注") {
                    TextField("总体笔记", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("添加旅行")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { save() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let trip = Trip(
            name: name,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil
        )
        if !notes.isEmpty {
            trip.notes = notes
        }
        modelContext.insert(trip)
        try? modelContext.save()
        ToastManager.shared.show("已创建旅行：\(name)", variant: .success)
        dismiss()
    }
}

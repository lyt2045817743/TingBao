import SwiftUI
import SwiftData

struct TimelineView: View {
    @Environment(\.dismiss) private var dismiss
    let trip: Trip
    
    private var groupedExperiences: [(Date, [Experience])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: trip.experiences) { exp in
            calendar.startOfDay(for: exp.occurredAt)
        }
        return grouped.sorted { $0.key > $1.key }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                if trip.experiences.isEmpty {
                    TBEmptyState(
                        icon: "calendar.day.timeline.left",
                        title: "还没有见闻",
                        message: "记录第一次见闻，开始你的旅行时间线"
                    )
                } else {
                    LazyVStack(alignment: .leading, spacing: TBSpacing.md) {
                        ForEach(groupedExperiences, id: \.0) { date, experiences in
                            timelineDaySection(date: date, experiences: experiences)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("时间线")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
    
    private func timelineDaySection(date: Date, experiences: [Experience]) -> some View {
        VStack(alignment: .leading, spacing: TBSpacing.xs) {
            HStack {
                Text(date.formatted(date: .complete, time: .omitted))
                    .font(TBFont.bodyEmphasized)
                    .foregroundStyle(.tbPrimary)
                Spacer()
                Text("\(experiences.count) 个")
                    .font(TBFont.caption)
                    .foregroundStyle(.secondary)
            }
            
            ForEach(experiences) { exp in
                NavigationLink(destination: ExperienceDetailView(experience: exp)) {
                    timelineCard(exp)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private func timelineCard(_ experience: Experience) -> some View {
        HStack(alignment: .top, spacing: TBSpacing.sm) {
            VStack {
                Circle()
                    .fill(Color(hex: ExperienceType(rawValue: experience.type)?.color ?? "#999999"))
                    .frame(width: 12, height: 12)
                Rectangle()
                    .fill(Color.tbSubtle.opacity(0.3))
                    .frame(width: 2)
            }
            .frame(width: 12)
            
            TBCard {
                VStack(alignment: .leading, spacing: TBSpacing.xs) {
                    HStack {
                        if let type = ExperienceType(rawValue: experience.type) {
                            Image(systemName: type.iconName)
                                .foregroundStyle(Color(hex: type.color))
                        }
                        Text(experience.title)
                            .font(TBFont.bodyEmphasized)
                        Spacer()
                        Text(experience.occurredAt.formatted(date: .omitted, time: .shortened))
                            .font(TBFont.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let intro = experience.aiIntroduction, !intro.isEmpty {
                        Text(intro)
                            .font(TBFont.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    } else if let notes = experience.userNotes, !notes.isEmpty {
                        Text(notes)
                            .font(TBFont.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(3)
                    }
                }
            }
        }
    }
}

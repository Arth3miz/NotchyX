import Foundation
import EventKit

struct CalendarAgendaItem: Identifiable {
    let id: String; let title: String; let timeLabel: String; let startDate: Date
}

@MainActor
final class CalendarService {
    static let shared = CalendarService()
    private let store = EKEventStore()
    var authorizationStatus: EKAuthorizationStatus { EKEventStore.authorizationStatus(for: .event) }

    func requestAccess() async -> Bool {
        (try? await store.requestFullAccessToEvents()) ?? false
    }

    func fetchTodayAgenda() -> [CalendarAgendaItem] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        guard let end = cal.date(byAdding: .day, value: 1, to: start) else { return [] }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: nil))
            .filter { !$0.isAllDay }
            .sorted { $0.startDate < $1.startDate }
            .map { CalendarAgendaItem(id: $0.eventIdentifier, title: $0.title.isEmpty ? "Event" : $0.title, timeLabel: formatter.string(from: $0.startDate), startDate: $0.startDate) }
    }
}

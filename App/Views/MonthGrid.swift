import BikramSambat
import CalendarFeature
import SwiftUI

struct MonthGrid: View {
  let model: CalendarModel

  var body: some View {
    let language = model.settings.language
    let weeks = model.weeks

    Grid(horizontalSpacing: 2, verticalSpacing: 2) {
      GridRow {
        ForEach(model.weekdays, id: \.self) { weekday in
          Text(language.shortWeekdayName(weekday))
            .font(.caption.weight(.medium))
            .foregroundStyle(weekday == .saturday ? Color.red : Color.secondary)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
        }
      }
      ForEach(weeks.indices, id: \.self) { row in
        GridRow {
          ForEach(0..<7, id: \.self) { column in
            if let day = weeks[row][column] {
              DayCell(
                day: day,
                language: language,
                isToday: day == model.today,
                showsGregorianDay: model.settings.showsGregorianDays
              )
            } else {
              Color.clear.frame(height: DayCell.height)
            }
          }
        }
      }
    }
  }
}

private struct DayCell: View {
  static let height: CGFloat = 36

  let day: BSDate
  let language: DateLanguage
  let isToday: Bool
  let showsGregorianDay: Bool

  var body: some View {
    VStack(spacing: 0) {
      Text(language.number(day.day))
        .font(.system(size: 15, weight: isToday ? .bold : .regular))
        .foregroundStyle(dayColor)
      if showsGregorianDay {
        Text(String(day.gregorian.day))
          .font(.system(size: 9))
          .foregroundStyle(isToday ? Color.white.opacity(0.85) : Color.secondary)
      }
    }
    .frame(maxWidth: .infinity)
    .frame(height: Self.height)
    .background {
      if isToday {
        RoundedRectangle(cornerRadius: 8).fill(Color.accentColor)
      }
    }
    .accessibilityElement()
    .accessibilityLabel(accessibilityText)
    .accessibilityAddTraits(isToday ? .isSelected : [])
  }

  private var dayColor: Color {
    if isToday { return .white }
    // Saturday is the weekly holiday in Nepal.
    return day.weekday == .saturday ? .red : .primary
  }

  private var accessibilityText: String {
    DateTemplate("dddd, D MMMM YYYY").string(from: day, language: language)
  }
}

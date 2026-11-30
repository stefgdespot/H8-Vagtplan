import SwiftUI

struct AvailableShiftsView: View {
    @State private var viewModel: AvailableShiftsViewModel
    
    init(userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        _viewModel = State(initialValue: AvailableShiftsViewModel(userStore: userStore, shiftService: shiftService))
    }
    
    var body: some View {
        List {
            switch viewModel.loadingState {
            case .loading:
                ProgressView("Henter vagter...")
                    .frame(maxWidth: .infinity, alignment: .center)
            case .failed(let message):
                ContentUnavailableView(
                    "Fejl",
                    systemImage: "exclamationmark.triangle",
                    description: Text(message)
                )
            case .loaded:
                // Vis kun vagter der ikke er slut
                let upcomingShifts = viewModel.shifts.filter { $0.endsAt > .now }
                
                if upcomingShifts.isEmpty {
                    ContentUnavailableView(
                        "Ingen ledige vagter",
                        systemImage: "calendar",
                        description: Text("Der er ingen ledige vagter endnu.")
                    )
                } else {
                    // Grupper vagterne pr dag
                    let days = Dictionary(grouping: upcomingShifts) { shift in
                        Calendar.current.startOfDay(for: shift.startsAt)
                    }
                    
                    // Vis dagene i rækkefølge
                    ForEach(days.keys.sorted(), id: \.self) { day in
                        Section(day.formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(Locale(identifier: "da_DK")))) {
                            ForEach(days[day] ?? []) { shift in
                                HStack {
                                    Text("\(shift.startsAt.formatted(date: .omitted, time: .shortened)) - \(shift.endsAt.formatted(date: .omitted, time: .shortened))")
                                    
                                    Spacer()
                                    
                                    Button("Tag vagt") {
                                        
                                    }
                                    .buttonStyle(.plain)
                                    .font(.headline)
                                    .foregroundStyle(.main)
                                }
                            }
                        }
                    }
                }
            }
        }
        .refreshable {
            await viewModel.refresh()
        }
        .task {
            await viewModel.fetchAvailableShifts()
        }
        .navigationTitle("Ledige vagter")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview("Success") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        AvailableShiftsView(userStore: userStore, shiftService: MockShiftService())
    }
}

#Preview("Error") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        AvailableShiftsView(userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))
    }
}

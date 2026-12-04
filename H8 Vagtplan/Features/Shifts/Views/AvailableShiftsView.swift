import SwiftUI

struct AvailableShiftsView: View {
    @State private var viewModel: AvailableShiftsViewModel
    
    private let shiftStore: ShiftStore
    
    init(userStore: UserStore, shiftStore: ShiftStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        _viewModel = State(initialValue: AvailableShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: shiftService))
        self.shiftStore = shiftStore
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
                let upcomingShifts = shiftStore.availableShifts.filter { $0.endsAt > .now }
                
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
                                    
                                    if viewModel.isLoadingShiftId == shift.id {
                                        ProgressView()
                                    } else {
                                        Button("Tag vagt") {
                                            viewModel.alert = .confirmTakeShift(shift)
                                        }
                                        .buttonStyle(.plain)
                                        .font(.headline)
                                        .foregroundStyle(.main)
                                        .disabled(viewModel.isLoadingShiftId != nil)
                                    }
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
        .alert(item: $viewModel.alert) { alert in
            switch alert {
            case .error(let message):
                return Alert(title: Text("Fejl"), message: Text(message))
            case .confirmTakeShift(let shift):
                let day = shift.startsAt.formatted(.dateTime.weekday(.wide).day().month(.wide).year().locale(Locale(identifier: "da_DK")))
                let time = "\(shift.startsAt.formatted(date: .omitted, time: .shortened)) - \(shift.endsAt.formatted(date: .omitted, time: .shortened))"

                return Alert(
                    title: Text("Tag vagt?"),
                    message: Text("\(day), \(time)"),
                    primaryButton: .default(Text("Tag vagt")) {
                        Task {
                            await viewModel.takeShift(shift: shift)
                        }
                    },
                    secondaryButton: .cancel(Text("Annuller"))
                )
            }
        }
    }
}

#Preview("Success") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        AvailableShiftsView(userStore: userStore, shiftStore: ShiftStore(), shiftService: MockShiftService())
    }
}

#Preview("Error") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        AvailableShiftsView(userStore: userStore, shiftStore: ShiftStore(), shiftService: MockShiftService(error: FirestoreError.unknown))
    }
}

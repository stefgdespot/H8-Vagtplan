import SwiftUI

struct MyShiftsView: View {
    @State private var viewModel: MyShiftsViewModel
    
    init(userStore: UserStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        _viewModel = State(initialValue: MyShiftsViewModel(userStore: userStore, shiftService: shiftService))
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
                        "Ingen vagter",
                        systemImage: "calendar",
                        description: Text("Du har ingen vagter endnu.")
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
                                    
                                    if viewModel.isLoading {
                                        ProgressView()
                                    } else {
                                        Button("Meld afbud") {
                                            viewModel.alert = .confirmCallOff(shift.id)
                                        }
                                        .buttonStyle(.plain)
                                        .foregroundStyle(.red)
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
            await viewModel.fetchEmployeeShifts()
        }
        .navigationTitle("Mine vagter")
        .navigationBarTitleDisplayMode(.large)
        .alert(item: $viewModel.alert) { alert in
            switch alert {
            case .error(let message):
                Alert(title: Text("Fejl"), message: Text(message))
            case .confirmCallOff(let shiftId):
                Alert(
                    title: Text("Mel afbud?"),
                    message: Text("Vagten bliver ledig, så en anden kan tage den"),
                    primaryButton: .destructive(Text("Meld afbud")) {
                        Task {
                            await viewModel.callOffShift(shiftId: shiftId)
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
        MyShiftsView(userStore: userStore, shiftService: MockShiftService())
    }
}

#Preview("Error") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        MyShiftsView(userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))
    }
}

import SwiftUI

struct MyShiftsView: View {
    @State private var viewModel: MyShiftsViewModel
    
    private let shiftStore: ShiftStore
    
    init(userStore: UserStore, shiftStore: ShiftStore, shiftService: ShiftServiceProtocol = ShiftService()) {
        _viewModel = State(initialValue: MyShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: shiftService))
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
                if shiftStore.myShifts.isEmpty {
                    ContentUnavailableView(
                        "Ingen vagter",
                        systemImage: "calendar",
                        description: Text("Du har ingen vagter endnu.")
                    )
                } else {
                    // Grupper vagterne pr dag
                    let days = Dictionary(grouping: shiftStore.myShifts) { shift in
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
                                        Button("Meld afbud") {
                                            viewModel.alert = .confirmCallOff(shift)
                                        }
                                        .buttonStyle(.plain)
                                        .foregroundStyle(.red)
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
            await viewModel.fetchEmployeeShifts()
        }
        .navigationTitle("Mine vagter")
        .navigationBarTitleDisplayMode(.large)
        .alert(item: $viewModel.alert) { alert in
            switch alert {
            case .error(let message):
                Alert(title: Text("Fejl"), message: Text(message))
            case .confirmCallOff(let shift):
                Alert(
                    title: Text("Mel afbud?"),
                    message: Text("Vagten bliver ledig, så en anden kan tage den"),
                    primaryButton: .destructive(Text("Meld afbud")) {
                        Task {
                            await viewModel.callOffShift(shift: shift)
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
        MyShiftsView(userStore: userStore, shiftStore: ShiftStore(), shiftService: MockShiftService())
    }
}

#Preview("Error") {
    let userStore = UserStore(userService: MockUserService())
    userStore.currentUser = .mockEmployeeUser
    
    return NavigationStack {
        MyShiftsView(userStore: userStore, shiftStore: ShiftStore(), shiftService: MockShiftService(error: FirestoreError.unknown))
    }
}

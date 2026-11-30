import SwiftUI

struct DutyScheduleRow: View {
    @Environment(EmployeeStore.self) private var employeeStore
    
    let shift: Shift
    
    var body: some View {
        NavigationLink(value: DutyScheduleRoute.editShift(shift)) {
            HStack {
                Text("\(shift.startsAt.formatted(date: .omitted, time: .shortened)) - \(shift.endsAt.formatted(date: .omitted, time: .shortened))")
                 
                Spacer()
                
                switch shift.status {
                case .assigned:
                    employeeName(shift: shift)
                        .foregroundStyle(.gray)
                case .available:
                    if shift.calledOffBy != nil {
                        employeeName(shift: shift)
                            .foregroundStyle(.red)
                    } else {
                        Text("Ledig")
                            .foregroundStyle(.green)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func employeeName(shift: Shift) -> some View {
        switch employeeStore.loadingState {
        case .loading:
            ProgressView()
        case .failed(let message):
            Text(message)
        case .loaded:
            if let calledOffBy = shift.calledOffBy {
                let name = employeeStore.employees.first { $0.id == calledOffBy }?.name ?? "Ingen medarbejder"
                Text("Afbud - \(name)")
            } else {
                let name = employeeStore.employees.first { $0.id == shift.employeeId }?.name ?? "Ingen medarbejder"
                Text(name)
            }
        }
    }
}

#Preview {
    let employeeStore = EmployeeStore(employeeService: MockEmployeeService())
    employeeStore.loadingState = .loaded
    employeeStore.employees = [.mockEmployeeUser]
    
    return DutyScheduleRow(shift: .mockShift)
        .environment(employeeStore)
}

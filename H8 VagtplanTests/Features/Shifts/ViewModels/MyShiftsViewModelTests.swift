import Testing
import Foundation
@testable import H8_Vagtplan

@MainActor
struct MyShiftsViewModelTests {
    /// Unit test for at medarbejderens vagter hentes når det lykkes.
    @Test("fetchEmployeeShifts succeeds")
    func fetchEmployeeShiftsSucceeds() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.count == 5)
        #expect(vm.hasLoaded)
    }
}

import Testing
import Foundation
@testable import H8_Vagtplan

@MainActor
struct AvailableShiftsViewModelTests {
    /// Unit test for at ledige vagter hentes når det lykkes.
    @Test("fetchAvailableShifts succeeds")
    func fetchAvailableShiftsSucceeds() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let shiftStore = ShiftStore()
        let vm = AvailableShiftsViewModel(shiftStore: shiftStore, userStore: userStore, shiftService: MockShiftService())

        await vm.fetchAvailableShifts()

        #expect(shiftStore.availableShifts.count == 3)
        #expect(vm.hasLoaded)
    }
}

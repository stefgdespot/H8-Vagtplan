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
    
    /// Unit test for at vagterne ikke hentes når det fejler.
    @Test("fetchEmployeeShifts fails")
    func fetchEmployeeShiftsFails() async {
        let userStore = UserStore(userService: MockUserService())
        userStore.currentUser = .mockEmployeeUser

        let vm = MyShiftsViewModel(userStore: userStore, shiftService: MockShiftService(error: FirestoreError.unknown))

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
    
    /// Unit test for at vagterne ikke hentes når brugeren ikke er logget ind.
    @Test("fetchEmployeeShifts fails when user is not logged in")
    func fetchEmployeeShiftsFailsWhenUserIsNotLoggedIn() async {
        let vm = MyShiftsViewModel(userStore: UserStore(userService: MockUserService()), shiftService: MockShiftService())

        await vm.fetchEmployeeShifts()

        #expect(vm.shifts.isEmpty)
        #expect(!vm.hasLoaded)
    }
}

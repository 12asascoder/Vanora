#if DEBUG
import SwiftUI

// TEMPORARY screenshot harness — delete after verifying.
struct ZZDebugIndoorDemo: View {
    @State private var model = MyGardenViewModel(plants: GardenPlant.samples)

    var body: some View {
        MyGardenView(model: model)
    }
}
#endif

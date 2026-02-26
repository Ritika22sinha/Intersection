import SwiftUI

struct InsightsRootView: View {
    var body: some View {
        NavigationStack {
            InsightsOverviewView()
                .navigationTitle("Insights")
        }
    }
}

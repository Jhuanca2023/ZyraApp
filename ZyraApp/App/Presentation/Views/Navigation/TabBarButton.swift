import SwiftUI

enum TabBarIconType {
    case wallet
    case chart
    case bell
    case settings
}

struct TabBarButton: View {
    let iconType: TabBarIconType
    let index: Int
    @Binding var selectedTab: Int
    
    var body: some View {
        Button {
            selectedTab = index
        } label: {
            Group {
                switch iconType {
                case .wallet:
                    WalletIcon()
                case .chart:
                    ChartIcon()
                case .bell:
                    BellIcon()
                case .settings:
                    SettingsIcon()
                }
            }
            .opacity(selectedTab == index ? 1.0 : 0.6)
            .padding(15)
        }
    }
}

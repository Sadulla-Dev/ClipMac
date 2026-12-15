import Defaults
import SwiftUI

struct HeaderView: View {
  @State private var appState = AppState.shared

  let controller: SlideoutController
  @FocusState.Binding var searchFocused: Bool

  var previewPlacement: SlideoutPlacement {
    return controller.placement
  }

  var body: some View {
    HStack(alignment: .top, spacing: 0) {
      HStack(alignment: .center, spacing: 0) {
        ListHeaderView(
          searchFocused: $searchFocused,
          searchQuery: $appState.history.searchQuery
        )
        .padding(.horizontal, Popup.horizontalPadding)

        HeaderIconsView()
        .padding(.trailing, Popup.horizontalPadding)
      }
      .opacity(appState.searchVisible ? 1 : 0)
      .accessibilityHidden(!appState.searchVisible)
      .layoutPriority(1)
    }
    .padding(.top, Popup.verticalPadding)
    .padding(.horizontal, 10)
    .animation(.default.speed(3), value: appState.navigator.leadSelection)
    .background(.clear)
    .frame(maxHeight: !appState.searchVisible ? 0 : nil, alignment: .top)
    .readHeight(appState, into: \.popup.headerHeight)
  }
}

struct HeaderIconsView: View {
  @State private var appState = AppState.shared
  @State private var confirmClear = false
  @State private var resetTask: Task<Void, Never>?

  var body: some View {
    HStack(spacing: 10) {
      ToolbarButton {
        if confirmClear {
          resetTask?.cancel()
          confirmClear = false
          withAnimation {
            appState.history.clear()
          }
        } else {
          confirmClear = true
          resetTask?.cancel()
          resetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled { confirmClear = false }
          }
        }
      } label: {
        HStack(spacing: 4) {
          Image(systemName: confirmClear ? "trash.fill" : "trash")
          if confirmClear {
            Text("Tasdiqlash")
              .font(.caption)
          }
        }
        .foregroundStyle(confirmClear ? Color.red : Color.secondary)
      }
      .help(confirmClear ? "Yana bir marta bosing: hammasi o'chadi" : "Hammasini tozalash")

      ToolbarButton {
        appState.openPreferences()
      } label: {
        Image(systemName: "gearshape")
          .foregroundStyle(Color.secondary)
      }
      .help("Sozlamalar")

      ToolbarButton {
        appState.quit()
      } label: {
        Image(systemName: "power")
          .foregroundStyle(Color.secondary)
      }
      .help("ClipMac'dan chiqish")
    }
    .font(.system(size: Popup.fontSize))
  }
}

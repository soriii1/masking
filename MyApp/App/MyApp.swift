import SwiftUI
import SwiftData

@main struct MyApp: App {
    var body: some Scene {
        MenuBarExtra("마스킹", systemImage: "note.text") {
            WriteView()
                .environment(\.locale, Locale(identifier: "ko_KR"))  // "12월 16일 수요일" 형식
        }
        .menuBarExtraStyle(.window)
        // 앱 전체에 SwiftData 저장소를 연결. RN에서 최상단에 Provider 감싸는 것과 같아.
        .modelContainer(for: Entry.self)
    }
}

import SwiftUI
import SwiftData
import AppKit

@main struct MyApp: App {
    /// 저장소를 하나만 만들어서 팝오버와 메인 창이 같이 써.
    /// 각자 .modelContainer(for:)를 부르면 저장소가 두 개 생겨서, 한쪽에서 쓴 줄이 다른 쪽에 바로 안 보일 수 있어.
    /// RN에서 store를 하나 만들어 Provider 여러 곳에 같은 걸 넘기는 것과 같아.
    let container: ModelContainer

    init() {
        Typo.registerBundledFonts()  // 화면 그리기 전에 글꼴부터 등록
        do {
            container = try ModelContainer(for: Entry.self)
        } catch {
            fatalError("저장소를 열 수 없어: \(error)")
        }
    }

    var body: some Scene {
        MenuBarExtra("마스킹", systemImage: "note.text") {
            WriteView()
                .environment(\.locale, Locale(identifier: "ko_KR"))  // "12월 16일 수요일" 형식
        }
        .menuBarExtraStyle(.window)
        .modelContainer(container)

        // 메인 창(캘린더). Window는 창 하나짜리 Scene이고, id로 열어.
        Window("마스킹", id: AppWindow.main) {
            CalendarView()
                .environment(\.locale, Locale(identifier: "ko_KR"))
        }
        .windowStyle(.hiddenTitleBar)                 // 제목 막대는 CalendarView가 직접 그려
        .windowBackgroundDragBehavior(.enabled)       // 빈 곳 잡고 창 옮기기
        .defaultSize(width: 880, height: 560)
        .windowResizability(.contentMinSize)
        .defaultLaunchBehavior(.suppressed)           // 앱 켤 때 자동으로 안 뜨고, 열 때만
        .modelContainer(container)
    }
}

enum AppWindow {
    static let main = "main"

    /// 메인 창 열고 앞으로 가져오기. 메뉴바 앱이라 activate를 안 하면 창이 뒤에 숨어.
    static func openMain(_ openWindow: OpenWindowAction) {
        openWindow(id: main)
        NSApplication.shared.activate()
    }
}

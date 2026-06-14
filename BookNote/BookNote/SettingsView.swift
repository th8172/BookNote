import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject private var auth: AuthManager

    @AppStorage("notificationsEnabled") private var enabled = false
    @AppStorage("reminderHour") private var hour = 21
    @AppStorage("reminderMinute") private var minute = 0

    @State private var showPermissionAlert = false
    @State private var showLogoutAlert = false

    /// @AppStorage(시/분) ↔ DatePicker(Date) 브리지.
    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = hour
                comps.minute = minute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { newDate in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                hour = comps.hour ?? 21
                minute = comps.minute ?? 0
                if enabled { NotificationManager.shared.scheduleDaily(hour: hour, minute: minute) }
            }
        )
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("계정")) {
                    HStack {
                        Text("이름"); Spacer()
                        Text(auth.currentUser?.name ?? "-").foregroundColor(AppColor.textSecondary)
                    }
                    HStack {
                        Text("이메일"); Spacer()
                        Text(auth.currentUser?.email ?? "-").foregroundColor(AppColor.textSecondary)
                    }
                    Button {
                        showLogoutAlert = true
                    } label: {
                        Text("로그아웃").foregroundColor(.red)
                    }
                    .alert(isPresented: $showLogoutAlert) {
                        Alert(
                            title: Text("로그아웃"),
                            message: Text("로그아웃할까요? 기록은 이 계정으로 다시 로그인하면 그대로 남아 있어요."),
                            primaryButton: .destructive(Text("로그아웃")) { auth.logOut() },
                            secondaryButton: .cancel(Text("취소"))
                        )
                    }
                }

                Section(
                    header: Text("일일 독서 알림"),
                    footer: Text("매일 지정한 시간에 독서를 잊지 않도록 알려드려요.")
                ) {
                    Toggle("알림 받기", isOn: Binding(
                        get: { enabled },
                        set: { newValue in handleToggle(newValue) }
                    ))

                    if enabled {
                        DatePicker("알림 시간", selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                }

                Section(header: Text("정보")) {
                    HStack {
                        Text("앱 이름"); Spacer()
                        Text("BookNote").foregroundColor(AppColor.textSecondary)
                    }
                    HStack {
                        Text("버전"); Spacer()
                        Text("1.0").foregroundColor(AppColor.textSecondary)
                    }
                    HStack {
                        Text("개발"); Spacer()
                        Text("안태환").foregroundColor(AppColor.textSecondary)
                    }
                }
            }
            .navigationBarTitle("설정", displayMode: .inline)
            .navigationBarItems(leading: Button(action: dismiss) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("뒤로")
                }
            })
            .alert(isPresented: $showPermissionAlert) {
                Alert(
                    title: Text("알림 권한 필요"),
                    message: Text("설정 앱에서 BookNote의 알림을 허용해주세요."),
                    dismissButton: .default(Text("확인"))
                )
            }
        }
    }

    private func dismiss() {
        presentationMode.wrappedValue.dismiss()
    }

    private func handleToggle(_ newValue: Bool) {
        if newValue {
            NotificationManager.shared.requestAuthorization { granted in
                if granted {
                    enabled = true
                    NotificationManager.shared.scheduleDaily(hour: hour, minute: minute)
                } else {
                    enabled = false
                    showPermissionAlert = true
                }
            }
        } else {
            enabled = false
            NotificationManager.shared.cancel()
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(AuthManager(context: PersistenceController.preview.container.viewContext))
    }
}

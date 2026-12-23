import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var store: StoreManager
    @State private var showResetConfirm = false
    @State private var showSampleConfirm = false

    private var isRussian: Bool { app.lang == .ru }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        if app.isPro {
                            Text(app.t(.proActiveTitle)).font(.system(size: 19, weight: .bold))
                            Text(app.t(.proActiveSub)).font(.system(size: 13)).foregroundStyle(.secondary)
                        } else {
                            Text(app.t(.proTitle)).font(.system(size: 19, weight: .bold))
                            Text(app.t(.proSub)).font(.system(size: 13)).foregroundStyle(.secondary)
                            HStack(alignment: .lastTextBaseline, spacing: 4) {
                                Text(store.product?.displayPrice ?? "$4.99")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundStyle(Theme.gold)
                                Text(app.lang == .ru ? "однократно" : "one-time")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                            }
                            Button {
                                Task { await store.purchase() }
                            } label: {
                                if store.isPurchasing {
                                    ProgressView()
                                } else {
                                    Text(app.t(.buyPro))
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.wine)
                            .disabled(store.isPurchasing)

                            Button {
                                Task { await store.restore() }
                            } label: {
                                if store.isPurchasing {
                                    ProgressView()
                                } else {
                                    Text(app.t(.restore))
                                }
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.secondary)
                            .disabled(store.isPurchasing)

                            if let error = store.lastError {
                                Text(error)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.red)
                                    .multilineTextAlignment(.center)
                            } else if let status = store.statusMessage {
                                Text(status)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 8)
                }

                Section(app.t(.langGroup)) {
                    Picker(app.t(.langLabel), selection: $app.lang) {
                        Text("RU").tag(Lang.ru)
                        Text("EN").tag(Lang.en)
                    }
                    .pickerStyle(.segmented)
                }

                Section(isRussian ? "Цветовая схема" : "Color scheme") {
                    ForEach(FamilyPalette.allCases) { scheme in
                        Button {
                            app.palette = scheme
                        } label: {
                            HStack {
                                Circle()
                                    .fill(scheme.wine)
                                    .frame(width: 22, height: 22)
                                Text(scheme.label(app.lang))
                                    .foregroundStyle(.primary)
                                Spacer()
                                if app.palette == scheme {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(scheme.wine)
                                }
                            }
                        }
                    }
                }

                if !app.isPro {
                    Section(app.t(.freeGroup)) {
                        Text(app.t(.freeInfo1)).font(.system(size: 14)).foregroundStyle(.secondary)
                        Text(app.t(.freeInfo2)).font(.system(size: 14)).foregroundStyle(.secondary)
                    }
                }

                Section {
                    Button {
                        if app.peopleCount > 1 || !(app.root.people.first?.name.isEmpty ?? true) {
                            showSampleConfirm = true
                        } else {
                            app.loadSampleFamily()
                        }
                    } label: {
                        Text(isRussian ? "Загрузить пример семьи" : "Load sample family")
                            .frame(maxWidth: .infinity)
                    }
                } footer: {
                    Text(isRussian
                         ? "Готовое вымышленное древо из 7 человек, чтобы сразу посмотреть все возможности. Доступно всем, бесплатно."
                         : "A ready-made fictional 7-person tree so you can try every feature right away. Available to everyone, free.")
                }

                Section {
                    Link(destination: URL(string: "https://arestilabs.com/privacy")!) {
                        Label(isRussian ? "Конфиденциальность" : "Privacy Policy", systemImage: "hand.raised")
                    }
                    Link(destination: URL(string: "https://arestilabs.com/terms")!) {
                        Label(isRussian ? "Условия использования" : "Terms of Use", systemImage: "doc.text")
                    }
                }

                Section {
                    CrossPromoSection(accent: Theme.wine, textColor: .primary, cardFill: Color(.secondarySystemBackground))
                }

                Section {
                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        Text(isRussian ? "Очистить все данные" : "Clear all data")
                            .frame(maxWidth: .infinity)
                    }
                } footer: {
                    Text(isRussian
                         ? "Удалит всё древо и всех людей. Покупка PRO останется."
                         : "Removes the whole tree and every person. Your PRO purchase stays.")
                }
            }
            .navigationTitle(app.t(.settingsTitle))
            .alert(isRussian ? "Заменить древо примером?" : "Replace tree with the sample?", isPresented: $showSampleConfirm) {
                Button(isRussian ? "Отмена" : "Cancel", role: .cancel) {}
                Button(isRussian ? "Заменить" : "Replace", role: .destructive) {
                    app.loadSampleFamily()
                }
            } message: {
                Text(isRussian
                     ? "Текущее древо будет заменено."
                     : "Your current tree will be replaced.")
            }
            .alert(isRussian ? "Очистить все данные?" : "Clear all data?", isPresented: $showResetConfirm) {
                Button(isRussian ? "Отмена" : "Cancel", role: .cancel) {}
                Button(isRussian ? "Очистить" : "Clear", role: .destructive) {
                    app.resetAllData()
                }
            } message: {
                Text(isRussian
                     ? "Это действие нельзя отменить."
                     : "This can't be undone.")
            }
        }
    }
}

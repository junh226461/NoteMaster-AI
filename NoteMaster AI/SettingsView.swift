
import SwiftUI

struct SettingsView: View {

    private var appVersion: String {

        Bundle.main.object(
            forInfoDictionaryKey:
                "CFBundleShortVersionString"
        ) as? String ?? "1.0"
    }

    var body: some View {

        List {

            // MARK: - 앱 소개

            Section {

                VStack(spacing: 12) {

                    Image(
                        systemName: "book.closed.fill"
                    )
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
                    .frame(width: 80, height: 80)
                    .background(Color.indigo)
                    .clipShape(
                        RoundedRectangle(
                            cornerRadius: 22
                        )
                    )

                    Text("NoteMaster AI")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("AI 기반 스마트 학습 도우미")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }

            // MARK: - 앱 정보

            Section("앱 정보") {

                HStack {

                    Label(
                        "앱 버전",
                        systemImage: "info.circle"
                    )

                    Spacer()

                    Text(appVersion)
                        .foregroundStyle(.secondary)
                }

                HStack {

                    Label(
                        "AI 분석",
                        systemImage: "sparkles"
                    )

                    Spacer()

                    Text("Google Gemini")
                        .foregroundStyle(.secondary)
                }

                HStack {

                    Label(
                        "데이터 저장",
                        systemImage: "internaldrive"
                    )

                    Spacer()

                    Text("기기 내부")
                        .foregroundStyle(.secondary)
                }
            }

            // MARK: - 도움말

            Section("도움말") {

                NavigationLink {

                    ScrollView {

                        VStack(
                            alignment: .leading,
                            spacing: 20
                        ) {

                            Text("NoteMaster AI 사용 방법")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text(
                                "1. 필기 스캔 메뉴에서 사진을 촬영하거나 선택합니다."
                            )

                            Text(
                                "2. 텍스트 인식하기 버튼으로 필기 내용을 추출합니다."
                            )

                            Text(
                                "3. 잘못 인식된 글자를 직접 수정합니다."
                            )

                            Text(
                                "4. Gemini AI 분석하기 버튼으로 학습 자료를 생성합니다."
                            )

                            Text(
                                "5. 학습 자료를 저장하고 보관함에서 다시 확인합니다."
                            )
                        }
                        .padding()
                    }
                    .navigationTitle("사용 방법")
                    .navigationBarTitleDisplayMode(.inline)

                } label: {

                    Label(
                        "앱 사용 방법",
                        systemImage: "questionmark.circle"
                    )
                }

                NavigationLink {

                    ScrollView {

                        VStack(
                            alignment: .leading,
                            spacing: 18
                        ) {

                            Text("데이터 및 개인정보 안내")
                                .font(.title2)
                                .fontWeight(.bold)

                            Text(
                                "필기 사진의 텍스트 인식은 Apple Vision을 이용하여 기기에서 처리합니다."
                            )

                            Text(
                                "AI 분석을 요청하면 인식된 필기 텍스트가 서버를 통해 Google Gemini API로 전송됩니다."
                            )

                            Text(
                                "저장한 학습 자료는 SwiftData를 이용하여 기기 내부에 저장됩니다."
                            )

                            Text(
                                "AI 분석을 요청할 때 개인정보나 민감한 정보가 포함되지 않도록 주의해주세요."
                            )

                            Text(
                                "AI가 생성한 학습 자료에는 오류가 포함될 수 있으므로 원본 필기와 함께 확인해주세요."
                            )
                        }
                        .padding()
                    }
                    .navigationTitle("데이터 안내")
                    .navigationBarTitleDisplayMode(.inline)

                } label: {

                    Label(
                        "데이터 및 개인정보 안내",
                        systemImage: "hand.raised.fill"
                    )
                }
            }

            Section {

                Text("NoteMaster AI")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .listRowBackground(Color.clear)
        }
        .listStyle(.insetGrouped)
        .navigationTitle("설정")
    }
}


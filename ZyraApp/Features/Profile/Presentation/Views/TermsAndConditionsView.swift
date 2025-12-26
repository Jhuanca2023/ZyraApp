import SwiftUI
import UIKit

struct TermsAndConditionsView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        return version ?? "-"
    }

    private var buildNumber: String {
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return build ?? "-"
    }

    private var systemVersion: String {
        UIDevice.current.systemVersion
    }

    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    BackButton(action: {
                        dismiss()
                    })

                    Spacer()

                    Text("Información")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)

                    Spacer()

                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Términos y condiciones")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)

                            Text("Al usar esta aplicación aceptas los términos y condiciones. Este texto es un placeholder y puede ser reemplazado por tu contenido legal oficial.")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Versión de la app")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.black)

                            HStack {
                                Text("Versión")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(appVersion)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.black)
                            }

                            HStack {
                                Text("Build")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(buildNumber)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.black)
                            }

                            HStack {
                                Text("iOS")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                                Spacer()
                                Text(systemVersion)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.black)
                            }
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        TermsAndConditionsView()
    }
}

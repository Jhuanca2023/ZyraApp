import SwiftUI

struct TextFieldView: View {
    var title: String? = nil
    let placeholder: String
    var icon: String? = nil
    @Binding var text: String
    var error: String? = nil
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil
    var autocapitalization: TextInputAutocapitalization = .sentences
    var hasError: Bool { error != nil && !error!.isEmpty }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xsmall) {
            if let title = title, !title.isEmpty {
                Text(title)
                    .font(.caption)
                    .foregroundColor(hasError ? .error : .secondary)
            }
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .textFieldStyle(ZyraTextFieldStyle(hasError: hasError))
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .textContentType(textContentType)
                    .textInputAutocapitalization(autocapitalization)
                    .textFieldStyle(ZyraTextFieldStyle(hasError: hasError))
            }
            
            if let error = error, !error.isEmpty {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.error)
                    .transition(.opacity)
            }
        }
    }
}

struct ZyraTextFieldStyle: TextFieldStyle {
    var hasError: Bool = false
    
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(Spacing.medium)
            .background(
                RoundedRectangle(cornerRadius: Borders.radiusSmall)
                    .stroke(hasError ? Color.error : Color.gray.opacity(0.3), lineWidth: 1)
            )
            .background(Color(.systemBackground))
            .cornerRadius(Borders.radiusSmall)
    }
}


struct TextFieldView_Previews: PreviewProvider {
    @State static var text1 = ""
    @State static var text2 = "Texto de prueba"
    @State static var password = ""
    
    static var previews: some View {
        VStack(spacing: Spacing.medium) {
            TextFieldView(
                title: "Correo electrónico",
                placeholder: "Ingresa tu correo",
                text: $text1,
                error: "Campo requerido",
                keyboardType: .emailAddress,
                textContentType: .emailAddress
            )
            
            TextFieldView(
                title: "Contraseña",
                placeholder: "Ingresa tu contraseña",
                text: $password,
                isSecure: true,
                textContentType: .password
            )
            
            TextFieldView(
                title: "Nombre completo",
                placeholder: "Ingresa tu nombre completo",
                text: $text2
            )
        }
        .padding()
        .background(Color.zyraBackground)
    }
}

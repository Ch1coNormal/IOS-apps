import SwiftUI
import HolaCore

struct ContentView: View {
    @State private var greeting = Greeting()

    var body: some View {
        VStack(spacing: 24) {
            Text("Hola iOS")
                .font(.largeTitle.bold())

            Text(greeting.message)
                .font(.title2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("greetingLabel")

            TextField("Escribe tu nombre", text: $greeting.name)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .accessibilityIdentifier("nameField")
        }
        .padding(32)
    }
}

#Preview {
    ContentView()
}

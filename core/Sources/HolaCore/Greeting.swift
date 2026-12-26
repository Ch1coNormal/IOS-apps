import Foundation

/// Lógica de la app, independiente de SwiftUI/UIKit.
/// Este paquete se compila y se prueba igual en Windows (SwiftPM) y en iOS (Xcode).
public struct Greeting: Equatable, Sendable {
    public var name: String

    public init(name: String = "") {
        self.name = name
    }

    /// Texto que se muestra en pantalla.
    public var message: String {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            return "¡Hola, mundo!"
        }
        return "¡Hola, \(cleanName)!"
    }
}

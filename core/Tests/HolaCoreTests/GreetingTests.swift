import Testing
@testable import HolaCore

@Suite("Greeting")
struct GreetingTests {
    @Test("Sin nombre devuelve el saludo por defecto")
    func defaultGreeting() {
        #expect(Greeting().message == "¡Hola, mundo!")
    }

    @Test("Solo espacios se trata como nombre vacío")
    func whitespaceOnlyName() {
        #expect(Greeting(name: "   \n\t").message == "¡Hola, mundo!")
    }

    @Test("Recorta espacios y muestra el nombre")
    func trimsWhitespace() {
        #expect(Greeting(name: "  Ana ").message == "¡Hola, Ana!")
    }
}

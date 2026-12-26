# HolaIOS — desarrollar y probar una app iOS desde Windows

Proyecto de ejemplo para desarrollar Swift en Windows y compilar/probar la app iOS en un runner macOS de GitHub Actions (gratis en repositorios públicos).

## Estructura

```
core/                      Paquete SwiftPM con la lógica (se compila y prueba en Windows)
  Sources/HolaCore/        Greeting.swift
  Tests/HolaCoreTests/     Tests con Swift Testing
ios/                       App SwiftUI (el .xcodeproj se genera con XcodeGen)
  project.yml              Definición del proyecto Xcode
  HolaIOS/                 HolaIOSApp.swift, ContentView.swift
  HolaIOSUITests/          UI test que escribe en el TextField y comprueba el saludo
.github/workflows/
  ios.yml                  CI: UI tests en simulador + captura + IPA sin firmar
  testflight.yml           Plantilla opcional para subir a TestFlight (cuenta de pago)
```

## En Windows (sin VM)

```powershell
cd D:\SwiftProjects\HolaIOS\core
..\scripts\swift.cmd test          # compila y ejecuta los tests de la lógica (Swift 6.4.4)
code ..                            # VS Code con la extensión Swift
```

`scripts\swift.cmd` carga el entorno de Visual Studio Build Tools (`vcvars64.bat`, necesario para `link.exe`) y el `SDKROOT` del toolchain antes de llamar a `swift`. Se puede ejecutar cualquier subcomando: `..\scripts\swift.cmd build`, `..\scripts\swift.cmd run`, etc. Requiere Visual Studio Build Tools instalado en `D:\VSBuildTools2022` (MSVC + Windows 11 SDK 22621).

La UI SwiftUI y el simulador no se pueden compilar en Windows; eso lo hace el CI.

## En GitHub Actions

Al hacer push a `main` (o lanzarlo a mano desde la pestaña Actions):

1. Instala XcodeGen y genera `ios/HolaIOS.xcodeproj` a partir de `project.yml`.
2. Elige el simulador de iPhone más reciente disponible en el runner (`macos-26`, arm64).
3. Ejecuta `xcodebuild test` con el UI test.
4. Instala la app en el simulador y guarda una captura de pantalla.
5. En paralelo, compila para iPhone sin firmar y empaqueta `HolaIOS-unsigned.ipa`.

Artefactos de cada ejecución: `simulador-ios` (captura, `.xcresult`, `.app`) y `HolaIOS-unsigned-ipa`.

## ¿Cómo se prueba en un iPhone real?

El runner de GitHub está en la nube: **no está en tu WiFi** y no puede instalar directamente en tu iPhone. La app llega al iPhone de una de estas formas:

| Vía | Coste | Cómo llega al iPhone | Caducidad |
| --- | --- | --- | --- |
| **TestFlight** (recomendado) | Apple Developer Program: 99 €/año | El CI sube el build a App Store Connect; instalas/actualizas desde la app TestFlight por WiFi o datos | 90 días por build |
| **Ad-hoc OTA** | Apple Developer Program: 99 €/año | El CI firma un `.ipa` ad-hoc (con el UDID de tu iPhone registrado) y lo publicas en un enlace HTTPS con `manifest.plist` (Firebase App Distribution, Diawi, tu propio hosting) | 1 año (el perfil) |
| **Cuenta gratuita (Apple ID normal)** | 0 € | Descargas `HolaIOS-unsigned.ipa` del CI y lo firmas/instalas desde Windows con **AltStore (AltServer) o Sideloadly**; una vez emparejado por USB, la instalación/renovación puede ir por WiFi | 7 días |
| **Simulador en CI** | 0 € | No es tu iPhone, pero valida la UI con tests y capturas en cada push | — |

### TestFlight paso a paso

1. Alta en Apple Developer Program y crea la app en App Store Connect con un bundle ID propio (cambia `com.example.holaios` en `ios/project.yml`, `ios.yml` y `testflight.yml`).
2. Crea una clave de API en App Store Connect (*Usuarios y acceso → Integraciones → Claves de App Store Connect*) con rol *App Manager* y descarga el `.p8`.
3. Añade secretos al repositorio (*Settings → Secrets and variables → Actions*):
   - `APPSTORE_API_KEY`: el `.p8` en base64 (`certutil -encode AuthKey_XXXXXXXXXX.p8 key.b64` y pega el contenido sin las líneas `-----BEGIN/END-----`).
   - `APPSTORE_KEY_ID`: los 10 caracteres del nombre del archivo.
   - `APPSTORE_ISSUER_ID`: el Issuer ID que aparece arriba en la página de claves.
   - `APPLE_TEAM_ID`: tu Team ID.
4. Lanza el workflow *TestFlight (opcional)* desde Actions. Cuando el build aparezca en TestFlight, instálalo en tu iPhone (WiFi o datos). La primera vez tendrás que aceptar una invitación de tester interno.

### Cuenta gratuita con AltStore / Sideloadly (0 €)

1. Lanza el workflow *iOS CI* y descarga el artefacto `HolaIOS-unsigned-ipa`.
2. En Windows instala [AltServer](https://altstore.io/) o [Sideloadly](https://sideloadly.io/) y conecta el iPhone por USB una vez para emparejarlo.
3. Instala el `.ipa` con tu Apple ID gratuito. Después, AltStore puede renovar la app por WiFi mientras AltServer esté abierto en el PC.
4. Límites de la cuenta gratuita: la app caduca a los 7 días, máximo 3 apps a la vez y sin entitlements especiales (notificaciones push, HealthKit, etc.).

### Ad-hoc OTA

Con el UDID del iPhone registrado en el portal de desarrolladores, el `.ipa` firmado ad-hoc se instala desde Safari abriendo un enlace HTTPS a un `manifest.plist`. Servicios como Firebase App Distribution o Diawi automatizan el alojamiento y el registro de dispositivos.

## Notas

- El bundle ID `com.example.holaios` es solo para simulador/sideload; cámbialo antes de publicar.
- El destino de compilación usa Swift 6 (`SWIFT_VERSION: 6.0`) y requiere iOS 17+.

# FutStats (Tus Goles)

App personal para registrar partidos de fútbol amateur y estadísticas.

## Requisitos previos

- Flutter **stable** instalado y configurado (`flutter doctor`).
- Android Studio o Xcode para emuladores/simuladores.
- Cuenta de Firebase.

## Configuración de Firebase (paso a paso)

1. Crear un proyecto en Firebase Console.
2. En **Authentication** ➜ **Métodos de inicio de sesión**, habilitar **Anónimo**.
3. En **Firestore Database**, crear una base de datos en modo producción o prueba.
4. Crear una app **Android** en Firebase con el package name:
   - `com.tute.futstats`
5. Descargar `google-services.json` y colocarlo en:
   - `android/app/google-services.json`
6. Crear una app **iOS** en Firebase con el bundle id:
   - `com.tute.futstats`
7. Descargar `GoogleService-Info.plist` y colocarlo en:
   - `ios/Runner/GoogleService-Info.plist`

> Nota: Para iOS vas a necesitar abrir el proyecto con Xcode y ejecutar `pod install` dentro de `ios/`.

## Reglas de seguridad de Firestore

Copiá estas reglas en Firebase Console (también están en `firestore.rules`):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /matches/{matchId} {
      allow read: if request.auth != null
        && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null
        && request.resource.data.userId == request.auth.uid;
      allow update, delete: if request.auth != null
        && resource.data.userId == request.auth.uid;
    }
  }
}
```

## Ejecutar la app

### Android (emulador o dispositivo)

```bash
flutter pub get
flutter run
```

### iOS (simulador)

```bash
flutter pub get
cd ios
pod install
cd ..
flutter run
```

## Modelo de datos (Firestore)

Colección: `matches`

Campos:
- `userId` (string)
- `createdAt` (timestamp)
- `date` (timestamp)
- `type` (string: **F5**, **F7**, **F8**, **F11**)
- `teamA` (string)
- `teamB` (string)
- `goalsA` (int)
- `goalsB` (int)
- `myGoals` (int)
- `myAssists` (int)

## Ícono de la app

No se incluyen archivos binarios en el repo. Para generar íconos locales:

1. Agregá la dependencia de desarrollo (opcional) en `pubspec.yaml`:
   ```yaml
   dev_dependencies:
     flutter_launcher_icons: ^0.13.1
   ```
2. Configurá `flutter_launcher_icons` en el mismo `pubspec.yaml`:
   ```yaml
   flutter_launcher_icons:
     android: true
     ios: true
     image_path: assets/icon.png
   ```
3. Colocá tu imagen en `assets/icon.png` (recomendado 1024x1024).
4. Ejecutá:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

Esto generará los íconos nativos en Android/iOS sin subir binarios al repo.

## Arquitectura simple

- `lib/models`: modelos tipados.
- `lib/services`: autenticación y acceso a Firestore.
- `lib/screens`: pantallas.
- `lib/utils`: constantes y cálculos de estadísticas.
- `lib/widgets`: componentes reutilizables.

## Notas

- La app usa **autenticación anónima** automáticamente al abrir.
- Todos los datos están asociados al `userId` del usuario actual.
- UI en español y con Material 3.

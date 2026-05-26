# AttendancePro

Aplicación iOS para la **gestión de asistencia** pensada para docentes. Permite
manejar varios grupos, sus estudiantes y el registro diario de asistencia, además
de generar reportes en PDF. Construida con **SwiftUI** y **Core Data**.

## Características

- 🔐 **Login multi-docente** con contraseñas hasheadas (SHA256) y sesión persistente.
- 👥 **Grupos y estudiantes**: alta, edición y archivado; código único por estudiante dentro del grupo.
- 📅 **Registro de asistencia** diario con estados (presente, ausente, tarde, justificado).
- 📊 **Reportes** con estadísticas de asistencia y exportación a **PDF**.
- 📷 Foto de perfil del estudiante (cámara o galería).
- 🌎 **Localización** en español, inglés y portugués (idioma base: español).
- 🧪 Cuenta **demo** con datos sembrados (5 grupos y 43 estudiantes).

## Requisitos

- Xcode 16 o superior (probado con Xcode 26.2)
- iOS 16.0+ (simulador o dispositivo)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) para generar el proyecto

## Cómo ejecutar

El proyecto Xcode se genera a partir de `project.yml` con XcodeGen:

```bash
# 1. Generar el proyecto
xcodegen generate

# 2. Compilar para el simulador
xcodebuild \
  -project AttendancePro.xcodeproj \
  -scheme AttendancePro \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  build

# 3. Ejecutar las pruebas
xcodebuild \
  -project AttendancePro.xcodeproj \
  -scheme AttendancePro \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  test
```

También puedes abrir `AttendancePro.xcodeproj` en Xcode y pulsar **Run** (⌘R).

## Cuenta demo

| Campo      | Valor                          |
|------------|--------------------------------|
| Email      | `christian@attendancepro.com`  |
| Contraseña | `demo123456`                   |

En la pantalla de login puedes tocar **"Use demo credentials"** para rellenarla.

## Estructura del proyecto

```
AttendancePro/
├── App/             # Punto de entrada (AttendanceProApp)
├── Models/          # Core Data: managers y entidades (Docente, Grupo, Estudiante, RegistroAsistencia)
├── Controllers/     # Lógica de listas (grupos, estudiantes, asistencia, reportes)
├── Services/        # Autenticación, datos demo, imágenes, PDF, localización
├── Utilities/       # Validaciones, constantes y extensiones
├── Views/           # Pantallas SwiftUI (Auth, Home, Groups, Students, Attendance, Reports, Profile, Settings)
└── Resources/       # Assets, modelo Core Data, Info.plist y localizaciones
AttendanceProTests/  # Pruebas unitarias
```

## Pruebas

La suite incluye pruebas de autenticación, validaciones, datos demo, Core Data y
el controlador de asistencia (33 pruebas).

## Licencia

Proyecto educativo. Uso interno / académico.

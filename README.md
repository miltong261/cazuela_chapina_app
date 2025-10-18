# 🫔 Cazuela Chapina - App Flutter

Aplicación móvil/desktpop desarrollada con **Flutter** para consumir la API REST de **Cazuela Chapina - API**.  
Incluye autenticación con **JWT**, manejo de usuarios, productos, combos, inventarios y ventas.

---

## 🚀 Tecnologías utilizadas

- **Flutter 3.35.6**
- **Dart 3.9.2**

---

## 📁 Estructura del proyecto

```
lib/
│
├── features/         # Funcionalidades principales (Bebidas, Tamales, Combos, Ventas, etc.)
├── helpers/          # Funciones auxiliares y enums
├── models/           # Modelos de datos
├── pages/            # Páginas principales (HomePage, LoginPage, etc.)
├── providers/        # Providers (AuthProvider, etc.)
├── services/         # Servicios para llamadas HTTP (ApiService)
├── widgets/          # Widgets reutilizables (Sidebar, Main, etc.)
└── main.dart         # Punto de entrada de la app
```

---

## ⚙️ Configuración inicial

### 1️⃣ Clonar el repositorio

```bash
git clone https://github.com/miltong261/cazuela_chapina_app.git
cd cazuela_chapina_app
```

---

### 2️⃣ Instalar dependencias

```bash
flutter pub get
```

---

### 3️⃣ Configuración de la API

En `lib/services/api_service.dart` puede configurar la base URL de la API:

```dart
static const baseUrl = 'http://localhost:xxxx/api';
```

---

## ▶️ Ejecución de la app

### 1️⃣ Ejecutar en desarrollo

```bash
flutter run -d windows
```

Esto detectará el dispositivo/emulador conectado y ejecutará la app.

---

## 🔑 Autenticación JWT

La app se integra con el backend usando JWT:

1. Iniciar sesión desde la página **LoginPage**.
2. El token se guarda en **SharedPreferences**.
3. El `AuthProvider` gestiona el estado del usuario y roles.
4. Propiedades disponibles:
   - `isAuthenticated` → true si el usuario está logueado
   - `role` → rol del usuario
   - `nombre` → nombre del usuario

Funciones del provider:
- `login(email, password)` → inicia sesión y carga los datos del usuario
- `logout()` → cierra sesión y borra token

---

## 🧩 Servicios y API

El `ApiService` maneja todas las llamadas HTTP:

- `login(email, password)`
- `logout()`
- `fetchMe()`
- `getList(endpoint)`
- `getItem(endpoint, id)`
- `postItem(endpoint, body)`
- `putItem(endpoint, id, body)`
- `deleteItem(endpoint, id)`

Todos los requests incluyen el token JWT en el header `Authorization`.

---

## 🧠 Detalles técnicos

- **Provider**: maneja autenticación y estado global
- **HTTP**: requests al backend con manejo de errores
- **SharedPreferences**: almacenamiento seguro de JWT
- **Material Design**: interfaz moderna y consistente
- **Estructura modular**: cada feature tiene su carpeta con página, modelo y servicio

---

## 🧩 Comandos útiles

| Comando | Descripción |
|---------|-------------|
| `flutter pub get` | Instalar dependencias |
| `flutter run` | Ejecutar en dispositivo/emulador |
| `flutter build apk` | Compilar para Android |
| `flutter build ios` | Compilar para iOS |
| `flutter build windows` | Compilar para Windows |
| `flutter build web` | Compilar para Web |
| `flutter analyze` | Analizar código |
| `flutter format .` | Formatear código |

---

## 📘 Entorno de desarrollo recomendado

- Visual Studio 2022 o VS Code  
- Flutter 3.35.6 (estable)  
- Dart 3  
- Dispositivo/emulador conectado para pruebas  
- Navegador moderno para Flutter Web  

### 🔗 Página oficial de Flutter
[https://flutter.dev](https://flutter.dev)

---

## 👨‍💻 Autor

**Milton Girón**  
Desarrollador Full Stack  
Prueba técnica: *Cazuela Chapina - App Flutter*


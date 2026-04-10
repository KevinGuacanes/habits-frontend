<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.11+-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-3.11+-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Backend-ASP.NET_Core-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" />
  <img src="https://img.shields.io/badge/Auth-JWT-000000?style=for-the-badge&logo=jsonwebtokens&logoColor=white" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" />
</p>

<h1 align="center">⚡ Habits Tracker</h1>

<p align="center">
  <strong>Una aplicación móvil profesional para el seguimiento de hábitos diarios y semanales.</strong><br>
  Construida con <em>Clean Architecture</em>, autenticación JWT, panel de administrador y tema claro/oscuro.
</p>

<p align="center">
  <a href="#-características">Características</a> •
  <a href="#-arquitectura">Arquitectura</a> •
  <a href="#-pantallas">Pantallas</a> •
  <a href="#-instalación">Instalación</a> •
  <a href="#-api-endpoints">API</a> •
  <a href="#-tecnologías">Tecnologías</a>
</p>

---

## ✨ Características

### 🔐 Autenticación y Seguridad
- **Login con JWT** — Autenticación segura con tokens Bearer
- **Registro de usuarios** — Con validación de campos y selección de género
- **Roles** — Sistema de roles `Admin` / `User` con rutas protegidas
- **Persistencia de sesión** — Token almacenado localmente con `SharedPreferences`
- **Bloqueo de cuentas** — Los administradores pueden deshabilitar usuarios
- **Cambio de contraseña** — Tanto para el usuario como desde el panel admin

### 📊 Panel de Administrador
- **Dashboard interactivo** — Total de usuarios, hábitos y usuarios bloqueados
- **🏆 Top 3 Usuarios** — Ranking con los usuarios que más hábitos tienen (🥇🥈🥉)
- **Gestión de usuarios** — Lista completa con deslizar para bloquear/desbloquear
- **Filtros de estado** — Ver todos, solo activos o solo bloqueados
- **Cambio de contraseñas** — El admin puede resetear contraseñas de cualquier usuario

### 📱 Gestión de Hábitos
- **Crear hábitos** — Diarios o semanales con descripción y fecha de inicio
- **Registro de cumplimiento** — Botón animado para marcar hábitos del día
- **Estadísticas** — Indicador circular de progreso con porcentaje de cumplimiento
- **Borrado lógico** — Los hábitos se desactivan, nunca se eliminan permanentemente
- **Paginación** — Navegación entre páginas con carga optimizada

### 🔍 Sistema de Filtros Avanzado
- **Por estado** — Activos / Inactivos / Todos
- **Por frecuencia** — Diario / Semanal
- **Por rango de fechas** — Selector de rango con DateRangePicker
- **Ordenamiento** — Por fecha (recientes/antiguos), porcentaje (mayor/menor), alfabético

### 👤 Perfil de Usuario
- **Visualización completa** — Nombre, apellido, username, rol, género
- **Cálculo de edad** — Edad calculada automáticamente desde la fecha de nacimiento
- **Edición de perfil** — Actualización de datos personales con diálogo modal
- **Cambio de contraseña** — Verificación de contraseña actual antes de cambiar

### 🎨 Diseño Premium
- **Tema Claro/Oscuro** — Toggle persistente con preferencia guardada
- **Tipografía Inter** — Fuente profesional via Google Fonts
- **Gradientes** — Indigo/Teal para elementos principales
- **Material 3** — Componentes modernos de Material Design
- **Animaciones fluidas** — Staggered fade+slide en todas las pantallas
- **Shimmer loading** — Efecto elegante durante la carga de datos
- **Micro-interacciones** — Botones con escala, chips animados, transiciones suaves

---

## 🏗️ Arquitectura

El proyecto sigue los principios de **Clean Architecture** con separación clara en capas:

```
lib/
├── config/                    # ⚙️ Configuración global
│   ├── env.dart               # Variables de entorno (.env)
│   └── theme.dart             # Temas claro/oscuro + gradientes
│
├── core/                      # 🧱 Núcleo compartido
│   ├── constants/
│   │   └── api_constants.dart # Endpoints del API
│   ├── errors/
│   │   └── exceptions.dart    # Excepciones personalizadas
│   ├── services/
│   │   └── token_service.dart # Gestión de JWT + preferencias
│   └── utils/
│       └── date_helpers.dart  # Utilidades de fechas
│
├── data/                      # 📡 Capa de datos
│   ├── datasources/
│   │   ├── auth_remote_datasource.dart
│   │   ├── habit_remote_datasource.dart
│   │   ├── admin_remote_datasource.dart
│   │   └── profile_remote_datasource.dart
│   ├── models/
│   │   ├── habit_model.dart
│   │   ├── stats_model.dart
│   │   └── paged_response_model.dart
│   └── repositories/
│       ├── auth_repository_impl.dart
│       └── habit_repository_impl.dart
│
├── domain/                    # 💎 Lógica de negocio
│   ├── entities/
│   │   ├── habit.dart
│   │   ├── habit_stats.dart
│   │   ├── paged_result.dart
│   │   └── user.dart          # Entidad con cálculo de edad
│   ├── repositories/
│   │   ├── auth_repository.dart
│   │   └── habit_repository.dart
│   └── usecases/
│       ├── login.dart
│       ├── register.dart
│       ├── get_habits.dart
│       ├── create_habit.dart
│       ├── delete_habit.dart
│       ├── check_habit.dart
│       └── get_habit_stats.dart
│
├── presentation/              # 🎨 Interfaz de usuario
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── habit_provider.dart
│   │   ├── admin_provider.dart
│   │   ├── profile_provider.dart
│   │   └── theme_provider.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── main_navigation.dart   # BottomNav según rol
│   │   ├── home_screen.dart       # Lista de hábitos + filtros
│   │   ├── create_habit_screen.dart
│   │   ├── habit_detail_screen.dart
│   │   ├── admin_dashboard_screen.dart
│   │   └── profile_screen.dart
│   └── widgets/
│       ├── habit_card.dart
│       ├── stats_indicator.dart
│       ├── check_button.dart
│       └── empty_state.dart
│
└── main.dart                  # 🚀 Punto de entrada + DI
```

### Flujo de Datos

```
UI (Screens) → Providers → Use Cases → Repositories → Data Sources → API
```

---

## 📱 Pantallas

| Pantalla | Descripción |
|----------|-------------|
| 🔑 **Login** | Inicio de sesión con animaciones staggered y validación |
| 📝 **Registro** | Formulario completo con chips de género y fecha de nacimiento |
| 🏠 **Home** | Lista de hábitos con filtros, paginación y acciones rápidas |
| ➕ **Crear Hábito** | Selección de frecuencia con gradientes y fecha de inicio |
| 📈 **Detalle** | Estadísticas circulares y botón de cumplimiento animado |
| 📊 **Dashboard Admin** | Top 3, cards de resumen y gestión de usuarios con swipe |
| 👤 **Perfil** | Info personal, edad calculada, cambio de contraseña y logout |

### Navegación por Rol

```
📱 Usuario Normal           📱 Administrador
┌─────────┬─────────┐      ┌───────────┬─────────┬─────────┐
│ Hábitos │ Perfil  │      │ Dashboard │ Hábitos │ Perfil  │
└─────────┴─────────┘      └───────────┴─────────┴─────────┘
```

---

## 🚀 Instalación

### Prerrequisitos

- Flutter SDK `^3.11.4`
- Dart SDK `^3.11.4`
- Backend [Habits-API](https://github.com/KevinGuacanes/habits-backend) corriendo

### Configuración

1. **Clonar el repositorio**
```bash
git clone https://github.com/KevinGuacanes/habits-frontend.git
cd habits-frontend
```

2. **Configurar variables de entorno**
```bash
# Crear archivo .env en la raíz del proyecto
echo "API_BASE_URL=http://TU_IP:5288" > .env
```

> ⚠️ **Android físico**: Usa la IP local de tu PC (ej: `192.168.0.106`).  
> 💻 **Emulador Android**: Usa `10.0.2.2` para acceder al localhost del PC.  
> 🍎 **iOS Simulator**: Usa `localhost` o `127.0.0.1`.

3. **Instalar dependencias**
```bash
flutter pub get
```

4. **Ejecutar la app**
```bash
flutter run
```

### Credenciales de Prueba

Primero, ejecuta el seed del administrador en el backend:
```
GET /api/Auth/seed-admin
```

| Rol | Usuario | Contraseña |
|-----|---------|------------|
| 🛡️ Admin | `admin` | `@dmin123` |
| 👤 User | *(crear desde registro)* | — |

---

## 🔌 API Endpoints

La app consume los siguientes endpoints del backend ASP.NET Core:

### Autenticación
| Método | Ruta | Descripción |
|--------|------|-------------|
| `POST` | `/api/Auth/login` | Iniciar sesión → JWT |
| `POST` | `/api/Auth/register` | Registrar usuario |
| `GET` | `/api/Auth/seed-admin` | Crear admin semilla |

### Hábitos *(requiere JWT)*
| Método | Ruta | Descripción |
|--------|------|-------------|
| `GET` | `/api/Habits` | Listar hábitos (paginado) |
| `POST` | `/api/Habits` | Crear hábito |
| `DELETE` | `/api/Habits/{id}` | Desactivar hábito |
| `POST` | `/api/Habits/{id}/check` | Marcar cumplimiento |
| `GET` | `/api/Habits/{id}/stats` | Estadísticas del hábito |

### Administrador *(requiere JWT + rol Admin)*
| Método | Ruta | Descripción |
|--------|------|-------------|
| `GET` | `/api/Admin/dashboard` | Dashboard con usuarios y stats |
| `PUT` | `/api/Admin/toggle-status/{id}` | Bloquear/desbloquear usuario |
| `PUT` | `/api/Admin/change-password/{id}` | Cambiar contraseña de usuario |

### Perfil *(requiere JWT)*
| Método | Ruta | Descripción |
|--------|------|-------------|
| `GET` | `/api/Profile` | Ver perfil propio |
| `PUT` | `/api/Profile/update-info` | Actualizar información |
| `PUT` | `/api/Profile/change-password` | Cambiar contraseña propia |

---

## 🛠️ Tecnologías

| Categoría | Tecnología | Uso |
|-----------|-----------|-----|
| **Framework** | Flutter 3.11+ | UI multiplataforma |
| **Estado** | Provider 6.1 | Gestión reactiva de estado |
| **HTTP** | http 1.2 | Cliente HTTP para API REST |
| **Auth** | JWT + SharedPreferences | Autenticación con persistencia |
| **Fuentes** | Google Fonts (Inter) | Tipografía profesional |
| **Gráficos** | percent_indicator 4.2 | Indicadores circulares de progreso |
| **UX** | Shimmer 3.0 | Efecto de carga elegante |
| **Config** | flutter_dotenv 5.2 | Variables de entorno |
| **Fechas** | intl 0.19 | Formateo e internacionalización |
| **Backend** | ASP.NET Core + SQLite | API REST con JWT y BCrypt |

---

## 📂 Estructura del Backend

```
Backend (ASP.NET Core)
├── Controllers/
│   ├── AuthController.cs      → Login, Register, Seed
│   ├── HabitsController.cs    → CRUD + Check + Stats
│   ├── AdminController.cs     → Dashboard + Toggle + Password
│   └── ProfileController.cs   → Perfil + Update + Password
├── Models/
│   ├── User.cs                → Id, Name, Role, IsActive, Habits
│   ├── Habit.cs               → Name, Frequency, UserId, Logs
│   └── CompletionLog.cs       → Date, HabitId
└── Data/
    └── AppDbContext.cs         → SQLite + EF Core
```

---

## 🎯 Funcionalidades Clave

```
✅ Autenticación JWT con roles (Admin/User)
✅ Persistencia de sesión con SharedPreferences
✅ Panel de administrador con dashboard y gestión de usuarios
✅ Deslizar para bloquear/desbloquear usuarios (Dismissible)
✅ Top 3 usuarios con más hábitos (🥇🥈🥉)
✅ Filtro de usuarios bloqueados/activos
✅ Perfil con cálculo automático de edad
✅ Edición de perfil y cambio de contraseña
✅ CRUD completo de hábitos diarios y semanales
✅ Registro de cumplimiento con prevención de duplicados
✅ Estadísticas con indicador circular de progreso
✅ Filtros avanzados (estado, frecuencia, fechas, ordenamiento)
✅ Paginación del lado del servidor
✅ Tema claro/oscuro con persistencia
✅ Animaciones staggered en todas las pantallas
✅ Shimmer loading para estados de carga
✅ Clean Architecture con separación de capas
✅ Navegación por roles (BottomNavigationBar dinámica)
✅ Manejo de errores con excepciones personalizadas
✅ Inyección de dependencias en main.dart
```

---

## 👨‍💻 Autor

**Kevin Guacanes**

- GitHub: [@KevinGuacanes](https://github.com/KevinGuacanes)

---

<p align="center">
  Hecho con ❤️ y Flutter
</p>

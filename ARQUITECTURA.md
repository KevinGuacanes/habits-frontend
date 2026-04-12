# Guía de Arquitectura del Sistema
**Proyecto:** Gestión de Hábitos (Frontend & Backend)

Este documento detalla la estructura, patrones de diseño y flujo tecnológico utilizado tanto en el **Frontend (Flutter)** como en el **Backend (C# ASP.NET Core)**.

---

## 📱 1. Arquitectura Frontend (Flutter)

La aplicación móvil está construida sobre una arquitectura sólida basada en **Clean Architecture** (Arquitectura Limpia orientada a Características o Capas) y gestiona sus estados utilizando el patrón y paquete **Provider**.

### 📁 Estructura de Directorios (`lib/`)

El modelo mental de la aplicación divide la responsabilidad en 4 carpetas principales:

- `core/` **(Núcleo Global)**
  Contiene código genérico, utilidades y servicios base que no están atados a una característica en especial. Aquí habitan las constantes de la API (`api_constants.dart`), la configuración gráfica de la app (`theme.dart`), ayudantes del entorno, y la inyección segura de tokens (`token_service.dart`).
  
- `data/` **(Capa de Datos)**
  El "portero" hacia el exterior. Alberga los `datasources` que encapsulan las llamadas HTTP directas a tu API (ej. `habit_remote_datasource.dart`). También aloja tus **Modelos (DTOs)**, que transforman los datos puros en formato JSON que envía el backend en objetos manejables.

- `domain/` **(Capa de Dominio)**
  Contiene las reglas de negocio base. Aquí declaras las **Entidades**, que son representaciones físicas que operarán internamente (ej. *User*, *Habit*), sin importar de dónde provengan los datos.

- `presentation/` **(Capa de Presentación)**
  La UI (Interfaz de Usuario). Está subdividida en:
  - **screens/:** Las páginas completas de la aplicación (Login, Registro, Dashboard, Perfil).
  - **providers/:** Actúan como los **Controladores** del flujo. Escuchan interacciones gráficas, solicitan tareas a la capa `data/` y repintan la pantalla avisando sobre sus cambios (Ej. si la cuenta está bloqueada o hay nueva información).
  - **widgets/:** Componentes reusables y aislados.

> [!TIP]
> **Ventaja de esta Arquitectura:** Mantiene bajísimo acoplamiento. Si mañana la API cambia, solo reescribes la capa `data/`, y los componentes visuales (`presentation/`) seguirán funcionando como si nada.

---

## ⚙️ 2. Arquitectura Backend (C# .NET)

El servidor en el backend está diseñado como una **API RESTful Monolítica**. Es rápido, sin guardado interno de sesiones y centralizado.

### 🌐 Patrón MVC Orientado a API

- **Controllers (`Controllers/`)**:
  Son los semáforos que dirigen tráfico. Cada controlador (Ej. `AdminController.cs`, `AuthController.cs`) expone un conjunto de URLs al público (Endpoints). Validarán qué usuario está solicitando y enrutan la información correcta.
- **Entity Framework Core (Capa ORM)**:
  Se elimina el SQL manual crudo. Tu conexión a bases de datos (`AppDbContext.cs`) convierte tus tablas de **SQLite** (`habits.db`) en objetos persistentes manejables directamente en C#.
- **Stateless & JWT (Sin Estado)**:
  El servidor no recuerda quién es quién usando cookies viejas. Trabaja enteramente en un modelo seguro llamado *Token Bearer JWT*. Por cada petición a `/api/Habits`, valida la firma de seguridad del Token para aceptar la interacción de la persona.

---

## 🔄 3. Flujo Lógico de Pantalla a Base de Datos (Data Flow)

¿Qué pasa tras bastidores al ejecutar una acción? Una ilustración del ciclo de vida usando un diagrama de la comunicación que acabas de construir:

```mermaid
sequenceDiagram
    participant User as 📱 Usuario (UI)
    participant Provider as 🧩 Provider (Flutter)
    participant DataSource as 🌐 DataSource (Flutter)
    participant Controller as 🚦 Controller (.NET)
    participant DB as 💾 SQLite DB

    User->>Provider: 1. Presiona "Ver Dashboard"
    activate Provider
    Provider->>DataSource: 2. Pide métricas usando JWT Token
    activate DataSource
    DataSource->>Controller: 3. Llama GET /api/Admin/dashboard
    activate Controller
    Controller-->>Controller: 4. Valida seguridad/permisos JWT
    Controller->>DB: 5. Entity Framework consulta Tablas
    activate DB
    DB-->>Controller: 6. Retorna Datos C#
    deactivate DB
    Controller-->>DataSource: 7. Responde con JSON (Métricas 200 OK)
    deactivate Controller
    DataSource-->>Provider: 8. Parsea modelo y Retorna Entidad
    deactivate DataSource
    Provider-->>User: 9. Provider repinta Pantalla (Notifica)
    deactivate Provider
```

> [!NOTE]
> Este esquema previene el espagueti de código logrando separar la lógica visual (celular) exclusivamente de la matemática estricta y seguridad (servidor).

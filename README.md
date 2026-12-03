# App Elecciones Escolares (Flutter + Supabase)

Aplicación móvil multiplataforma desarrollada en **Flutter y Dart** para la gestión integral de procesos electorales estudiantiles: administración de padrón electoral, listas electorales, candidatos por dignidad, emisión de voto electrónico anónimo y escrutinio en tiempo real.

## Arquitectura y Stack Tecnológico

* **Arquitectura:** Clean Architecture por módulos (`domain`, `data`, `presentation`) + patrón **MVVM**.
* **Gestión de Estado e Inyección de Dependencias:** `provider` (`ChangeNotifierProvider` + `MultiProvider`).
* **Backend Remoto (BaaS):** **Supabase** (PostgreSQL remoto, Row Level Security, RPC transaccional `registrar_voto_anonimo` y autenticación con correo/contraseña).
* **Navegación Declarativa:** `go_router` con rutas protegidas por sesión y paso de parámetros (`:id`).
* **Pruebas Automatizadas:** `flutter_test` y `mocktail` (pruebas unitarias de casos de uso/ViewModels y pruebas de widgets).

## Módulos Implementados

1. **Autenticación (`/login`, `/register`):** Inicio de sesión, registro y cierre de sesión con protección automática de rutas.
2. **Panel Principal (`/`):** Resumen en vivo del proceso electoral (empadronados activos, votos emitidos, porcentaje de participación y listas activas) y acceso directo a módulos.
3. **Padrón de Estudiantes (`/estudiantes`):** Consulta, búsqueda por nombre/cédula/curso, registro, edición, habilitación/inhabilitación y eliminación controlada.
4. **Listas Electorales (`/listas`, `/listas/nueva`, `/listas/:id`, `/listas/editar/:id`):** Gestión de listas, binomio directivo, color identificativo, propuestas y vista detallada.
5. **Candidatos (`/candidatos`, `/candidatos/nuevo`, `/candidatos/editar/:id`):** Registro y edición de candidatos (`Presidente` y `Vicepresidente`) vinculados a listas activas con validación de cargo único por lista.
6. **Urna Electrónica y Auditoría (`/votos`):** Emisión de sufragio válido o voto nulo mediante función RPC anónima y registro de auditoría en tiempo real.
7. **Resultados y Escrutinio (`/resultados`):** Ranking ordenado de listas, porcentajes de votación, participación y abstención.

## Configuración y Ejecución

1. Crea un archivo `.env` en la raíz del proyecto con las credenciales de tu proyecto Supabase:
   ```env
   SUPABASE_URL=[https://TU-PROYECTO.supabase.co](https://TU-PROYECTO.supabase.co)
   SUPABASE_ANON_KEY=TU_ANON_KEY
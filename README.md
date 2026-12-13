# Rubípticos 🧩

Un juego de crucigramas crípticos diario y de práctica desarrollado en Rails 8.1.

## 📌 Descripción del Proyecto

Rubípticos es una plataforma web interactiva enfocada en la resolución de crucigramas crípticos en español. La aplicación permite a los usuarios jugar partidas diarias, practicar distintos tipos de acertijos crípticos (anagramas, dobles definiciones, charadas, etc.), acumular puntos y hacer un seguimiento detallado de sus estadísticas y rendimiento según la dificultad seleccionada.

## 🛠️ Requisitos del Sistema

* **Ruby:** `4.0.10` (gestionado preferentemente vía `rbenv`)
* **Rails:** `8.1.x`
* **Node.js:** `22.x` (versión con la que se probó el proyecto)
* **Yarn:** `1.x` (probado con `1.22.22`)
* **Base de Datos:** SQLite 3 (desarrollo y test)
* **Frontend & Estilos:** Bootstrap (framework CSS principal)
* **Conexión a internet:** necesaria para cargar el catálogo de crípticos desde la API de la cátedra

## 🚀 Instalación y Configuración del Entorno Local

En Windows se recomienda utilizar **WSL2 (Windows Subsystem for Linux - Ubuntu)**, con el que se siguen los mismos pasos que en Linux. Los comandos para Windows nativo (PowerShell o CMD) están más abajo.

### Linux, macOS o Windows con WSL2

**1. Clonar el repositorio**

```bash
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
```

**2. Instalar dependencias de Ruby y JavaScript**

```bash
bundle install
yarn install
```

**3. Preparar la base de datos y cargar los datos iniciales**

```bash
bin/rails db:setup
```
**Este paso carga el catálogo desde la API de la cátedra, por lo que necesita conexión a internet.**

**Resetear la base de datos** (borra los datos locales y vuelve a cargar los datos iniciales):

```bash
bin/rails db:reset
```

### Windows nativo (PowerShell o CMD)

**1. Clonar el repositorio**

```powershell
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
```

**2. Instalar dependencias de Ruby y JavaScript**

```powershell
bundle install
yarn install
```

**3. Preparar la base de datos y cargar los datos iniciales**

```powershell
ruby bin/rails db:setup
```
**Este paso carga el catálogo desde la API de la cátedra, por lo que necesita conexión a internet.**

**Resetear la base de datos** (borra los datos locales y vuelve a cargar los datos iniciales):

```powershell
ruby bin/rails db:reset
```

## 🏃 Ejecución de la Aplicación

### Linux, macOS o Windows con WSL2

Inicia el servidor de desarrollo junto con la compilación de CSS/JS:

```bash
bin/dev
```

### Windows nativo (PowerShell o CMD)

```powershell
ruby bin/rails server
```

En otra terminal:

```powershell
yarn watch:css
```

Una vez en marcha, accede desde tu navegador web a:
- **Sitio público:** http://localhost:3000
- **Panel de administración:** http://localhost:3000/admin

## 🧪 Pruebas

La suite usa Minitest, que viene incluido con Rails.

**Ejecutar la suite completa de pruebas unitarias y de integración**

```bash
bin/rails test
```

```powershell
ruby bin/rails test
```

**Ejecutar el analizador de estilo de código (RuboCop)**

```bash
bin/rubocop
```

```powershell
ruby bin/rubocop
```

**Autocorregir los errores de estilo detectados**

```bash
bin/rubocop -A
```

## 🔐 Credenciales y Datos de Prueba

El sitio público no tiene un enlace al panel de administración. Para ingresar, accedé manualmente a la ruta **`/admin`** (`http://localhost:3000/admin`).

Al ejecutar `bin/rails db:setup`, `bin/rails db:seed` o `bin/rails db:reset`, se crean los siguientes usuarios del backend:

| Rol | Email | Contraseña |
| :--- | :--- | :--- |
| **Administrador (`admin`)** | `admin@rubipticos.com` | `admin123456` |
| **Editor de puntajes (`score_editor`)** | `editor@rubipticos.com` | `editor123456` |

Los datos iniciales se cargan en este orden:

1. **Usuarios y configuración:** los dos usuarios anteriores y la configuración inicial: 100 puntos para cada tipo de críptico, multiplicadores 1, 2 y 3 para fácil, medio y avanzado, y tiempos de referencia de 60, 180 y 300 segundos.
2. **Catálogo de crípticos:** se sincroniza desde la API publicada por la cátedra (la URL está en la configuración). Necesita conexión a internet. Sin conexión el seed no falla: no se cargan crípticos, se informa por consola y el catálogo se puede sincronizar después desde el panel de administración.
3. **Jugadores y partidas de demo:** siete jugadores (Demo Ana, Demo Bruno, Demo Carla, Demo Diego, Demo Elena, Demo Fede y Demo Oculto) con 16 partidas resueltas o rendidas, para poder ver la tabla de posiciones con datos. Demo Oculto está bloqueado y no aparece en la tabla. Si no hay crípticos cargados, se omiten las partidas y se informa por consola.

Los seeds se pueden ejecutar más de una vez sin duplicar datos.

## 🏗️ Decisiones de Diseño

* **Identidad del jugador sin registro obligatorio:** los jugadores no requieren email ni contraseña. Al ingresar por primera vez eligen un nombre visible y reciben un token único almacenado en `cookies.signed`. Nunca se guardan puntos ni estado de partida en cookies o `localStorage`; este último solo se reserva para preferencias visuales.

* **Reglas de los nombres:** tienen entre 3 y 20 caracteres, no pueden tener espacios al principio ni al final y son únicos sin distinguir mayúsculas, pero las tildes sí cuentan: Angel y Ángel son nombres distintos, y Ángel y ÁNGEL son el mismo.

* **Unicidad de nombres con `name_key` (`NameKeyed`):** la función `lower()` de SQLite solo transforma caracteres ASCII, por lo que trataría Ángel y ÁNGEL como nombres distintos. Para resolverlo, `Player` y `BlockedName` persisten una columna indexada `name_key`, calculada con `downcase` de Ruby (que contempla tildes y la letra Ñ) y encapsulada en el concern `NameKeyed`.

* **Bloqueo de nombres ofensivos:** `BlockedName` prohíbe nombres para jugadores nuevos y para los que quieran cambiarlo, y `Player.blocked` oculta a un jugador de la tabla de posiciones.

* **Seguridad y validación en el servidor:** la respuesta correcta de un críptico nunca viaja al navegador antes de que el jugador resuelva la partida o se rinda. El cronómetro de pantalla (Stimulus) es únicamente visual; el tiempo oficial transcurrido se calcula en el servidor entre `started_at` y `finished_at`.

* **Controladores delgados y servicios de dominio (`app/services/`):** toda la lógica compleja se aísla en clases con una única responsabilidad:
    * `CrypticSynchronizer`: sincronización idempotente del catálogo desde la API externa.
    * `AnswerNormalizer`: normalización de respuestas del jugador.
    * `GameStarter`: asigna al azar un críptico activo de la dificultad elegida que el jugador todavía no jugó.
    * `AttemptSubmitter`: registra los intentos del jugador y resuelve la partida cuando acierta.
    * `GameSolver`: cierra la partida resuelta y guarda sus puntos y la racha del momento.
    * `ScoreCalculator`: cálculo del puntaje final.
    * `StreakUpdater`: actualización de la racha diaria.
    * `LeaderboardQuery`: consultas para las pestañas de la tabla de posiciones.

* **Validaciones dobles e internacionalización:** todas las restricciones críticas se aplican tanto a nivel de modelo ActiveRecord como en la base de datos (`null: false`, claves foráneas, índices únicos y restricciones `CHECK`). El código fuente se escribe en inglés y todos los textos visibles de la interfaz y mensajes de error se centralizan en `config/locales/es.yml`.

* **Tabla de posiciones (`LeaderboardQuery`):**
  * Es pública: se ve desde el menú, incluso antes de elegir un nombre. Muestra el top 20 y, si el jugador actual no está, su posición al pie.
  * Ordena por puntos y desempata por menor tiempo promedio. Los jugadores bloqueados no aparecen.
  * "Esta semana" cuenta la semana calendario, desde el lunes, en zona horaria de Argentina. "Histórico" cuenta todas las partidas desde el último reinicio de la tabla.
  * **Reinicio de la tabla sin pérdida de datos (`leaderboard_reset_at`):** al reiniciar la tabla desde el panel de administración, se guarda la fecha y hora del corte en la configuración del sistema (`Setting#leaderboard_reset_at`). De este modo, el ranking comienza a contabilizar únicamente las partidas posteriores a esa marca sin eliminar ni alterar el historial de partidas previas.
  * En las pestañas de puntos solo aparecen los jugadores que resolvieron al menos un críptico en el período (y en la dificultad elegida si se usa el filtro).
  * "Mejores rachas" ordena por racha activa y desempata por mejor racha. Una racha vencida (más de un día sin jugar) cuenta como 0 y el jugador no aparece en esa pestaña.
  * "Porcentaje sin pistas" es el porcentaje de crípticos resueltos sin haber pedido ninguna pista.
    
* **Panel de administración con roles:** los controladores bajo `app/controllers/admin/` heredan de `Admin::BaseController` y verifican permisos por rol (`admin` o `score_editor`) en cada acción.

* **Críptico del día:** es uno por día, igual para todos, y se elige de forma determinística a partir de la fecha entre los crípticos activos marcados como elegibles (`daily_eligible`). Vale el doble de puntos (el piso de 10 puntos se aplica antes de duplicar, por lo que su puntaje mínimo es de 20 puntos), y los elegibles quedan reservados para el modo diario: el sorteo común no los asigna.

* **Estadísticas del administrador:** la pantalla de estadísticas (`/admin/statistics`) muestra el tipo de críptico más jugado en los últimos X días, el porcentaje resuelto por usuario y el tiempo promedio por tipo, con gráficos y una tabla con los valores exactos. Es solo para administradores. Los jugadores bloqueados no aparecen en la tabla de posiciones, pero sí cuentan en estas estadísticas, porque el bloqueo oculta al jugador del ranking público pero sus partidas ocurrieron igual.

* **Listado de crípticos (`/admin/cryptics`):** muestra las columnas con los datos de cada críptico (ID de origen, enunciado, tipo, dificultad, origen, estado y elegible para el día) junto con sus estadísticas individuales calculadas por `CrypticStatsQuery` (veces jugado, porcentaje resuelto y tiempo promedio), además de permitir activar/desactivar crípticos, marcarlos para el juego diario y configurar qué columnas mostrar.

* **Filtros y paginado en los listados del panel:** los listados de Crípticos (filtra por dificultad, tipo, estado y origen), Usuarios (rol, estado y email) y Jugadores (nombre y estado: Visible, Oculto —sacado del ranking por un administrador con "Ocultar del ranking"— o Bloqueado —incluido en la lista de nombres bloqueados—) comparten el mismo comportamiento. Los desplegables aplican al seleccionar una opción y los campos de texto (email y nombre) filtran mientras se escribe sin apretar Enter. El botón "Limpiar" solo aparece cuando hay algún filtro activo. El paginado permite mostrar 10, 20 (por defecto), 50 o todos los registros, conservando los filtros y la cantidad por página al navegar. Los filtros se resuelven con la gema `ransack` (cada modelo declara qué atributos y scopes se pueden buscar) y el paginado con `kaminari`.

* **Compartir resultado:** al terminar una partida se genera un texto para WhatsApp que no revela la respuesta, con un botón para copiarlo y otro para abrir WhatsApp.

* **Chatbot de reglas:** los nodos de la conversación se leen de `config/chatbot.yml`. El estado se guarda en la sesión de Rails y el panel flotante usa Turbo y Stimulus. Los ejemplos del chatbot no son crípticos activos del catálogo.

### 📖 Reglas del Juego e Interpretación del Enunciado

* **Qué cuenta para la racha (`StreakUpdater`):**
    * La racha mide días calendario consecutivos (en zona horaria America/Argentina/Buenos_Aires, usando `Date.current`) en los que el jugador resuelve correctamente al menos un críptico.
    * Rendirse o agotar los 5 intentos sin acertar no incrementa la racha, pero tampoco la reinicia en el acto: la racha solo se pierde si pasa al menos un día calendario completo sin resolver ningún críptico (`last_played_on < Date.current - 1.day`).
    * Resolver más de un críptico dentro del mismo día calendario mantiene el valor actual de `current_streak` sin sumarlo dos veces.

* **Cálculo de puntaje (`ScoreCalculator`):**
    * Solo las partidas resueltas otorgan puntos; rendirse o agotar intentos otorga 0 puntos.
    * `puntos = base × tiempo × pistas × racha`, redondeado al entero más cercano y con un mínimo de 10 puntos por partida resuelta. En el críptico del día este piso se aplica antes de duplicar el puntaje, por lo que el mínimo es de 20 puntos.
    * **Base:** puntos del tipo de críptico (`CrypticTypeScore`) × multiplicador de la dificultad (`DifficultySetting`). Con los valores iniciales: 100 para fácil, 200 para medio y 300 para avanzado. Ambos valores se editan desde el backend y un cambio solo afecta a las partidas que se resuelvan después, porque cada partida guarda sus puntos al resolverse.
    * **Tiempo:** si el jugador resuelve dentro del tiempo de referencia de la dificultad (`reference_seconds`: 60, 180 y 300 segundos) el factor es 1. Si tarda más, es la referencia dividida por lo que tardó, con un mínimo de 0,25.
    * **Pistas:** cada pista pedida resta 0,20 (0 pistas: 1, 1: 0,8, 2: 0,6, 3: 0,4, 4: 0,2).
    * **Racha:** cada día de racha suma 0,05, hasta un máximo de 1,5 a los 10 días. Se cuenta el día de hoy, así que todos los crípticos resueltos en un mismo día tienen el mismo bono.
    * **Ejemplo:** un críptico medio, resuelto en 240 segundos con 1 pista por un jugador con 4 días de racha: 200 × 0,75 × 0,8 × 1,2 = 144 puntos.

* **Normalización de respuestas (`AnswerNormalizer`):**
    * Al comparar el intento del jugador contra la respuesta oficial, se ignoran mayúsculas, tildes/diacríticos, espacios y signos de puntuación, manteniendo la distinción entre Ñ y N.
    * Los intentos que contienen números se rechazan en el backend (validación del modelo `Attempt`) y, al igual que los intentos en blanco, no se guardan ni consumen un intento.

* **Pistas escalonadas y partidas abiertas:**
    * Cada jugador puede tener una sola partida en curso (`in_progress`) a la vez; si intenta iniciar otra, retoma automáticamente la pendiente.
    * Las pistas se revelan de forma secuencial (tipo de críptico, definición, indicador y material, y ayuda textual). Solo se cuentan las pistas que efectivamente se muestran: si una no tiene nada que mostrar, se saltea y no resta puntos. Por eso un críptico de tipo `doble_definicion`, que no tiene indicador ni material, ofrece 3 pistas, y un críptico sin ayuda textual ofrece una menos.

* **Sincronización con la API de la cátedra:**
    * Los crípticos se identifican por su `source_id`. Al sincronizar, los existentes se actualizan sin perder historial de partidas; los que dejan de venir en la fuente externa se marcan como inactivos (`active: false`) en lugar de eliminarse, y los registros inválidos se rechazan dejando traza en el reporte de `Synchronization`.

## 👥 Equipo de Desarrollo

* Balquinta, María Belén. Legajo: 17845/9
* Lee, Angel Gustavo. Legajo: 23575/3
* Mansilla, Franco Augusto. Legajo: 24473/3

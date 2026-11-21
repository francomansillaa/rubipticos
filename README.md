# Rubípticos 🧩

Un juego de crucigramas crípticos diario y de práctica desarrollado en Rails 8.1.

## 📌 Descripción del Proyecto

Rubípticos es una plataforma web interactiva enfocada en la resolución de crucigramas crípticos en español. La aplicación permite a los usuarios jugar partidas diarias, practicar distintos tipos de acertijos crípticos (anagramas, dobles definiciones, charadas, etc.), acumular puntos y hacer un seguimiento detallado de sus estadísticas y rendimiento según la dificultad seleccionada.

## 🛠️ Requisitos del Sistema

* **Ruby:** `4.0.10` (gestionado preferentemente vía `rbenv`)
* **Rails:** `8.1.x`
* **Node.js:** `>= 18.x`
* **Yarn:** Gestor de paquetes para assets
* **Base de Datos:** SQLite 3 (desarrollo y test)
* **Frontend & Estilos:** Bootstrap (framework CSS principal)

## 🚀 Instalación y Configuración del Entorno Local

### En Linux (Ubuntu / Debian / macOS) o Windows (WSL2)

En Windows se recomienda utilizar **WSL2 (Windows Subsystem for Linux - Ubuntu)** para mantener un entorno Unix-like compatible.

Sigue estos pasos para clonar e instalar el proyecto en tu máquina local:
## En Linux
* ### 1.Clonar el repositorio en Linux

```bash
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
```

* ### 2. Instalar dependencias de Ruby y JavaScript
```bash
bundle install
yarn install
```
*  ### 3. Preparar la Base de Datos y Semillas
```bash
bin/rails db:prepare
```
* ### Si necesitas resetear la base de datos completa con los datos por defecto (Linux):
```bash
bin/rails db:migrate:reset db:seed
```

## En Windows (powershell / CMD nativo)
* ### 1. Clonar el repositorio en Windows

```powershell
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
```

* ### 2. Instalar dependencias de Ruby y JavaScript
```powershell
bundle install
yarn install
```
*  ### 3. Preparar la Base de Datos y Semillas
```powershell
ruby bin/rails db:prepare
```

* ### Si necesitas resetear la base de datos completa con los datos por defecto:(windows)
```powershell
ruby bin/rails db:migrate:reset db:seed
```

## 🏃 Ejecución de la Aplicación
Para iniciar el servidor de desarrollo junto con la compilación de CSS/JS:
* ## En Linux
```bash
bin/dev
```

* ## En Windows (PowerShell o CMD)
```powershell
ruby bin/rails server
```

En otra terminal:

```powershell
yarn watch:css
```
Una vez en marcha, accede desde tu navegador web a:
👉 http://localhost:3000

## 🧪 Pruebas

### Para ejecutar la suite completa de pruebas unitarias y de integración:
* ### En linux
```bash
bin/rails test
```
* ### En windows
```powershell
ruby bin/rails test
```

### Ejecutar el analizador de código de estilo (RuboCop)
* ### En Linux
```bash
bundle exec rubocop
# o también: bin/rubocop
```
* ### En Windows
```powershell
ruby bin/rubocop
```
### Para autocorregir automáticamente errores de estilo detectados:
```bash
bundle exec rubocop -A
```

## 🔐 Credenciales de Desarrollo (Seeds)

Al ejecutar `bin/rails db:prepare` o `bin/rails db:seed`, se crean los siguientes usuarios iniciales:

| Rol | Email | Contraseña |
| :--- | :--- | :--- |
| **Administrador (`admin`)** | `admin@rubipticos.com` | `admin123456` |
| **Editor de puntajes (`score_editor`)** | `editor@rubipticos.com` | `editor123456` |

## ❓ Decisiones pendientes de consulta

Estas decisiones de diseño todavía no están definidas y se consultan a la cátedra. Hasta tener esa respuesta, rige el comportamiento actual del código.

* **Crípticos elegibles del día en el sorteo común:** falta definir si los crípticos marcados como elegibles para el juego diario participan también del sorteo común de crípticos (el de las partidas de práctica) o si quedan reservados exclusivamente para la partida diaria.

* **Piso de 10 puntos al duplicar el puntaje del críptico del día:** falta definir cómo se aplica el piso de 10 puntos cuando se duplica el puntaje del críptico del día, es decir si el piso se aplica antes de duplicar, después de duplicar, o si actúa como mínimo sobre el resultado final.

## 👥 Equipo de Desarrollo

* Balquinta, María Belén.  Legajo: 17845/9

* Lee, Angel Gustavo. Legajo: 23575/3

* Mansilla, Franco Augusto. Legajo: 24473/3

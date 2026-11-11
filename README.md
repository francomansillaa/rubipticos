# Rubípticos

Rubípticos es una aplicación web en Ruby on Rails para jugar y resolver crípticos.

## Requisitos

- Ruby `4.0.6`
- Node.js `22.22.1`
- Yarn `1.x` (Classic)
- SQLite3

## Clonar e instalar

### Linux

```bash
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
bundle install
yarn install
bin/rails db:prepare
```

También podés ejecutar:

```bash
bin/setup
```

### Windows (PowerShell)

> Recomendado: tener instalados Ruby (RubyInstaller), Node.js y Yarn.

```powershell
git clone https://github.com/francomansillaa/rubipticos.git
cd rubipticos
bundle install
yarn install
bin/rails db:prepare
```

## Levantar el proyecto

Para iniciar servidor Rails + watcher de CSS:

```bash
bin/dev
```

## Lint

Para correr RuboCop:

```bash
bin/rubocop
```

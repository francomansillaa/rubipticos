# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## Decisiones de la sincronización del catálogo

- La URL de la fuente que se configura en el backend puede ser la URL base (se le agrega `/v1/cryptics.json`) o una URL completa que termine en `.json`, que se usa tal cual (por ejemplo, para probar con `cryptics_with_errors.json`).
- Un catálogo sin ninguna entrada con `id` se considera inválido: se informa el error y no se modifica nada.
- Un críptico presente en la fuente pero inválido se rechaza, conserva sus datos anteriores y su estado, y no se desactiva.
- Un críptico que deja de venir en la fuente se desactiva y no se reactiva solo: lo reactiva el admin a mano.

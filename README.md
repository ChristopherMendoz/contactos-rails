# Contactos Rails

Aplicación web en Ruby on Rails con un CRUD completo de contactos: crear, listar, ver, editar y eliminar (con confirmación). Cada contacto tiene nombre, correo electrónico, teléfono y notas.

## Requisitos

- Ruby 4.0.10 (la versión está en `.ruby-version`)
- Rails 8.1
- PostgreSQL (probado con 16)
- Bundler

## Instalación

```bash
git clone https://github.com/ChristopherMendoz/contactos-rails.git
cd contactos-rails
bundle install
bin/rails db:create db:migrate
bin/rails db:seed   # opcional: carga contactos de ejemplo (datos ficticios)
```

`config/database.yml` se conecta a PostgreSQL con el usuario del sistema, sin contraseña. Si tu usuario no existe en PostgreSQL, créalo con `sudo -u postgres createuser -s $USER`.

## Ejecución

```bash
bin/rails server
```

Abre http://localhost:3000.

## Pruebas

```bash
bin/rails test
```

## Estructura

- `app/models/contact.rb`: validaciones (nombre y correo obligatorios, formato de correo y teléfono, correo único) y scopes `ordenados` y `buscar`.
- `app/controllers/contacts_controller.rb`: controlador liviano con las acciones REST.
- `app/views/contacts/`: vistas ERB y partials (`_form`, `_contact`, `_boton_eliminar`).
- `config/locales/es.yml`: mensajes de validación en español.
- `db/migrate/`: migración de `contacts`, con restricciones `NOT NULL` e índice único en `email`.

## Rutas

Todas las rutas REST de `resources :contacts`; la raíz (`/`) muestra la lista. Consulta `bin/rails routes`.

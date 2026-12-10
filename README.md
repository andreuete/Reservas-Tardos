# Reservas Tardos

Aplicación Flutter de demostración para explorar espacios y completar una
solicitud de reserva.

## Ejecutar

```shell
flutter pub get
flutter run
```

SDK comprobado: Flutter `3.47.5`, canal stable, Dart `3.13.4`.

## Comprobar

```shell
dart analyze
flutter test
```

## Abrir rutas directamente

Durante el desarrollo se puede iniciar la aplicación en una ubicación concreta
con `flutter run -d <dispositivo> --dart-define=...` solo si el dispositivo
admite parámetros personalizados. Como alternativa, se pueden navegar rutas
directamente desde el GoRouter o desde la barra de dirección de las versiones
web:

- Catálogo público: `/explorar`
- Detalle público: `/espacios/sala-001`
- Nueva reserva protegida: `/espacios/sala-001/reservar`
- Revisión protegida: `/espacios/sala-001/reservar/revision`
- Reserva propia protegida: `/reservas/<id>`
- Acceso: `/login`
- Registro: `/registro`
- Perfil protegido: `/perfil`

Las rutas privadas requieren iniciar sesión. Una ruta privada guardada como
destino pendiente recuperará su ubicación después del acceso. Los borradores
se conservan solo en navegación dentro del recorrido actual; al iniciar o
cerrar una sección nueva no se envía ni confirma una reserva automáticamente.

## Arquitectura

- `lib/domain/models/`: entidades y reglas de dominio.
- `lib/data/models/`: DTO de los datos simulados.
- `lib/data/services/`: origen de demostración.
- `lib/data/repositories/`: conversión y consultas del dominio.
- `lib/ui/*/view_models/`: estado y acciones de cada funcionalidad.
- `lib/ui/*/ui/`: pantallas y componentes compartidos.

`AppRepositories` compone los repositorios y el router los inyecta en las
pantallas. El recorrido de reserva valida disponibilidad y aforo, calcula el
precio en céntimos y permite confirmar el resultado.

## Alcance de la demostración

Los datos de espacios y reservas iniciales son ficticios. Las reservas
confirmadas durante la ejecución se mantienen solo en memoria; no hay base de
datos, autenticación real ni procesamiento de pagos. Cada espacio dispone de
una imagen local, por lo que su detalle no inventa imágenes de galería.

### Usuario de demostración

La aplicación incluye un usuario válido para recorrer las funciones que aún
usan la cuenta demostrativa:

- **Nombre:** Mapi Mientos
- **Correo de referencia:** `mapimientos69@gmail.com`
- **Contraseña:** `demo1234`

El acceso usa el nombre de usuario y la contraseña registrados.

## Directrices de diseño

- Fondo cálido: `#F6F4EE`; superficies: `#FFFFFF`.
- Texto principal: `#202720`; texto secundario: `#69736A`.
- Verde principal: `#294936`; acento: `#D49A54`.
- Titulares editoriales con Playfair Display y texto de interfaz con la fuente
  nativa de la plataforma.
- La interfaz adapta el ancho del contenido para móvil y escritorio y conserva
  controles accesibles con etiquetas semánticas.

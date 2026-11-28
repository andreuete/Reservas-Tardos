# Reservas Tardos

Aplicación Flutter de demostración para explorar espacios y completar una
solicitud de reserva.

## Ejecutar

```shell
flutter pub get
flutter run
```

## Comprobar

```shell
dart analyze
flutter test
```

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
- **Correo:** `mapimientos69@gmail.com`

No es necesario introducir una contraseña real: el acceso actual es una
demostración de navegación y no valida credenciales.

## Directrices de diseño

- Texto: `#120B0B`
- Fondo: `#F2E8C7`
- Realce 1: `#A753AD`
- Realce 2: `#5C5F93`
- Realce 3: `#5D9178`

![Paleta de colores](https://i.postimg.cc/BZ2884NV/palette-120b0b-f2e8c7-a753ad-5c5f9e-5d9178.png)

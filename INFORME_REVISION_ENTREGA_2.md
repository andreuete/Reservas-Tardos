# Informe de revisión — Entrega 2

**Proyecto:** Reservas Tardos  
**Fecha de revisión:** 27 de noviembre de 2026  
**Estado revisado:** directorio de trabajo del repositorio `andreuete/Reservas-Tardos`; commit local `ca6a588520ccca3bd0d99b4264df487445cf5084` (`update: Auditoría y limpieza del proyecto`, 27-11-2026).  
**Alcance:** estructura del proyecto, navegación y rutas, pantallas de acceso/registro/reserva/perfil, modelos y datos, organización técnica y README. No se han inspeccionado ni ejecutado pruebas automatizadas. No se ha realizado un recorrido manual de la aplicación ni se afirma que se haya ejecutado.  
**Fuentes consultadas:** enunciado de la entrega 2, apartado de rutas, apartado de formularios y ampliaciones de los apuntes PMDM; el enunciado también remitía a la rúbrica de Aules, pero su versión oficial no estaba disponible en este entorno.

## Resumen ejecutivo

La aplicación tiene una base de interfaz y una centralización básica de rutas en `GoRouter`, pero todavía se encuentra principalmente en el estado visual de la Entrega 1. Faltan la sesión compartida, la protección de rutas, los repositorios vivos y los ViewModels, así como los recorridos completos de registro, revisión y confirmación de reserva.

El resultado de `flutter analyze` es positivo: no informa de errores ni avisos en el código actual. La comprobación de formato `dart format --output=none --set-exit-if-changed lib` no supera: indica que 1 de 22 archivos estudiados no está con el formato esperado. No se modificaron archivos al comprobarlo.

## Aspectos bien planteados

- Existe una única creación de `GoRouter` en [lib/app_router.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/app_router.dart) y una única configuración `MaterialApp.router` en [lib/main.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/main.dart).
- El proyecto usa navegación declarativa con `go_router`; no se han observado llamadas a `Navigator.push` ni a `MaterialPageRoute`.
- El catálogo, las tarjetas de espacio y el detalle mantienen una separación visual razonable y usan modelos de dominio para representar espacios.
- La ruta `/espacios/:id` sí consulta el identificador para obtener el espacio y existe una comprobación básica de existencia, con redirección al catálogo si no existe.
- Los destinos principales se organizan con un `StatefulShellRoute.indexedStack`, por lo que la navegación entre catálogo, reservas y perfil tiene una base adecuada para conservar las pestañas.
- Las tarjetas, el app bar y los campos reutilizan algunos componentes comunes.
- `flutter analyze` no encuentra problemas actualmente.

## Hallazgos por criterio

### 1. Rutas, parámetros y navegación entre secciones

> **Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Rutas, parámetros y navegación entre secciones (15 puntos).**

#### Faltan rutas protegidas y destinos obligatorios

**Ubicación:** [lib/app_router.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/app_router.dart), especialmente las rutas `/reservar`, `/mis-reservas`, `/perfil` y `/espacios/:id`.

El mapa actual no incluye las rutas equivalentes para formulario y revisión de reserva usando el identificador del espacio, ni la confirmación/detalle identificado por reserva, ni una ruta propia para páginas desconocidas. Tampoco hay redirecciones por sesión.

Esto impide que se pueda abrir directamente y de forma controlada el recorrido completo esperado, ni distinguir entre espacio inexistente, reserva inexistente o URL desconocida.

**Sugerencia:** ampliar el mapa de rutas para cubrir los destinos públicos y privados de la entrega y asociar a cada uno su identificador. Cuando una ruta tenga datos inexistentes, conviene resolverlos desde el repositorio y mostrar el estado correspondiente en lugar de redirigir silenciosamente o reutilizar un objeto tomado de otra pantalla.

#### El formulario no recibe el espacio por ruta

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Rutas, parámetros y navegación entre secciones.**

**Ubicación:** `NuevaReservaScreen` en [lib/ui/reservas/ui/nueva_reserva_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/nueva_reserva_screen.dart), en la ruta `/reservar` de [lib/app_router.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/app_router.dart).

La ruta no contiene `:id`; el formulario elige el primer espacio por defecto y permite cambiarlo mediante un desplegable. Abrir el formulario directamente no puede recuperar el espacio solicitado ni hacer que el detalle llegue a la reserva del mismo espacio.

Esto contrasta con el requisito de que `/espacios/:id/reservar` reciba el identificador y consulte el modelo por repositorio.

**Sugerencia:** definir el recorrido reservado a un identificador de espacio y asegurar que el formulario muestre el mismo espacio al navegar desde el detalle o al abrir la ruta directamente.

#### Navegación de secciones parcialmente resuelta

**Prioridad: media. Tipo: comprobación pendiente. Criterio relacionado: Rutas, parámetros y navegación entre secciones.**

La navegación compartida preserva las ramas de la aplicación gracias a `StatefulShellRoute.indexedStack`, pero no se ha comprobado manualmente el detalle abierto, la posición de desplazamiento ni los cambios de formulario al alternar ramas.

Además, algunos botones emplean `context.push` o `context.go` desde pantallas que no parecen formar parte de la shell, lo que puede alterar la pila esperada. Conviene comprobar los recorridos con el navegador real y documentar cómo debe conservarse o descartarse un borrador al cambiar de sección.

### 2. Sesión, rutas protegidas y permisos

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Sesión, rutas protegidas y permisos de reservas (15 puntos).**

#### No existe sesión compartida ni protección de rutas

**Ubicación:** [lib/main.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/main.dart), [lib/app_router.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/app_router.dart), [lib/ui/acceso/ui/login_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/acceso/ui/login_screen.dart) y [lib/ui/perfil/ui/perfil_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/perfil/ui/perfil_screen.dart).

No se observa un ViewModel de sesión, un `refreshListenable` en el router ni reglas `redirect` para las rutas privadas. El acceso no establece una sesión, la pantalla permite entrar directamente al catálogo sin comprobar credenciales y perfil siempre muestra `DatosDemo.usuario`.

Esto permite mostrar información privada sin una sesión real y no permite recuperar el destino solicitado después de iniciar sesión.

**Sugerencia:** introducir una única sesión en memoria compartida por las pantallas privadas y hacer que el router vuelva a evaluar permisos al cambiarla. Catálogo y detalle público deben permanecer libres; formulario, revisión, Mis reservas, detalle de reserva y perfil deben exigir sesión.

#### Mis reservas no filtra por propietario

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Sesión, rutas protegidas y permisos de reservas.**

**Ubicación:** [lib/ui/reservas/ui/mis_reservas_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/mis_reservas_screen.dart), [lib/data/services/datos_demo.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/data/services/datos_demo.dart) y [lib/domain/models/reserva.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/domain/models/reserva.dart).

La pantalla muestra directamente todas las reservas de `DatosDemo.reservas`. El modelo `Reserva` tampoco contiene un identificador de usuario propietario. Por tanto, una cuenta nueva no tendría sus propias reservas ni podría mostrar un estado vacío correcto.

Esto expone datos ajenos y impide que cambiar de usuario sustituya correctamente perfil y reservas.

**Sugerencia:** atribuir cada reserva a su autor en el modelo/repositorio y filtrar en presentación o caso de uso por el usuario de sesión. Los estados vacío y «Reserva no disponible» deben ser explícitos y no revelar datos de otra cuenta.

#### Cierre de sesión no implementado

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Sesión, rutas protegidas y permisos de reservas y Diálogos de confirmación (10 puntos).**

No se observa una acción de cerrar sesión ni invalidación del estado privado. Si se añade más adelante, debe vaciar sesión y borradores, pedir confirmación y evitar que Atrás vuelva a contenido privado.

### 3. Formulario de acceso

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Formulario de acceso (10 puntos).**

**Ubicación:** [lib/ui/acceso/ui/login_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/acceso/ui/login_screen.dart).

La pantalla pide «Contraseña», pero el modelo de usuario no tiene contraseñas y la entrega exige nombre y correo. No usa `Form`, `GlobalKey`, `TextEditingController`, validadores ni un ViewModel. El campo disponible se representa con `CampoTexto`, que contiene `TextFormField` sin `validator`; el botón Entrar ejecuta directamente `context.go('/explorar')`.

Esto permite entrar sin credenciales válidas, no distingue nombre/correo incorrectos, no conserva el destino pendiente y no consulta el usuario registrado en el mismo repositorio.

**Sugerencia:** sustituir los campos por nombre y correo con etiquetas visibles y teclado de correo, añadir validaciones junto a los campos y delegar la comprobación de nombre y correo al repositorio. El resultado correcto debe iniciar una única sesión y recuperar el destino interno permitido.

Las acciones Limpiar y Exploración/Creación de cuenta también requieren ajustes: Limpiar debe borrar valores y errores con confirmación solo si hay cambios; Crear cuenta debe conservar el destino.

### 4. Formulario de registro

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Formulario de registro (10 puntos).**

**Ubicación:** [lib/ui/acceso/ui/register_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/acceso/ui/register_screen.dart).

La pantalla pide usuario, correo y contraseñas, pero no nombre y apellidos, confirmación del correo ni aceptación de condiciones. No usa `Form` ni validadores; el registro muestra un diálogo de éxito y siempre navega a login, sin crear realmente un `Usuario` en el repositorio.

Por ello no puede rechazar duplicados, comparar correos sin distinguir mayúsculas, mantener la cuenta para iniciar sesión o mostrar el mensaje oficial «Cuenta creada. Ya puedes iniciar sesión».

**Sugerencia:** construir el formulario con los campos exigidos, validar las reglas junto a cada campo y dar de alta una sola cuenta en el repositorio compartido con Acceso. El registro debe devolver a Acceso sin iniciar sesión y precargar nombre/correo conservando el destino protegido.

El botón Registrar puede producir varias interacciones; conviene impedir el alta doble y validar antes de cualquier diálogo.

### 5. Formulario de reserva, validaciones y precio

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Formulario de reserva, validaciones y precio (25 puntos).**

**Ubicación:** [lib/ui/reservas/ui/nueva_reserva_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/nueva_reserva_screen.dart).

El estado actual permite elegir entre espacios, pero no representa una solicitud completa: faltan actividad, asistentes, extras, información no editable del espacio seleccionado y desglose de precio. Tampoco usa `Form` ni una clave de formulario. Las únicas validaciones comprobadas son campos completos y salida posterior a entrada.

Los riesgos concretos incluyen:

- No se rechaza explícitamente una entrada pasada, horas con minutos no enteros, fin en otro día o una duración inferior a una hora, aunque parte de ello dependa de comprobar el estado recibido.
- La fecha de salida puede diferir de la fecha de entrada sin un error junto al campo.
- No se valida aforo ni enteros de asistentes.
- No existen actividades ni extras asociados al espacio, ni una única lógica de cálculo.
- `Espacio.precioPorHora` es `double` y `Reserva.precio` también es `double`; no hay una representación verificable en céntimos enteros ni un desglose actualizado.
- El botón Reservar solo muestra un `SnackBar` y no abre revisión ni confirma una reserva.

**Sugerencia:** revisar el formulario como una vista controlada por un ViewModel que consulte el espacio por identificador y gestione actividad, fecha, horarios, asistentes y extras. Los selectores pueden limitar valores, pero el ViewModel debe volver a validar el estado recibido y presentar errores junto a cada campo.

El cálculo debe producir duración, tarifa, alquiler, extras y total en céntimos enteros, sin presentar como válido un precio calculado a partir de datos inválidos. Extras desconocidos o duplicados deben rechazarse y el importe de asistentes no debe influir en el precio de los extras.

### 6. Revisión, confirmación y actualización de Mis reservas

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Revisión, confirmación y actualización de Mis reservas (15 puntos).**

**Ubicación:** [lib/app_router.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/app_router.dart), [lib/ui/reservas/ui/nueva_reserva_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/nueva_reserva_screen.dart) y [lib/ui/reservas/ui/mis_reservas_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/mis_reservas_screen.dart).

No existen pantalla de revisión ni confirmación con identificador de reserva. El botón actual no guarda ningún dato en `DatosDemo.reservas` ni asigna autor. Por tanto, no puede actualizar inmediatamente Mis reservas ni evitar envíos duplicados.

`DatosDemo.reservas` contiene tres reservas iniciales sin una relación verificable con el usuario de sesión, y la lista se declara como `List.unmodifiable`, lo que refuerza que no existe actualmente una operación de alta que pueda modificarla.

**Sugerencia:** separar la revisión de la confirmación, conservar el borrador válido al volver a editar y comprobar de nuevo sesión, espacio, datos e importe al confirmar. El repositorio debe crear una sola reserva con el autor de la sesión y devolver su identificador. Después, el recorrido debe abrir esa reserva por ruta y Mis reservas debe volver a consultar las reservas del usuario.

No se observa aún detalle propio de reserva, estado vacío ni manejo de reserva ajena/inexistente.

### 7. Diálogos de confirmación y coherencia de interacción

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: Diálogos de confirmación y coherencia de interacción (10 puntos).**

**Ubicación:** [lib/ui/acceso/ui/register_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/acceso/ui/register_screen.dart), campos de [lib/ui/acceso/ui/login_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/acceso/ui/login_screen.dart) y [lib/ui/reservas/ui/nueva_reserva_screen.dart](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/lib/ui/reservas/ui/nueva_reserva_screen.dart).

Solo se observa un diálogo al «completar» el registro; no se ha identificado `PopScope` ni confirmaciones para Limpiar, volver con cambios o cerrar sesión. El diálogo actual sirve para confirmar un registro ficticio y no expresa consecuencias de limpiar o abandonar datos.

Esto deja pérdidas silenciosas posibles y no cubre Atrás del sistema ni los cambios de sección que puedan descartar el borrador.

**Sugerencia:** diferenciar entre valores intactos y modificados y confirmar solo antes de descartar cambios o cerrar sesión. El diálogo debe tener acciones con el nombre de la consecuencia y aplicarse tanto a botones como a `PopScope`. Volver desde revisión a edición no debe requerir confirmación ni pérdida de valores.

## Organización de formularios y estado

### Falta la arquitectura ViewModel/repositorio requerida

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: impacto transversal en los siete criterios, sin criterio propio adicional.**

No se han encontrado directorios `view_models`, clases que extiendan `ChangeNotifier`, `ListenableBuilder`, repositorios ni objetos de sesión. Las pantallas acceden directamente a `DatosDemo`:

- catálogo y Mis reservas leen datos estáticos;
- perfil lee `DatosDemo.usuario`;
- nueva reserva lee `DatosDemo.espacios`;
- el router también consulta `DatosDemo.espacios`.

Los únicos datos que mutan son el estado local de widgets de reserva. No hay una instancia compartida de repositorios ni persistencia en memoria entre pantallas para usuarios y reservas nuevas.

**Sugerencia:** separar presentación, dominio y datos mediante repositorios únicos recibidos por constructor, ViewModels por funcionalidad y vistas que solo dibujen el estado y gestionen diálogos/navegación. Los ViewModels no deberían recibir `BuildContext`.

### Sincronización de controladores

**Prioridad: media. Tipo: comprobación pendiente y mejora recomendada. Criterio relacionado: organizacion técnica transversal.**

No se observan controladores preparados para precarga, edición, limpiar y liberar en `dispose` en acceso o registro, porque esos campos aún no tienen estado vinculado. En el formulario de reserva tampoco hay `TextEditingController` ni `Form`.

**Sugerencia:** al implementar los formularios, crear los controladores en `initState`, sincronizarlos con las operaciones del ViewModel y liberarlos en `dispose`, especialmente al volver desde revisión.

## Entrega y calidad técnica

### Documentación incompleta

**Prioridad: alta. Tipo: requisito incumplido. Criterio relacionado: calidad técnica de entrega; sin ponderación independiente.**

**Ubicación:** [README.md](/home/andreu/2DAM/Programacion-Apps/reservas_tardo/README.md).

El README solo describe el proyecto y la paleta de colores. No incluye:

- versión de Flutter/Dart utilizada;
- usuarios de demostración;
- mecanismo para abrir rutas directamente;
- política elegida para los borradores al cambiar de sección;
- justificación de avisos pendientes de `flutter analyze`.

**Sugerencia:** ampliar el README con esos datos sin mezclar instrucciones visuales con documentación funcional.

### Formato y análisis

**Prioridad: media. Tipo: comprobación realizada.**

- `flutter --version`: Flutter 3.47.5, canal stable; Dart 3.13.4.
- `flutter analyze`: finaliza sin errores ni avisos.
- `dart format --output=none --set-exit-if-changed lib`: no pasa en el estado actual; informa que 1 de 22 archivos cambiaría. No se ha aplicado formato ni se ha cambiado el código.
- No se han revisado carpetas `build/` ni `.dart_tool/` como posible contenido entregado. Tampoco se ha ejecutado la aplicación.

## Tabla breve de cobertura

| Criterio | Estado | Evidencia o limitación |
|---|---|---|
| Rutas y navegación | Incumplimiento observado + pendiente | `GoRouter` y shell existentes; faltan rutas de reserva/revisión/confirmación, página desconocida y protección. La navegación visual no se ha recorrido manualmente. |
| Sesión y permisos | Incumplimiento observado | No hay sesión ni `redirect`; Mis reservas muestra datos estáticos y perfil usa un usuario fijo. |
| Acceso | Incumplimiento observado | Solicita contraseña en vez de nombre/correo y entra directamente al catálogo sin validar ni consultar repositorio. |
| Registro | Incumplimiento observado | Solicita contraseñas y no crea usuarios ni valida confirmación/correo/condiciones. |
| Reserva y precio | Incumplimiento observado | Falta Form, validaciones completas, actividad, asistentes, extras y cálculo verificable; solo hay snackbar y selector. |
| Revisión y confirmación | Incumplimiento observado | No hay revisión, confirmación por identificador ni actualización del repositorio. |
| Diálogos | Incumplimiento observado | Solo hay un diálogo de registro ficticio; no hay confirmación de cambios ni `PopScope`. |
| Organización técnica | Incumplimiento observado | Sin ViewModels ni repositorios compartidos; pantallas acceden directamente a datos demo. |
| Calidad visual | Aspecto mejorable | La interfaz reutiliza paleta y componentes, pero se considera secundaria frente a los fallos funcionales. |
| Entrega/README | Incumplimiento observado | README incompleto para los requisitos documentales; analyze limpio y formato no conforme. |

## Cinco prioridades de mejora

1. Implementar primero la sesión compartida y las rutas protegidas, incluyendo destino pendiente y redirecciones permitidas.
2. Completar los formularios de acceso y registro con nombre/correo, validaciones, repositorio compartido y retorno seguro.
3. Reconstruir el formulario de reserva alrededor de un identificador de espacio y un ViewModel con validaciones, asistentes, extras y cálculo entero en céntimos.
4. Añadir revisión, confirmación y detalle de reserva por identificador, con guardado único en el repositorio y actualización inmediata de Mis reservas.
5. Añadir la política completa de confirmación y cambios sin guardar, junto con README, formato y documentación de rutas de desarrollo.

## Comprobaciones realizadas y limitaciones

Se ha consultado la estructura principal del proyecto, los archivos Dart de navegación, datos, modelos y pantallas, el README y las dependencias. Se han consultado las fuentes oficiales disponibles de entrega, rutas, formularios y ampliaciones.

No se pudo consultar la rúbrica completa de Aules en este entorno. Por ello, no se asignan niveles ni una nota global. Tampoco se han ejecutado recorridos manuales ni se ha revisado el resultado gráfico. Esta revisión distingue lo demostrado por el código de lo que queda pendiente de comprobación manual.

## Enlaces a fuentes utilizadas

- [Entrega 2](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/)
- [Rutas](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/rutas/)
- [Formularios](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/formularios/)
- [Ampliaciones](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/ampliaciones/)

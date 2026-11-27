# Informe de revisión — Reservas Tardos

> Este informe registra el estado encontrado durante la auditoría inicial. La
> implementación posterior cubrió las prioridades de arquitectura y recorrido
> de reserva; consulta «Estado tras la implementación» al final para distinguir
> esos cambios de las observaciones históricas.

**Fecha:** 27 de noviembre de 2026  
**Versión revisada:** directorio de trabajo limpio; `HEAD` observado: `ca6a588520ccca3bd0d99b4264df487445cf5084`. No se indicó qué commit corresponde a la entrega evaluable.  
**Alcance:** revisión estática del código y los recursos del directorio actual. No se modificó el código del proyecto ni se hizo una comprobación visual en un dispositivo.

## Alcance y fuentes

Se consultaron los [apuntes de Entrega 1](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/), sus secciones de [presentación](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/presentacion/), [dominio](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/dominio/) y [datos](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/datos/), además del [catálogo de componentes](https://jovisal1.github.io/ApuntesPMDM/widgets/configuracion-de-un-asistente-de-ia/el-proyecto-del-catalogo/), [ejemplo con datos](https://jovisal1.github.io/ApuntesPMDM/widgets/ejemplo-con-datos/) y la [guía de arquitectura de Flutter](https://docs.flutter.dev/app-architecture/guide). Las referencias complementarias fueron [Flutter architecture best practices](https://github.com/flutter/agent-plugins/blob/main/skills/flutter-apply-architecture-best-practices/SKILL.md) y [Flutter layout issues](https://github.com/flutter/agent-plugins/blob/main/skills/flutter-fix-layout-issues/SKILL.md).

En esta revisión se aplica el alcance explícito del encargo, que pide ViewModels para el estado y los datos de presentación. La página original de Entrega 1 indica que los ViewModels se incorporarán en entregas posteriores; esa diferencia de alcance debería tenerse presente al interpretar esta observación.

## Aspectos bien planteados

- Hay siete pantallas identificables y se usa `go_router` con una navegación inferior para explorar, reservar y consultar reservas.
- El catálogo contiene ocho espacios y sus tarjetas reutilizan [`EspacioTarjeta`](lib/ui/core/ui/espacio_tarjeta.dart). Las reservas reutilizan [`ReservaTarjeta`](lib/ui/core/ui/reserva_tarjeta.dart).
- Los modelos de dominio existentes tienen campos `final`; los datos de ejemplo reúnen el catálogo en un solo lugar y la colección de reservas está protegida frente a cambios externos.
- Los recursos de imágenes y fuentes son locales y están declarados en [`pubspec.yaml`](pubspec.yaml). No se encontraron directorios `build/` ni `.dart_tool/` versionados.
- `ProfileHeader` contempla nombres largos con una composición flexible; las pantallas con contenido vertical utilizan desplazamiento.

## Diagnóstico breve

La principal carencia estructural es que las vistas y el enrutador leen datos directamente de `DatosDemo`, no hay recorrido servicio–repositorio–dominio–ViewModel y el estado de la reserva se mantiene dentro de la pantalla. Además, varias pantallas existen pero solo cubren una parte del contenido requerido, especialmente el detalle, la solicitud de reserva y el perfil. Se recomienda priorizar el recorrido de datos y la continuidad de la reserva antes de pulir detalles menores.

## 1. Componentización

### Componentes compartidos acoplados a la navegación y ubicados fuera de las rutas acordadas

**Prioridad:** media  
**Tipo:** requisito incumplido  
**Ubicación:** [`EspacioTarjeta`](lib/ui/core/ui/espacio_tarjeta.dart), [`AppbarIcono`](lib/ui/components/generic/appbar_icono.dart), [`TextoApp`](lib/ui/components/generic/texto_app.dart) y [`CampoTexto`](lib/ui/components/login/campo_texto.dart).

**Observación:** `EspacioTarjeta` navega directamente a `/espacios/<id>` y `AppbarIcono` decide cómo volver y abre directamente `/perfil`. Son componentes reutilizados que combinan representación con destinos concretos. Además, `TextoApp` y `AppbarIcono` se comparten entre funcionalidades, pero están en `ui/components/generic/` en vez de `ui/core/ui/`; `CampoTexto`, usado por login y registro, está en `ui/components/login/`.

**Por qué importa:** los componentes compartidos deberían poder recibir los datos y acciones de su contexto sin conocer rutas específicas. La ubicación actual dificulta reconocer qué piezas son globales y cuáles pertenecen a acceso.

**Sugerencia:** mantener los componentes transversales bajo `ui/core/ui/`, ubicar los específicos de acceso bajo `ui/acceso/ui/` y hacer que las pantallas proporcionen las acciones de navegación a sus componentes.

**Resultado esperado:** las tarjetas, cabeceras y textos pueden reutilizarse en otros recorridos sin modificar su implementación ni heredar rutas no relacionadas.

### Repetición del estilo de AppBar y acción de detalle sin comportamiento

**Prioridad:** media  
**Tipo:** mejora recomendada  
**Ubicación:** [`Login`](lib/ui/acceso/ui/login_screen.dart), [`Register`](lib/ui/acceso/ui/register_screen.dart), [`UserProfile`](lib/ui/perfil/ui/perfil_screen.dart), [`AppbarIcono`](lib/ui/components/generic/appbar_icono.dart) y [`ReservaTarjeta`](lib/ui/core/ui/reserva_tarjeta.dart).

**Observación:** login, registro y perfil repiten propiedades de AppBar como color oscuro, fuente, tamaño y estilo del título; `AppbarIcono` aplica una variante del mismo patrón. En `ReservaTarjeta`, «Ver detalles ->» parece una acción, pero se representa como texto sin callback.

**Por qué importa:** las variaciones repetidas tienden a separarse visualmente y una etiqueta que parece interactiva crea una expectativa que la tarjeta no cumple.

**Sugerencia:** definir una única pieza de AppBar configurable para las diferencias reales de título, acción y retroceso; retirar la apariencia de acción de «Ver detalles» o proporcionar una acción cuando exista un destino.

**Resultado esperado:** las cabeceras equivalentes comparten presentación y las acciones visibles corresponden a comportamientos disponibles.

## 2. Arquitectura y ubicación de responsabilidades

### La fuente de datos está incorporada en una clase estática de dominio de demostración

**Prioridad:** alta  
**Tipo:** requisito incumplido  
**Ubicación:** [`DatosDemo`](lib/data/services/datos_demo.dart), [`app_router.dart`](lib/app_router.dart), [`EspaciosScreen`](lib/ui/espacios/ui/espacios_screen.dart), [`MisReservasScreen`](lib/ui/reservas/ui/mis_reservas_screen.dart) y [`UserProfile`](lib/ui/perfil/ui/perfil_screen.dart).

**Observación:** `DatosDemo` construye directamente objetos de dominio y las vistas leen sus listas y usuario estáticos. El enrutador también consulta `DatosDemo.espacios` para validar y resolver el identificador de una ruta. No hay DTO, servicio que proporcione esos DTO ni repositorio que los transforme y conserve.

**Por qué importa:** la separación de carpetas por sí sola no establece el flujo de datos requerido. Las vistas y el enrutador quedan ligados a una fuente concreta y el repositorio no puede actuar como referencia común para el catálogo, el detalle y las reservas.

**Sugerencia:** separar el suministro de datos ficticios en un servicio, convertirlos a modelos de dominio desde repositorios y conectar esas dependencias desde el punto de entrada. Resolver los espacios por identificador mediante esa fuente común, sin añadir persistencia ni servicios externos.

**Resultado esperado:** catálogo, detalle, perfil y reservas utilizan los mismos objetos y referencias, y cambiar los datos de ejemplo no requiere editar varias vistas.

## 3. ViewModels y recorrido de los datos

### Las pantallas no reciben datos ni estado desde ViewModels

**Prioridad:** alta  
**Tipo:** requisito incumplido según el alcance fijado para esta revisión  
**Ubicación:** [`EspaciosScreen`](lib/ui/espacios/ui/espacios_screen.dart), [`EspacioDetalleScreen`](lib/ui/espacios/ui/espacio_detalle_screen.dart), [`NuevaReservaScreen`](lib/ui/reservas/ui/nueva_reserva_screen.dart), [`MisReservasScreen`](lib/ui/reservas/ui/mis_reservas_screen.dart), [`UserProfile`](lib/ui/perfil/ui/perfil_screen.dart) y [`main.dart`](lib/main.dart).

**Observación:** no hay directorios ni clases ViewModel en el código de aplicación. Las vistas consultan `DatosDemo`; `NuevaReservaScreen` mantiene espacio, fecha y hora con `setState`, y `UserProfile` calcula directamente el número de reservas activas.

**Por qué importa:** los datos mostrados y el estado que afecta a varias partes de una pantalla no están encapsulados en el límite de presentación solicitado. En particular, el cálculo y las selecciones quedan dentro de widgets, y no existe un punto claro para exponer cambios de estado.

**Sugerencia:** introducir ViewModels por funcionalidad para las pantallas que presentan datos o mantienen selecciones; trasladarles las consultas y los valores derivados, y hacer que las vistas representen su estado y deleguen las acciones. Recibir los repositorios mediante constructores desde la composición de la aplicación.

**Resultado esperado:** los datos de usuario, catálogo y reservas, así como las selecciones de la solicitud, siguen un recorrido único y las vistas se limitan a presentarlos y componer componentes.

## 4. Nomenclatura

### Identificadores y nombres de pantalla mezclan idiomas y convenciones

**Prioridad:** media  
**Tipo:** mejora recomendada  
**Ubicación:** [`login_screen.dart`](lib/ui/acceso/ui/login_screen.dart), [`register_screen.dart`](lib/ui/acceso/ui/register_screen.dart), [`perfil_screen.dart`](lib/ui/perfil/ui/perfil_screen.dart), [`boton_perfil.dart`](lib/ui/core/ui/boton_perfil.dart), [`usuario.dart`](lib/domain/models/usuario.dart) y [`main.dart`](lib/main.dart).

**Observación:** conviven nombres en español e inglés: `EspacioDetalleScreen`, `MisReservasScreen`, `NuevaReservaScreen` y `CampoTexto` junto a `Login`, `Register`, `UserProfile` y `ButtonProfile`. El campo `email` también contrasta con el resto de identificadores del modelo en español. Además, `MaterialApp` conserva el título de plantilla `Flutter Demo`, distinto de `Reservas Tardos`.

**Por qué importa:** aunque varios nombres son válidos sintácticamente, el criterio mixto hace menos predecibles las búsquedas y el propósito de cada clase; el título de plantilla no identifica la aplicación.

**Sugerencia:** acordar un idioma para clases, miembros y carpetas, y aplicar de forma uniforme el sufijo de pantalla que muestran los apuntes. Hacer coincidir el título de aplicación con la identidad elegida.

**Resultado esperado:** los nombres expresan la función de cada tipo y las pantallas se reconocen de forma uniforme en rutas, imports y estructura.

## 5. Homogeneidad visual

### La paleta documentada y los colores usados no coinciden

**Prioridad:** media  
**Tipo:** requisito incumplido  
**Ubicación:** [`README.md`](README.md), [`main.dart`](lib/main.dart), [`main_navigation.dart`](lib/ui/core/ui/main_navigation.dart), [`campo_texto.dart`](lib/ui/components/login/campo_texto.dart) y [`texto_app.dart`](lib/ui/components/generic/texto_app.dart).

**Observación:** el README asigna `#120B0B` tanto a texto como a fondo, aunque las pantallas usan `#F2E8C7` como fondo. La paleta documenta `#5C5F93`, mientras que `CampoTexto` y un mensaje del registro usan `#5C5F9E`. La navegación inferior usa fondo blanco y `Colors.deepPurple`, mientras el resto de la interfaz utiliza crema, negro, verde y morado explícitos.

**Por qué importa:** las decisiones visuales equivalentes no comparten una referencia clara; la documentación no permite reproducir fielmente los colores que se ven en las pantallas.

**Sugerencia:** corregir la correspondencia de colores del README y reutilizar los tonos documentados en navegación, campos, botones y textos. Mantener el tema sencillo, sin necesidad de añadir un sistema global de estilos.

**Resultado esperado:** la paleta descrita coincide con la aplicada y los controles equivalentes conservan el mismo significado visual en todas las pantallas.

No se declara un problema de contraste medido: no se realizó comprobación visual ni medición de contraste.

## 6. Widgets, restricciones y composición

### El ancho fijo de los campos limita su adaptación

**Prioridad:** baja  
**Tipo:** riesgo deducido del código  
**Ubicación:** [`CampoTexto`](lib/ui/components/login/campo_texto.dart), utilizado en [`Login`](lib/ui/acceso/ui/login_screen.dart) y [`Register`](lib/ui/acceso/ui/register_screen.dart).

**Observación:** cada campo solicita un ancho fijo de 300 píxeles lógicos. Con el padding horizontal de 16 de las pantallas, hay 328 píxeles disponibles a 360 de ancho, por lo que el valor cabe en esa referencia; por debajo de 332 de ancho total, el ancho solicitado supera el área interior.

**Por qué importa:** el mismo formulario puede dejar de ajustarse en móviles más estrechos o con otras restricciones, pese a que sus listas permitan desplazamiento vertical.

**Sugerencia:** revisar el ancho del componente contra las restricciones que recibe y permitir que aproveche el espacio disponible, manteniendo un límite razonable cuando la pantalla sea amplia.

**Resultado esperado:** los campos conservan márgenes consistentes sin exceder el ancho de la pantalla.

No se confirmó ningún desbordamiento: esta observación es un riesgo deducido de las medidas del código, no un fallo visual reproducido.

## 7. Contenido, datos y recorridos relevantes

### El detalle del espacio muestra solo una parte de la ficha requerida

**Prioridad:** alta  
**Tipo:** requisito incumplido  
**Ubicación:** [`EspacioDetalleScreen`](lib/ui/espacios/ui/espacio_detalle_screen.dart) y [`Espacio`](lib/domain/models/espacio.dart).

**Observación:** el detalle presenta una imagen, nombre, zona, capacidad, descripción y precio. No hay galería con indicador, equipamiento, contacto local, horario o condiciones, web, disponibilidad semanal ni opiniones. El modelo tampoco contiene los datos necesarios para esas secciones.

**Por qué importa:** el detalle es uno de los recorridos principales de la entrega; la pantalla existe, pero no aporta la información ni las acciones mínimas descritas para consultar un espacio.

**Sugerencia:** completar el modelo y los datos ficticios del espacio con las relaciones necesarias y componer en el detalle sus secciones con componentes parametrizados. Mantener la navegación y el contenido ligados al espacio recibido, no a valores fijos de una sala.

**Resultado esperado:** abrir espacios distintos presenta sus propios datos, imágenes, disponibilidad y opiniones, y permite iniciar la reserva del espacio consultado.

### La solicitud no conserva el espacio del detalle ni presenta el desglose de confirmación

**Prioridad:** alta  
**Tipo:** requisito incumplido  
**Ubicación:** [`EspacioDetalleScreen`](lib/ui/espacios/ui/espacio_detalle_screen.dart), [`NuevaReservaScreen`](lib/ui/reservas/ui/nueva_reserva_screen.dart) y [`app_router.dart`](lib/app_router.dart).

**Observación:** el detalle no ofrece una acción para reservar. La pantalla de reserva se abre desde la pestaña general, selecciona inicialmente el primer espacio y permite cambiarlo mediante una lista. Recoge fecha y horas; al confirmar solo muestra un `SnackBar` con el nombre. No presenta actividad, asistentes, extras, contacto, importes parciales ni un resumen que conserve la selección.

**Por qué importa:** no existe un recorrido continuo desde el espacio consultado hasta una confirmación con los datos de esa solicitud. La notificación no permite revisar qué intervalo ni qué importe se estaría confirmando.

**Sugerencia:** conectar el detalle con la solicitud usando el espacio actual y mantener esa selección durante el recorrido. Completar la solicitud y el resumen con los campos y el desglose requeridos, conservando el comportamiento simulado y sin exigir persistencia.

**Resultado esperado:** se puede consultar un espacio, preparar su solicitud y llegar a una confirmación que representa el mismo espacio, horario y precio.

### El catálogo de reservas omite datos requeridos y el perfil no permite cerrar sesión

**Prioridad:** alta  
**Tipo:** requisito incumplido  
**Ubicación:** [`ReservaTarjeta`](lib/ui/core/ui/reserva_tarjeta.dart), [`MisReservasScreen`](lib/ui/reservas/ui/mis_reservas_screen.dart), [`UserProfile`](lib/ui/perfil/ui/perfil_screen.dart) y [`app_router.dart`](lib/app_router.dart).

**Observación:** las tarjetas de reserva muestran espacio, zona, día, horario y precio; no muestran actividad, asistentes, estado, extras ni contacto del local. El perfil muestra datos del usuario y dos botones deshabilitados para «Mis eventos» y «Configuración», pero no contiene preferencias, información de la aplicación ni acción para cerrar sesión. La configuración tampoco contiene una ruta de salida hacia login.

**Por qué importa:** la lista no distingue estados ni permite comprobar el desglose, y el recorrido de perfil y cierre de sesión requerido no está disponible.

**Sugerencia:** completar los datos de reserva y representarlos desde un modelo relacionado con el espacio y el usuario. En el perfil, incluir las secciones de preferencias e información de la aplicación y proporcionar una acción de salida que limpie la navegación; mantener deshabilitadas o retirar las acciones que aún no tengan destino.

**Resultado esperado:** se puede revisar qué se reservó, su estado y coste, y salir al acceso sin conservar las pantallas anteriores.

### Datos de ejemplo con precios no conciliables y reservas ya pasadas

**Prioridad:** alta  
**Tipo:** requisito incumplido  
**Ubicación:** [`DatosDemo`](lib/data/services/datos_demo.dart), [`Espacio`](lib/domain/models/espacio.dart), [`Reserva`](lib/domain/models/reserva.dart), [`ReservaTarjeta`](lib/ui/core/ui/reserva_tarjeta.dart) y [`UserProfile`](lib/ui/perfil/ui/perfil_screen.dart).

**Observación:** el catálogo utiliza `double` para `precioPorHora` y la reserva guarda un `double precio` sin indicar si es tarifa o total. Los ejemplos no concilian ambos valores: Sala Ágora cuesta 18 €/h, pero una reserva de una hora figura a 120 €; el Auditorio cuesta 120 €/h y una reserva de dos horas figura a 300 €. Además, Sala canvas cuesta 32,50 €/h, pero el detalle la formatea sin decimales y la mostraría como 33 €. Las tres reservas terminan el 21, 22 y 24 de noviembre de 2026; a fecha de revisión (27 de noviembre), `estaActiva` devuelve `false` para todas.

**Por qué importa:** los importes mostrados pueden contradecir la tarifa y duración, y el indicador de reservas activas refleja cero para estos datos, aunque se presenten como reservas de demostración.

**Sugerencia:** distinguir tarifa por hora, duración y total; conservar una precisión monetaria coherente con la guía y definir fechas de ejemplo que representen claramente el estado que se quiere mostrar. Aplicar el mismo criterio de formato en catálogo, detalle, solicitud y reserva.

**Resultado esperado:** el precio de cada reserva puede explicarse con los datos asociados y las etiquetas de actividad reflejan las fechas de los ejemplos.

### Login y registro no incluyen todo el contenido de acceso solicitado

**Prioridad:** media  
**Tipo:** requisito incumplido  
**Ubicación:** [`Login`](lib/ui/acceso/ui/login_screen.dart) y [`Register`](lib/ui/acceso/ui/register_screen.dart).

**Observación:** login presenta correo y contraseña, pero no las opciones sociales de demostración indicadas en la entrega. Registro solicita «Nombre de usuario» en lugar de nombre y apellidos.

**Por qué importa:** son contenidos concretos de las pantallas mínimas, independientes de implementar autenticación real o validaciones.

**Sugerencia:** revisar las etiquetas y los elementos visibles de esas dos pantallas contra los requisitos de contenido; no es necesario añadir autenticación real, validación de formularios ni conexión externa.

**Resultado esperado:** acceso y registro incluyen los controles y opciones de demostración descritos para esta entrega.

## 8. Organización y documentación

### El README no permite preparar ni documentar la entrega

**Prioridad:** media  
**Tipo:** requisito incumplido  
**Ubicación:** [`README.md`](README.md), [`pubspec.yaml`](pubspec.yaml) y `assets/`.

**Observación:** el README contiene una descripción breve y una paleta, pero no instrucciones de ejecución, versión de Flutter, datos de ejemplo ni fuentes de recursos. Tampoco se encontraron capturas de las pantallas de la entrega. El color de fondo documentado está escrito como `#120B0B`, igual que el color de texto, pese a que la aplicación usa un fondo crema.

**Por qué importa:** un tercero no puede reproducir con facilidad la ejecución ni contrastar la identidad visual y las pantallas entregadas.

**Sugerencia:** completar el README con versión de Flutter utilizada, pasos de ejecución, descripción de datos ficticios, fuentes de imágenes y capturas de las pantallas requeridas; corregir la paleta para que coincida con la interfaz.

**Resultado esperado:** la entrega se puede ejecutar y revisar con sus decisiones visuales y recursos documentados.

### Dependencia y recurso sin uso detectado

**Prioridad:** baja  
**Tipo:** comprobación pendiente  
**Ubicación:** [`pubspec.yaml`](pubspec.yaml) y `assets/images/wc.png`.

**Observación:** `google_fonts` está declarado, pero no se encontraron imports ni usos en el código de aplicación; `assets/images/wc.png` tampoco aparece referenciado.

**Por qué importa:** mantener elementos sin uso dificulta distinguir dependencias y recursos necesarios de restos de trabajo.

**Sugerencia:** confirmar si se reservan para una ampliación próxima; si no tienen uso previsto, retirarlos del manifiesto y del material de entrega.

**Resultado esperado:** dependencias y recursos incluidos corresponden a elementos utilizados o documentados.

## Cinco prioridades de mejora

1. Establecer el recorrido de datos mediante servicio, repositorios y ViewModels, con inyección desde el punto de entrada.
2. Conectar detalle, solicitud y confirmación conservando el espacio seleccionado y mostrando el desglose.
3. Completar los modelos y los datos asociados a espacios, reservas y contactos, y reconciliar tarifas, duración y totales.
4. Completar el contenido obligatorio de detalle, mis reservas y perfil, incluidos los recorridos de navegación y salida.
5. Unificar la ubicación y las responsabilidades de componentes, los nombres y los criterios visuales; después completar README y capturas.

## Comprobaciones realizadas

- `dart analyze`: **No issues found**.
- `flutter analyze`: no se obtuvo resultado; el servidor de análisis terminó con código 255 y un `FormatException` al interpretar un mensaje JSON incompleto del protocolo LSP. El resultado limpio de `dart analyze` es la comprobación estática alternativa; no se atribuye el fallo del servidor a errores del código fuente.
- Revisión de la estructura, fuentes Dart, manifiesto, README, referencias a recursos y estado del directorio de trabajo.

## Limitaciones y aspectos pendientes

- No se inspeccionó la interfaz en ejecución; los comentarios de distribución son riesgos deducidos del código, no desbordamientos reproducidos.
- No se indicó un hash de entrega. El hash de `HEAD` se incluye como referencia del estado observado y no afirma que sea el commit evaluable.
- La exigencia de ViewModels de este encargo difiere de la página de Entrega 1 consultada, que los sitúa en una fase posterior.

## Estado tras la implementación

- Los datos simulados se exponen como DTO y se convierten a dominio mediante
  repositorios; las pantallas reciben los repositorios desde el router.
- Catálogo, detalle, reserva, confirmación, mis reservas y perfil usan
  ViewModels. El recorrido conserva el espacio, valida los intervalos
  disponibles y calcula subtotales y total en céntimos.
- Una reserva confirmada se añade al repositorio en memoria para que aparezca
  en «Mis reservas» durante la sesión. No se añadió persistencia ni servicios
  externos.
- El login identifica la cuenta demo; el registro sigue simulado y advierte que
  no guarda datos. No hay autenticación real ni pagos.
- Los datos demo generan disponibilidad para siete días y las reservas de
  ejemplo usan tarifas coherentes. Solo hay una imagen local por espacio, así
  que no se fabricó contenido de galería.
- Verificación final: `dart analyze` sin incidencias y `flutter test` con todas
  las pruebas correctas. `flutter analyze` sigue limitado por el fallo de
  protocolo LSP descrito anteriormente.

## Fuentes

- [Apuntes PMDM — Entrega 1](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/)
- [Capa de presentación](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/presentacion/)
- [Capa de dominio](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/dominio/)
- [Capa de datos](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-1/datos/)
- [El proyecto del catálogo](https://jovisal1.github.io/ApuntesPMDM/widgets/configuracion-de-un-asistente-de-ia/el-proyecto-del-catalogo/)
- [Ejemplo con datos](https://jovisal1.github.io/ApuntesPMDM/widgets/ejemplo-con-datos/)
- [Guía de arquitectura de Flutter](https://docs.flutter.dev/app-architecture/guide)
- [Flutter architecture best practices](https://github.com/flutter/agent-plugins/blob/main/skills/flutter-apply-architecture-best-practices/SKILL.md)
- [Flutter layout issues](https://github.com/flutter/agent-plugins/blob/main/skills/flutter-fix-layout-issues/SKILL.md)

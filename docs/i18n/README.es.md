<div align="center">

<img src="../assets/icon-256.png" width="128" height="128" alt="Icono de Cakely">

# Cakely

**Descubre qué se está comiendo el disco de tu Mac y recupera el espacio.**

Un analizador de espacio en disco rápido y nativo para macOS: una lista de carpetas ordenada, un mapa de bloques y un gráfico circular, todo en una ventana tranquila.

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-111?logo=apple&logoColor=white)](#requisitos)
[![Apple Silicon + Intel](https://img.shields.io/badge/universal-Apple_Silicon_%7C_Intel-8AB4F8)](#requisitos)
[![Swift](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white)](#compilar-desde-el-código-fuente)
[![11 languages](https://img.shields.io/badge/languages-11-6FD3C4)](#idiomas)
[![Free](https://img.shields.io/badge/price-free-6FD3C4)](#)

[English](../../README.md) ·
[Русский](README.ru.md) ·
**Español** ·
[Français](README.fr.md) ·
[Deutsch](README.de.md) ·
[Português](README.pt-BR.md) ·
[简体中文](README.zh-Hans.md) ·
[日本語](README.ja.md) ·
[हिन्दी](README.hi.md) ·
[العربية](README.ar.md) ·
[עברית](README.he.md)

<img src="../screenshots/blocks.png" width="860" alt="Cakely mostrando una lista de carpetas y un mapa de bloques">

</div>

## Por qué Cakely

Tu disco está lleno y macOS dice «Datos del sistema: 200 GB». Cakely analiza un disco o cualquier carpeta en segundos y te muestra exactamente adónde ha ido el espacio, hasta el último archivo, sin pestañas, asistentes ni ventas adicionales.

- **Una ventana, tres vistas.** Arriba, las carpetas ordenadas por tamaño; abajo, un **mapa de bloques** o un **gráfico circular**. Arrastra el separador para dar más sitio a una u otra parte.
- **Un clic para entrar.** Haz clic en una carpeta de la lista, en un bloque o en un sector para abrirla. Cada fila ya muestra sus elementos más grandes, así que casi nunca abres nada a ciegas.
- **Sin ruido.** Cientos de archivos diminutos se agrupan en un solo bloque «N más» en lugar de una nube de puntitos ilegibles. Las cadenas de una sola carpeta, como `rust › target › release › deps`, se saltan automáticamente.
- **Limpia sin riesgo.** Pasa el puntero por una fila → *Trasladar a la Papelera*. Todo va a la Papelera, así que siempre puedes cambiar de idea.
- **Se abre al instante la próxima vez.** El último análisis de cada disco y carpeta se guarda en tu Mac, así que tras reiniciar ves el resultado enseguida y solo vuelves a analizar cuando quieres.
- **Cifras honestas.** Los enlaces físicos se cuentan una sola vez, los archivos dispersos según su uso real, los archivos de iCloud sin descargar aparecen marcados, las carpetas que macOS no nos deja leer se muestran con una pista sobre cómo dar acceso, y el espacio que nadie puede ver (sistema, instantáneas) se indica aparte.
- **Rápido.** Un analizador multihilo basado en `getattrlistbulk(2)`: una carpeta de inicio con millones de archivos en aproximadamente medio minuto.
- **A tu gusto.** Tema claro, oscuro o según el sistema, seis colores de acentuación y 11 idiomas. Sin cuenta, sin red, sin telemetría.

<div align="center">
<img src="../screenshots/pie.png" width="49%" alt="Vista de gráfico circular">
<img src="../screenshots/light.png" width="49%" alt="Tema claro">
</div>

## Descargar

Cakely es **gratis**: sin anuncios, sin suscripciones y sin compras dentro de la app.

Descarga `Cakely.dmg` desde la página de [Releases](../../../../releases): una sola versión universal para Apple Silicon e Intel. Si Cakely te ayudó a liberar espacio, puedes apoyar su desarrollo con una donación.

## Requisitos

- macOS 14 Sonoma o posterior
- Mac con Apple Silicon o Intel (binario universal)

## Idiomas

English, Русский, Español, Français, Deutsch, Português (Brasil), 简体中文, 日本語, हिन्दी, العربية, עברית.
Cakely usa el idioma de tu macOS; también puedes elegir uno en **Ajustes → Idioma**. El árabe y el hebreo se muestran de derecha a izquierda.

¿Has encontrado una traducción poco natural? Edita [`Prototype/Sources/Localizable.xcstrings`](../../Prototype/Sources/Localizable.xcstrings) y abre un pull request.

## Compilar desde el código fuente

```bash
brew install xcodegen
git clone https://github.com/danielkrinets/cakely.git
cd cakely/Prototype
xcodegen generate
open CakelyPrototype.xcodeproj   # or:
xcodebuild -project CakelyPrototype.xcodeproj -scheme Cakely -configuration Debug build
```

Crea el instalador universal (`Installer/Cakely.dmg`):

```bash
pip3 install dmgbuild
./Installer/build_dmg.sh
```

## Cómo funciona

| Parte | Archivo |
|---|---|
| Analizador: grupo de hilos sobre `getattrlistbulk(2)`, enlaces físicos sin duplicar, tamaños asignados, sin seguir enlaces simbólicos | [`Scanner.swift`](../../Prototype/Sources/Scanner.swift) |
| Modelo de árbol y formato | [`Models.swift`](../../Prototype/Sources/Models.swift) |
| Análisis guardados: formato binario compacto, comprimido con LZFSE | [`ScanStore.swift`](../../Prototype/Sources/ScanStore.swift) |
| Mapa de bloques: treemap «squarified», agrupación «N más» | [`TreemapView.swift`](../../Prototype/Sources/TreemapView.swift) |
| Gráfico circular: anillos concéntricos (sunburst) | [`SunburstView.swift`](../../Prototype/Sources/SunburstView.swift) |
| Lista de carpetas, barra de ruta, línea de estado | [`ExplorerView.swift`](../../Prototype/Sources/ExplorerView.swift) |
| Estado de la app, análisis, Papelera, marcadores del sandbox | [`AppModel.swift`](../../Prototype/Sources/AppModel.swift) |

Cakely se ejecuta en el App Sandbox. Solo lee lo que eliges en el selector de carpetas estándar de macOS y recuerda ese permiso con un marcador de ámbito de seguridad (security-scoped bookmark). Para analizar todo el disco de arranque, concede **Acceso total al disco** en Ajustes del Sistema → Privacidad y seguridad.

Las notas completas de investigación y arquitectura están en [`docs/phase-1-research-architecture.md`](../phase-1-research-architecture.md).

## Privacidad

Todo se queda en tu Mac. Cakely no hace peticiones de red, no tiene analíticas y no necesita ninguna cuenta. Los análisis guardados se almacenan en el contenedor propio de la app y puedes eliminarlos en **Ajustes → Datos**.

## Contribuir

Los informes de errores y los pull requests son bienvenidos, sobre todo traducciones y mejoras de accesibilidad. Por favor, mantén la interfaz sencilla: menos botones, palabras claras.

## Licencia

El código de Cakely es **visible, pero no es de código abierto**. Puedes leerlo y enviar contribuciones, pero no copiarlo, modificarlo, redistribuirlo ni publicar compilaciones propias. Todos los derechos reservados: consulta [LICENSE](../../LICENSE).

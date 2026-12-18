# 777: Turno de Noche

Juego de terror para celular ambientado en un kiosco 24 horas de Buenos Aires, con leyendas y creencias populares argentinas.

Ver el [documento de diseño](docs/diseno.md).

![Capturas del juego](docs/capturas.png)

## Qué hay hasta ahora (versión 0.1)

- Proyecto de **Godot 4.7** en vertical, listo para exportar a Android y iPhone.
- El kiosco en 3D estilo PS2: texturas (baldosas, azulejos, madera, pared con humedad), sombras, brillo en las luces y filtro VHS.
- La ventanita con reja que sube y baja, el cartel "777" que titila, mostrador, estantes y heladera.
- Afuera: vereda, farol, parada de colectivo, edificios con ventanas prendidas y una farmacia de turno.
- Una noche completa de prueba (00:00 a 06:00 en 8 minutos reales).
- Clientes animados que caminan hasta la ventanita, respiran, miran y hablan: 6 vecinos y 2 criaturas. La Dama de Blanco flota y titila; el Lobizón está encorvado, tiene ojos que brillan y rasguña la reja.
- Botones **Atender** / **No abrir**, el **Cuaderno** de la abuela con las reglas, y las protecciones (botellita de agua y cinta roja).
- Sustos con corte de luz, temblor de cámara, interferencia VHS y vibración del celular.

Todavía no tiene sonido. Los personajes están armados con piezas simples por código (`scripts/personaje.gd`); más adelante se pueden reemplazar por modelos hechos en Blender.

## Cómo probarlo en la computadora

1. Descargá Godot 4.7 (la versión común, no la ".NET") desde https://godotengine.org/download
2. Descargá este proyecto: en GitHub, botón verde **Code** → **Download ZIP**, y descomprimilo.
3. Abrí Godot, tocá **Importar**, elegí el archivo `project.godot` de la carpeta y abrilo.
4. Apretá **F5** (o el botón ▶ de arriba a la derecha) para jugar.

Con el mouse se simulan los toques del celular.

## Cómo probarlo en un celular Android

La forma más fácil es instalar **Godot Engine** desde Google Play (es el editor de Godot para Android), copiar la carpeta del proyecto al celular, importarla y darle ▶.

Para generar un archivo `.apk` instalable hay que configurar el Android SDK en Godot. Los pasos están en la documentación oficial: https://docs.godotengine.org/es/stable/tutorials/export/exporting_for_android.html

## Dónde está cada cosa

| Carpeta / archivo | Qué es |
|---|---|
| `escenas/kiosco.tscn` | La escena principal (el kiosco, la ventanita y la interfaz). |
| `scripts/kiosco.gd` | La lógica de la noche: reloj, clientes, decisiones y sustos. |
| `scripts/clientes.gd` | La lista de clientes y cómo se ve cada uno. Para sumar uno nuevo, copiá un bloque y cambiale los datos. |
| `scripts/personaje.gd` | Arma el cuerpo de cada personaje y lo anima (caminar, respirar, hablar, gestos). |
| `texturas/` | Las texturas del kiosco y la calle. |
| `shaders/vhs.gdshader` | El filtro VHS. |
| `export_presets.cfg` | Configuración para exportar a Android y iOS. |

Para probar más rápido, seleccioná el nodo `Kiosco` en la escena y bajá **Duracion Noche** (por ejemplo, a 60 segundos).

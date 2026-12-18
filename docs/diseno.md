# 777 — Documento de diseño (borrador)

Juego de terror para celular (Android y iPhone) ambientado en un kiosco 24 horas de Buenos Aires, inspirado en las leyendas y creencias populares argentinas.

## Idea en una frase

Heredás el kiosco "777" de tu abuela y atendés el turno de noche por la ventanita, siguiendo las reglas de su cuaderno para no dejar entrar lo que no es humano.

## Ambientación

- Kiosco 24 horas porteño: reja baja, ventanita de atención nocturna, cartel luminoso "777" que titila.
- Mostrador con alfajores, golosinas, cigarrillos, carga SUBE, heladera de bebidas.
- Radio AM de fondo (noticias, fútbol, interferencias que anticipan sucesos).
- Afuera: vereda, parada de colectivo, farol, esquina con poca luz.

## Ciclo de juego

1. **Empieza la noche** (unos 8 minutos de juego). Se lee la regla nueva del cuaderno.
2. **Llegan clientes** a la ventanita. Se observan detalles: manos, sombra, voz, qué piden, la hora, cómo pagan.
3. **Decisión:** atender, no abrir, o cumplir un ritual (dejar una ofrenda, apagar la luz, no mirar).
4. **Consecuencias:** errores generan sucesos (cortes de luz, mercadería tirada, golpes en la reja) y pueden terminar la noche.
5. **Amanecer:** se cobra, se reponen protecciones y se desbloquea la siguiente regla.

## Criaturas y reglas

| Criatura | Pistas | Regla del cuaderno |
|---|---|---|
| Lobizón | Viernes de luna llena, séptimo hijo varón, uñas largas, pide solo carne | No levantes la reja |
| Luz Mala | Luz que se mueve sola en la vereda | No salgas ni la mires fijo |
| Pombero | Silbidos sin nadie a la vista | Dejá un atado en la ventanita |
| El Familiar | Perro negro enorme en la parada | No le des de comer ni lo dejes entrar |
| Dama de Blanco | Mujer pálida que pregunta por la Recoleta, paga con billetes viejos | No aceptes su dinero |
| Viejo de la Bolsa | Bolsa que se mueve, pregunta por los chicos del barrio | No le vendas nada y cerrá la ventanita |

Las reglas exactas se ajustarán en las pruebas.

## Protecciones

- Botellitas de agua (Difunta Correa) y cinta roja (Gauchito Gil): se reponen entre noches y protegen una vez.
- Los santos populares se tratan con respeto: siempre ayudan, nunca son amenazas.

## Primera versión jugable

- 3 noches.
- Unos 10 tipos de cliente (4 o 5 no humanos).
- 2 finales.
- Juego en vertical, toques simples con una mano, vibración en los sustos, recomendación de auriculares.

## Estilo visual y sonoro

- Gráficos retro tipo PS1 (pocos polígonos, texturas pixeladas) con filtro VHS.
- Escena casi fija (vista desde detrás del mostrador hacia la ventanita).
- Sonido ambiente urbano nocturno: colectivos lejanos, perros, zumbido del cartel.

## Tecnología propuesta

- Motor: Godot (gratuito, exporta a Android y iOS).

## Pendiente de definir

- Logo y marca visual de "777".
- Subtítulo para las tiendas (por ejemplo "777: Turno de Noche"), así no se confunde con juegos de casino.
- Confirmar el motor.

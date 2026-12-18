class_name Clientes
## Lista de clientes que pueden llegar a la ventanita.
##
## Para agregar un cliente nuevo, copiá uno de los bloques y cambiale los datos.
## - "humano": true si es un vecino normal, false si es una criatura.
## - "pista": lo que ves y escuchás (tiene que dar una pista si no es humano).
## - "pedido": lo que pide.
## - "precio": lo que ganás si lo atendés (solo humanos).
## - "aspecto": cómo se ve el personaje (ver scripts/personaje.gd):
##   colores de piel, remera, pantalón y pelo, peinado, accesorio y altura.
## - "si_atendes": qué pasa si atendés a una criatura.
## - "si_no_abris": qué pasa si no abrís.

const HUMANOS := [
	{
		"nombre": "Vecino del 4° B",
		"humano": true,
		"pista": "Un señor en pantuflas y campera de River. Bosteza.",
		"pedido": "—¿Me das un alfajor de chocolate y una Coca chica?",
		"precio": 2500,
		"aspecto": {"piel": Color(0.85, 0.68, 0.55), "remera": Color(0.85, 0.85, 0.85), "pantalon": Color(0.2, 0.2, 0.25), "pelo": Color(0.6, 0.6, 0.6), "peinado": "corto", "accesorio": "ninguno", "altura": 0.97},
		"si_no_abris": "Golpea el vidrio, putea bajito y se va a la estación de servicio.",
	},
	{
		"nombre": "Colectivero",
		"humano": true,
		"pista": "Un colectivero con la camisa celeste del 60. Mira el reloj.",
		"pedido": "—Cargame mil en la SUBE, que me tengo que ir.",
		"precio": 1000,
		"aspecto": {"piel": Color(0.7, 0.52, 0.4), "remera": Color(0.55, 0.7, 0.85), "pantalon": Color(0.12, 0.13, 0.2), "pelo": Color(0.1, 0.07, 0.05), "peinado": "corto", "accesorio": "ninguno", "altura": 1.03},
		"si_no_abris": "—¡Dale, flaco! —grita, y sale corriendo para la parada.",
	},
	{
		"nombre": "Estudiante",
		"humano": true,
		"pista": "Una piba con mochila y apuntes en la mano. Tiene ojeras.",
		"pedido": "—¿Tenés un café de máquina y unas Tita?",
		"precio": 1800,
		"aspecto": {"piel": Color(0.82, 0.64, 0.52), "remera": Color(0.45, 0.2, 0.35), "pantalon": Color(0.2, 0.25, 0.4), "pelo": Color(0.3, 0.15, 0.08), "peinado": "largo", "accesorio": "mochila", "color_accesorio": Color(0.15, 0.3, 0.2), "altura": 0.93},
		"si_no_abris": "Suspira y se va mirando el celular.",
	},
	{
		"nombre": "Enfermera",
		"humano": true,
		"pista": "Una mujer con ambo verde del hospital. Paga con el celular.",
		"pedido": "—Un agua sin gas y un paquete de galletitas, por favor.",
		"precio": 2000,
		"aspecto": {"piel": Color(0.6, 0.43, 0.33), "remera": Color(0.25, 0.55, 0.45), "pantalon": Color(0.25, 0.55, 0.45), "pelo": Color(0.08, 0.05, 0.04), "peinado": "largo", "accesorio": "ninguno", "altura": 0.95},
		"si_no_abris": "—Bueno... —dice cansada, y sigue caminando.",
	},
	{
		"nombre": "Delivery",
		"humano": true,
		"pista": "Un chico con casco y mochila de delivery. La moto quedó en marcha.",
		"pedido": "—¿Me vendés un Speed y un turrón?",
		"precio": 2200,
		"aspecto": {"piel": Color(0.72, 0.55, 0.42), "remera": Color(0.9, 0.45, 0.1), "pantalon": Color(0.1, 0.1, 0.12), "pelo": Color(0.1, 0.07, 0.05), "peinado": "corto", "accesorio": "casco", "color_accesorio": Color(0.12, 0.12, 0.14), "altura": 1.0},
		"si_no_abris": "Arranca la moto y se pierde en la esquina.",
	},
	{
		"nombre": "Taxista",
		"humano": true,
		"pista": "Un taxista de bigote. Se escucha la radio del auto con el partido.",
		"pedido": "—Dame unos chicles y una Fanta, maestro.",
		"precio": 1700,
		"aspecto": {"piel": Color(0.78, 0.6, 0.47), "remera": Color(0.85, 0.8, 0.3), "pantalon": Color(0.25, 0.22, 0.18), "pelo": Color(0.15, 0.12, 0.1), "peinado": "corto", "accesorio": "gorra", "color_accesorio": Color(0.1, 0.1, 0.1), "altura": 1.0},
		"si_no_abris": "Toca bocina dos veces y se va.",
	},
]

const CRIATURAS := [
	{
		"nombre": "Dama de Blanco",
		"humano": false,
		"pista": "Una mujer muy pálida, de vestido blanco antiguo. Te ofrece un billete de un millón de australes.",
		"pedido": "—Disculpe, joven... ¿para dónde queda la Recoleta?",
		"precio": 0,
		"aspecto": {"tipo": "dama", "altura": 0.97},
		"si_atendes": "Aceptás el billete. Hace frío de golpe y la luz se apaga. Cuando vuelve, ella ya no está... pero el billete sigue en tu mano, mojado.",
		"si_no_abris": "Te mira sin parpadear. Cuando volvés a mirar, la vereda está vacía y huele a flores.",
	},
	{
		"nombre": "Lobizón",
		"humano": false,
		"pista": "Un hombre muy peludo, encorvado. Las uñas le raspan el vidrio. Hay luna llena.",
		"pedido": "—Carne. Solo carne. ¿Tenés?",
		"precio": 0,
		"aspecto": {"tipo": "lobizon", "altura": 1.08},
		"si_atendes": "Apenas levantás la reja, mete el brazo y tira todo el exhibidor. Un aullido te deja los oídos zumbando.",
		"si_no_abris": "Gruñe contra la reja y se aleja en cuatro patas hacia la plaza.",
	},
]

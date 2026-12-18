extends Control
## Escena principal: el kiosco 777 visto desde atrás del mostrador.
##
## Maneja el reloj de la noche, los clientes que llegan a la ventanita,
## las decisiones del jugador (atender / no abrir) y las consecuencias.

## Cuántos segundos reales dura la noche (8 minutos = 480).
## Bajalo a 60 para probar más rápido.
@export var duracion_noche := 480.0
## Hora a la que empieza y termina el turno.
const HORA_INICIO := 0
const HORA_FIN := 6
## Cada cuántos segundos (mínimo y máximo) llega un cliente.
@export var espera_min := 14.0
@export var espera_max := 24.0
## Probabilidad de que el próximo cliente sea una criatura.
@export var chance_criatura := 0.3

const POS_VENTANITA := Vector3(0, 0, -1.7)
const POS_ENTRA := Vector3(-3.0, 0, -2.2)
const POS_SALE := Vector3(3.0, 0, -2.2)
const RENGLON_ABIERTA := 2.2
const RENGLON_CERRADA := 1.4

var tiempo := 0.0
var plata := 0
var protecciones := ["Botellita de agua", "Cinta roja"]
var cliente_actual: Dictionary = {}
var espera := 6.0
var ventanita_abierta := false
var ocupado := false
var noche_terminada := false
var luz_tubo_base := 1.0
var cartel_base := 1.0

@onready var reja: Node3D = %Reja
@onready var cliente: Personaje = %Cliente
@onready var luz_tubo: OmniLight3D = %LuzTubo
@onready var luz_cartel: OmniLight3D = %LuzCartel
@onready var cartel: Label3D = %Cartel
@onready var camara: Camera3D = %Camara
@onready var filtro: ShaderMaterial = %Pantalla.material
@onready var label_hora: Label = %Hora
@onready var label_estado: Label = %Estado
@onready var texto: Label = %Texto
@onready var boton_atender: Button = %Atender
@onready var boton_no_abrir: Button = %NoAbrir
@onready var boton_ventanita: Button = %Ventanita
@onready var cuaderno: Control = %Cuaderno
@onready var fin: Control = %Fin
@onready var fin_texto: Label = %FinTexto


func _ready() -> void:
	randomize()
	luz_tubo_base = luz_tubo.light_energy
	cartel_base = luz_cartel.light_energy
	cliente.visible = false
	cliente.position = POS_ENTRA
	reja.position.y = RENGLON_CERRADA
	%Atender.pressed.connect(_on_atender)
	%NoAbrir.pressed.connect(_on_no_abrir)
	%Ventanita.pressed.connect(_on_ventanita)
	%AbrirCuaderno.pressed.connect(func(): cuaderno.visible = true)
	%CerrarCuaderno.pressed.connect(_on_cerrar_cuaderno)
	%JugarOtraVez.pressed.connect(func(): get_tree().reload_current_scene())
	fin.visible = false
	# Al empezar, se lee el cuaderno de la abuela.
	cuaderno.visible = true
	texto.text = "Noche 1. La vereda está vacía. El cartel zumba.\nLeé el cuaderno de la abuela antes de abrir."
	_actualizar_hud()
	_actualizar_botones()


func _process(delta: float) -> void:
	_parpadeo_luces()
	if noche_terminada or cuaderno.visible:
		return

	tiempo += delta
	_actualizar_hud()

	if tiempo >= duracion_noche and cliente_actual.is_empty() and not ocupado:
		_amanecer()
		return

	if cliente_actual.is_empty() and not ocupado and tiempo < duracion_noche:
		espera -= delta
		if espera <= 0.0:
			_llega_cliente()


# --- Reloj y HUD -------------------------------------------------------------

func _hora_texto() -> String:
	var t := clampf(tiempo / duracion_noche, 0.0, 1.0)
	var minutos := int(t * (HORA_FIN - HORA_INICIO) * 60.0)
	return "%02d:%02d" % [HORA_INICIO + minutos / 60, minutos % 60]


func _actualizar_hud() -> void:
	label_hora.text = "NOCHE 1   %s" % _hora_texto()
	var prot := ", ".join(protecciones) if protecciones.size() > 0 else "ninguna"
	label_estado.text = "Caja: $%d\nProtecciones: %s" % [plata, prot]


func _actualizar_botones() -> void:
	var hay_cliente := not cliente_actual.is_empty()
	boton_atender.disabled = not hay_cliente or ocupado
	boton_no_abrir.disabled = not hay_cliente or ocupado
	boton_ventanita.disabled = ocupado
	boton_ventanita.text = "Bajar reja" if ventanita_abierta else "Subir reja"


# --- Clientes ----------------------------------------------------------------

func _llega_cliente() -> void:
	var lista: Array = Clientes.CRIATURAS if randf() < chance_criatura else Clientes.HUMANOS
	cliente_actual = lista.pick_random()
	cliente.configurar(cliente_actual["aspecto"])
	cliente.position = POS_ENTRA
	cliente.visible = true
	ocupado = true
	_actualizar_botones()
	cliente.mirar_hacia(POS_VENTANITA - POS_ENTRA, 0.0)
	cliente.caminar()
	var tw := create_tween()
	tw.tween_property(cliente, "position", POS_VENTANITA, 3.0)
	await tw.finished
	cliente.mirar_hacia(Vector3.BACK)
	cliente.hablar()
	ocupado = false
	texto.text = "%s\n%s" % [cliente_actual["pista"], cliente_actual["pedido"]]
	_actualizar_botones()


func _se_va_cliente() -> void:
	cliente.mirar_hacia(POS_SALE - POS_VENTANITA)
	cliente.caminar()
	var tw := create_tween()
	tw.tween_property(cliente, "position", POS_SALE, 2.8)
	await tw.finished
	cliente.quedarse_quieto()
	cliente.visible = false
	cliente_actual = {}
	espera = randf_range(espera_min, espera_max)


# --- Decisiones --------------------------------------------------------------

func _on_atender() -> void:
	if cliente_actual.is_empty() or ocupado:
		return
	ocupado = true
	_actualizar_botones()
	await _mover_reja(true)
	if cliente_actual["humano"]:
		plata += cliente_actual["precio"]
		texto.text = "Le cobrás. +$%d\n—Gracias, buenas noches." % cliente_actual["precio"]
		cliente.hablar(1.2)
		await get_tree().create_timer(1.2).timeout
		await _se_va_cliente()
	else:
		texto.text = cliente_actual["si_atendes"]
		cliente.hablar(1.0)
		await get_tree().create_timer(1.0).timeout
		await _suceso()
		await _se_va_cliente()
		if not _usar_proteccion():
			return
	await _mover_reja(false)
	ocupado = false
	_actualizar_hud()
	_actualizar_botones()


func _on_no_abrir() -> void:
	if cliente_actual.is_empty() or ocupado:
		return
	ocupado = true
	_actualizar_botones()
	if ventanita_abierta:
		await _mover_reja(false)
	texto.text = cliente_actual["si_no_abris"]
	if not cliente_actual["humano"]:
		texto.text += "\nHiciste bien en hacerle caso al cuaderno."
	await get_tree().create_timer(1.0).timeout
	await _se_va_cliente()
	ocupado = false
	_actualizar_botones()


func _on_cerrar_cuaderno() -> void:
	cuaderno.visible = false
	%CerrarCuaderno.text = "Cerrar"


func _on_ventanita() -> void:
	if ocupado:
		return
	ocupado = true
	_actualizar_botones()
	await _mover_reja(not ventanita_abierta)
	ocupado = false
	_actualizar_botones()


func _mover_reja(abrir: bool) -> void:
	if abrir == ventanita_abierta:
		return
	ventanita_abierta = abrir
	var tw := create_tween().set_trans(Tween.TRANS_QUAD)
	tw.tween_property(reja, "position:y", RENGLON_ABIERTA if abrir else RENGLON_CERRADA, 0.6)
	await tw.finished


## Gasta una protección. Devuelve false si no quedaba ninguna (se termina la noche).
func _usar_proteccion() -> bool:
	if protecciones.is_empty():
		_perder()
		return false
	var usada: String = protecciones.pop_front()
	texto.text += "\nLa %s te protegió esta vez. Ya no la tenés." % usada.to_lower()
	_actualizar_hud()
	return true


# --- Sustos ------------------------------------------------------------------

func _suceso() -> void:
	Input.vibrate_handheld(400)
	cliente.brillar_ojos(8.0)
	if cliente_actual.get("aspecto", {}).get("tipo") == "lobizon":
		# Se tira contra la ventanita.
		var salto := create_tween()
		salto.tween_property(cliente, "position:z", POS_VENTANITA.z + 0.45, 0.15)
		salto.tween_property(cliente, "position:z", POS_VENTANITA.z, 0.5)
	filtro.set_shader_parameter("interferencia", 1.0)
	var tw := create_tween()
	for i in 6:
		tw.tween_property(camara, "h_offset", randf_range(-0.06, 0.06), 0.05)
	tw.tween_property(camara, "h_offset", 0.0, 0.05)
	# Corte de luz.
	luz_tubo.visible = false
	luz_cartel.visible = false
	cartel.visible = false
	await get_tree().create_timer(1.5).timeout
	cliente.brillar_ojos(3.0)
	if cliente_actual.get("aspecto", {}).get("tipo") == "dama":
		cliente.visible = false  # Cuando vuelve la luz, ya no está.
	luz_tubo.visible = true
	luz_cartel.visible = true
	cartel.visible = true
	var tw2 := create_tween()
	tw2.tween_method(func(v): filtro.set_shader_parameter("interferencia", v), 1.0, 0.0, 1.0)


func _parpadeo_luces() -> void:
	if not luz_tubo.visible:
		return
	# El tubo fluorescente y el cartel titilan de vez en cuando.
	luz_tubo.light_energy = luz_tubo_base * (0.25 if randf() < 0.01 else 1.0)
	var apagado := randf() < 0.02
	luz_cartel.light_energy = 0.1 if apagado else cartel_base
	cartel.modulate.a = 0.25 if apagado else 1.0


# --- Final de la noche -------------------------------------------------------

func _amanecer() -> void:
	noche_terminada = true
	_mover_reja(false)
	fin_texto.text = "06:00. Amaneció.\n\nSobreviviste la primera noche.\nCaja: $%d" % plata
	fin.visible = true


func _perder() -> void:
	noche_terminada = true
	ocupado = true
	Input.vibrate_handheld(800)
	fin_texto.text = "No te quedaban protecciones.\n\nLa noche se terminó a las %s.\nLa abuela te lo había advertido." % _hora_texto()
	fin.visible = true

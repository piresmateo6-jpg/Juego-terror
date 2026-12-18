@tool
class_name Personaje
extends Node3D
## Personaje armado con piezas simples (cabeza, torso, brazos y piernas)
## y animado por código: caminar, respirar, hablar y gestos especiales.
##
## El aspecto se define con un diccionario (ver scripts/clientes.gd):
##   "tipo": "persona", "dama" o "lobizon"
##   "piel", "remera", "pantalon", "pelo", "zapatos": colores
##   "peinado": "corto", "largo" o "pelado"
##   "accesorio": "ninguno", "gorra", "casco", "mochila"
##   "altura": 1.0 = normal

enum Estado { QUIETO, CAMINANDO, HABLANDO }

var estado := Estado.QUIETO
var datos: Dictionary = {}

var _fase := 0.0
var _tiempo := 0.0
var _hablar_hasta := 0.0
var _gesto := 0.0  # 0..1, gesto especial (rasguñar, flotar)

# Articulaciones (pivotes) que se animan.
var _cadera: Node3D
var _torso: Node3D
var _cabeza: Node3D
var _hombro_i: Node3D
var _hombro_d: Node3D
var _codo_i: Node3D
var _codo_d: Node3D
var _muslo_i: Node3D
var _muslo_d: Node3D
var _rodilla_i: Node3D
var _rodilla_d: Node3D
var _ojos: Array[MeshInstance3D] = []
var _materiales: Array[StandardMaterial3D] = []

const DATOS_EJEMPLO := {
	"tipo": "persona",
	"piel": Color(0.78, 0.6, 0.48),
	"remera": Color(0.2, 0.25, 0.4),
	"pantalon": Color(0.15, 0.15, 0.18),
	"pelo": Color(0.12, 0.08, 0.05),
	"peinado": "corto",
	"accesorio": "ninguno",
	"altura": 1.0,
}


func _ready() -> void:
	if datos.is_empty():
		configurar(DATOS_EJEMPLO)


## Arma el cuerpo de nuevo con el aspecto indicado.
func configurar(nuevos: Dictionary) -> void:
	datos = DATOS_EJEMPLO.duplicate()
	datos.merge(nuevos, true)
	for hijo in get_children():
		hijo.queue_free()
	_ojos.clear()
	_materiales.clear()
	_tiempo = 0.0
	scale = Vector3.ONE * float(datos["altura"])
	match datos["tipo"]:
		"lobizon":
			_armar_lobizon()
		"dama":
			_armar_dama()
		_:
			_armar_persona()


func caminar() -> void:
	estado = Estado.CAMINANDO


func quedarse_quieto() -> void:
	estado = Estado.QUIETO


## Mueve la cabeza como si hablara durante unos segundos.
func hablar(segundos := 2.5) -> void:
	estado = Estado.HABLANDO
	_hablar_hasta = _tiempo + segundos


## Gira el cuerpo para mirar en una dirección del plano (x, z).
func mirar_hacia(direccion: Vector3, duracion := 0.35) -> void:
	var angulo := atan2(direccion.x, direccion.z)
	var tw := create_tween()
	tw.tween_property(self, "rotation:y", angulo, duracion)


## Para los sustos: los ojos brillan más.
func brillar_ojos(intensidad: float) -> void:
	for o in _ojos:
		var m := o.material_override as StandardMaterial3D
		if m and m.emission_enabled:
			m.emission_energy_multiplier = intensidad


# --- Construcción ------------------------------------------------------------

func _mat(color: Color, rugosidad := 0.8, emision := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rugosidad
	if emision > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emision
	_materiales.append(m)
	return m


func _pivote(padre: Node3D, nombre: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nombre
	n.position = pos
	padre.add_child(n)
	return n


func _capsula(padre: Node3D, radio: float, largo: float, mat: Material, hacia_abajo := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = radio
	c.height = maxf(largo, radio * 2.0)
	c.radial_segments = 12
	c.rings = 4
	mi.mesh = c
	mi.material_override = mat
	mi.position = Vector3(0, -largo / 2.0 if hacia_abajo else largo / 2.0, 0)
	padre.add_child(mi)
	return mi


func _esfera(padre: Node3D, radio: float, pos: Vector3, mat: Material, escala := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = radio
	s.height = radio * 2.0
	s.radial_segments = 14
	s.rings = 8
	mi.mesh = s
	mi.material_override = mat
	mi.position = pos
	mi.scale = escala
	padre.add_child(mi)
	return mi


func _caja(padre: Node3D, tam: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = tam
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	padre.add_child(mi)
	return mi


func _cono(padre: Node3D, arriba: float, abajo: float, alto: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = arriba
	c.bottom_radius = abajo
	c.height = alto
	c.radial_segments = 16
	mi.mesh = c
	mi.material_override = mat
	mi.position = pos
	padre.add_child(mi)
	return mi


## Esqueleto básico: cadera, torso, cabeza, brazos y piernas.
func _armar_cuerpo(piel: Material, arriba: Material, abajo: Material, zapatos: Material, ancho := 1.0, con_piernas := true) -> void:
	_cadera = _pivote(self, "Cadera", Vector3(0, 0.95, 0))
	_torso = _pivote(_cadera, "Torso", Vector3.ZERO)
	# Pecho y panza.
	_esfera(_torso, 0.2, Vector3(0, 0.32, 0), arriba, Vector3(1.05 * ancho, 1.45, 0.72))
	_esfera(_torso, 0.17, Vector3(0, 0.08, 0), arriba, Vector3(1.0 * ancho, 0.9, 0.75))
	# Cuello y cabeza.
	_capsula(_torso, 0.05, 0.12, piel, false).position.y = 0.55
	_cabeza = _pivote(_torso, "Cabeza", Vector3(0, 0.62, 0))
	_esfera(_cabeza, 0.115, Vector3(0, 0.1, 0), piel, Vector3(0.9, 1.08, 0.98))
	_esfera(_cabeza, 0.02, Vector3(0, 0.08, 0.11), piel)  # nariz
	_caja(_cabeza, Vector3(0.05, 0.008, 0.01), Vector3(0, 0.035, 0.1), _mat(Color(0.25, 0.08, 0.08)))  # boca
	for lado in [-1, 1]:
		_caja(_cabeza, Vector3(0.045, 0.01, 0.01), Vector3(0.04 * lado, 0.148, 0.1), _mat(Color(0.1, 0.07, 0.05)))  # cejas
	for lado in [-1, 1]:
		var ojo := _esfera(_cabeza, 0.015, Vector3(0.04 * lado, 0.12, 0.095), _mat(Color(0.05, 0.05, 0.05), 0.2))
		_ojos.append(ojo)
	# Brazos.
	_hombro_i = _pivote(_torso, "HombroI", Vector3(-0.22 * ancho, 0.47, 0))
	_hombro_d = _pivote(_torso, "HombroD", Vector3(0.22 * ancho, 0.47, 0))
	for h in [_hombro_i, _hombro_d]:
		_capsula(h, 0.055, 0.3, arriba)
	_codo_i = _pivote(_hombro_i, "CodoI", Vector3(0, -0.3, 0))
	_codo_d = _pivote(_hombro_d, "CodoD", Vector3(0, -0.3, 0))
	for c in [_codo_i, _codo_d]:
		_capsula(c, 0.045, 0.26, piel)
		_esfera(c, 0.05, Vector3(0, -0.29, 0), piel, Vector3(0.8, 1.1, 0.6))
	# Piernas.
	_muslo_i = _pivote(_cadera, "MusloI", Vector3(-0.1, 0, 0))
	_muslo_d = _pivote(_cadera, "MusloD", Vector3(0.1, 0, 0))
	_rodilla_i = _pivote(_muslo_i, "RodillaI", Vector3(0, -0.45, 0))
	_rodilla_d = _pivote(_muslo_d, "RodillaD", Vector3(0, -0.45, 0))
	if con_piernas:
		for m in [_muslo_i, _muslo_d]:
			_capsula(m, 0.075, 0.47, abajo)
		for r in [_rodilla_i, _rodilla_d]:
			_capsula(r, 0.06, 0.45, abajo)
			_caja(r, Vector3(0.11, 0.07, 0.24), Vector3(0, -0.47, 0.05), zapatos)


func _armar_persona() -> void:
	var piel := _mat(datos["piel"], 0.6)
	var remera := _mat(datos["remera"])
	var pantalon := _mat(datos["pantalon"])
	var pelo := _mat(datos["pelo"], 0.9)
	var zapatos := _mat(datos.get("zapatos", Color(0.08, 0.07, 0.07)), 0.5)
	_armar_cuerpo(piel, remera, pantalon, zapatos)
	match datos["peinado"]:
		"corto":
			_esfera(_cabeza, 0.12, Vector3(0, 0.15, -0.015), pelo, Vector3(0.95, 0.75, 1.0))
		"largo":
			_esfera(_cabeza, 0.125, Vector3(0, 0.14, -0.02), pelo, Vector3(0.98, 0.85, 1.02))
			_caja(_cabeza, Vector3(0.22, 0.3, 0.06), Vector3(0, -0.02, -0.09), pelo)
	match datos["accesorio"]:
		"gorra":
			var g := _mat(datos.get("color_accesorio", Color(0.6, 0.1, 0.1)))
			_esfera(_cabeza, 0.122, Vector3(0, 0.16, 0), g, Vector3(1.0, 0.6, 1.0))
			_caja(_cabeza, Vector3(0.17, 0.015, 0.12), Vector3(0, 0.15, 0.14), g)
		"casco":
			var c := _mat(datos.get("color_accesorio", Color(0.1, 0.1, 0.1)), 0.25)
			_esfera(_cabeza, 0.16, Vector3(0, 0.12, 0), c, Vector3(1.0, 1.05, 1.08))
			_caja(_cabeza, Vector3(0.2, 0.07, 0.02), Vector3(0, 0.12, 0.165), _mat(Color(0.3, 0.4, 0.5), 0.1))
		"mochila":
			var mo := _mat(datos.get("color_accesorio", Color(0.15, 0.4, 0.2)))
			_caja(_torso, Vector3(0.3, 0.38, 0.18), Vector3(0, 0.3, -0.2), mo)


func _armar_dama() -> void:
	var piel := _mat(Color(0.92, 0.92, 0.95), 0.3, 0.25)
	var vestido := _mat(Color(0.95, 0.95, 0.97), 0.6, 0.35)
	var pelo := _mat(Color(0.05, 0.04, 0.04), 0.9)
	for m in _materiales:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_armar_cuerpo(piel, vestido, vestido, vestido, 0.85, false)
	# Vestido largo hasta el piso, sin pies.
	_cono(_cadera, 0.17, 0.42, 0.95, Vector3(0, -0.45, 0), vestido)
	# Pelo largo y negro.
	_esfera(_cabeza, 0.125, Vector3(0, 0.14, -0.02), pelo, Vector3(0.98, 0.9, 1.02))
	_caja(_cabeza, Vector3(0.24, 0.5, 0.06), Vector3(0, -0.1, -0.09), pelo)
	# Ojos oscuros y hundidos.
	for o in _ojos:
		o.material_override = _mat(Color(0.0, 0.0, 0.0), 0.1)
		o.scale = Vector3(1.6, 1.0, 1.0)


func _armar_lobizon() -> void:
	var pelaje := _mat(Color(0.2, 0.15, 0.1), 1.0)
	var piel := _mat(Color(0.35, 0.26, 0.2), 0.9)
	var ropa := _mat(Color(0.18, 0.2, 0.17), 0.95)
	var garra := _mat(Color(0.85, 0.82, 0.7), 0.3)
	_armar_cuerpo(pelaje, ropa, ropa, piel, 1.25)
	# Hocico, orejas y pelo de lobo.
	_caja(_cabeza, Vector3(0.09, 0.08, 0.14), Vector3(0, 0.06, 0.13), pelaje)
	_esfera(_cabeza, 0.025, Vector3(0, 0.09, 0.2), _mat(Color(0.02, 0.02, 0.02), 0.2))
	for lado in [-1, 1]:
		_caja(_cabeza, Vector3(0.05, 0.12, 0.03), Vector3(0.08 * lado, 0.24, -0.01), pelaje, Vector3(0, 0, -0.3 * lado))
	_esfera(_cabeza, 0.13, Vector3(0, 0.12, -0.04), pelaje, Vector3(1.05, 0.95, 1.05))
	_esfera(_torso, 0.18, Vector3(0, 0.5, -0.08), pelaje, Vector3(1.15, 0.45, 0.9))
	# Ojos amarillos que brillan.
	for o in _ojos:
		o.material_override = _mat(Color(1.0, 0.8, 0.1), 0.2, 3.0)
	# Garras.
	for c in [_codo_i, _codo_d]:
		for k in 3:
			_caja(c, Vector3(0.012, 0.07, 0.012), Vector3(-0.025 + k * 0.025, -0.36, 0.02), garra, Vector3(0.3, 0, 0))


# --- Animación ---------------------------------------------------------------

func _process(delta: float) -> void:
	if _cadera == null:
		return
	_tiempo += delta
	if estado == Estado.HABLANDO and _tiempo > _hablar_hasta:
		estado = Estado.QUIETO

	var tipo: String = datos.get("tipo", "persona")
	var respirar := sin(_tiempo * (3.2 if tipo == "lobizon" else 1.8))

	# Valores base (postura).
	var encorvado := 0.45 if tipo == "lobizon" else 0.0
	_torso.rotation = Vector3(encorvado + respirar * 0.015, 0, 0)
	_torso.scale = Vector3(1.0 + respirar * 0.012, 1.0, 1.0 + respirar * 0.02)
	_cabeza.rotation = Vector3(-encorvado * 0.8, sin(_tiempo * 0.5) * 0.25, 0)
	_cadera.position.y = 0.95
	var brazo := 0.0
	var pierna := 0.0
	var rodilla_i := 0.0
	var rodilla_d := 0.0

	match estado:
		Estado.CAMINANDO:
			_fase += delta * (5.0 if tipo == "lobizon" else 6.5)
			pierna = sin(_fase) * 0.55
			rodilla_i = maxf(0.0, sin(_fase + 1.6)) * 0.9
			rodilla_d = maxf(0.0, sin(_fase + 1.6 + PI)) * 0.9
			brazo = sin(_fase) * 0.45
			_cadera.position.y = 0.95 + absf(cos(_fase)) * 0.035 - 0.02
			_cabeza.rotation.y = 0.0
		Estado.HABLANDO:
			_cabeza.rotation.x += sin(_tiempo * 9.0) * 0.06
			_cabeza.rotation.y = sin(_tiempo * 1.3) * 0.1
			_hombro_d.rotation.x = -0.5 + sin(_tiempo * 4.0) * 0.15

	_muslo_i.rotation.x = pierna
	_muslo_d.rotation.x = -pierna
	_rodilla_i.rotation.x = rodilla_i
	_rodilla_d.rotation.x = rodilla_d
	_hombro_i.rotation = Vector3(-brazo, 0, -0.08)
	if estado != Estado.HABLANDO:
		_hombro_d.rotation = Vector3(brazo, 0, 0.08)
	else:
		_hombro_d.rotation.z = 0.08
	_codo_i.rotation.x = -0.25 - absf(brazo) * 0.3
	_codo_d.rotation.x = -0.25 - absf(brazo) * 0.3

	match tipo:
		"dama":
			_animar_dama()
		"lobizon":
			_animar_lobizon(respirar)


func _animar_dama() -> void:
	# No camina: flota y titila.
	_muslo_i.rotation.x = 0.0
	_muslo_d.rotation.x = 0.0
	_cadera.position.y = 1.0 + sin(_tiempo * 1.5) * 0.03
	_hombro_i.rotation = Vector3(0.05, 0, -0.05)
	_hombro_d.rotation = Vector3(0.05, 0, 0.05)
	_codo_i.rotation.x = -0.1
	_codo_d.rotation.x = -0.1
	var alfa := 0.82 + sin(_tiempo * 7.0) * 0.06
	if randf() < 0.015:
		alfa = 0.3
	for m in _materiales:
		if m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
			m.albedo_color.a = alfa
	if estado != Estado.CAMINANDO:
		# Te mira fijo, con la cabeza apenas ladeada.
		_cabeza.rotation = Vector3(0.05, 0, 0.18)


func _animar_lobizon(respirar: float) -> void:
	_cabeza.rotation.x += respirar * 0.05
	if estado == Estado.QUIETO:
		# Cada tanto rasguña la reja con una mano.
		var ciclo := fmod(_tiempo, 4.0)
		_gesto = clampf(sin(ciclo / 1.5 * PI), 0.0, 1.0) if ciclo < 1.5 else 0.0
		_hombro_d.rotation.x = -1.4 * _gesto + sin(_tiempo * 14.0) * 0.12 * _gesto
		_codo_d.rotation.x = -0.6 * _gesto - 0.25

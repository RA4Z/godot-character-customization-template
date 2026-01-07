extends CharacterBody3D

const SPEED = 1.5             # Velocidade de caminhada
const JUMP_VELOCITY = 2.5
const ROTATION_SPEED = 10.0
const DECELERATION = 4.0      # QUANTO MENOR, MAIS ELE DESLIZA (tente 2.0 se quiser deslizar mais)
const MOUSE_SENSITIVITY = 0.002

@onready var visuals: Node3D = $Visuals
@onready var anim_player = $AnimationPlayer
@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera_vertical: Node3D = $CameraPivot/CameraVertical
@onready var cabelo_slot: Node3D = $Visuals/Skeleton3D/HeadBone/Hair

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var view_direction = camera_pivot.global_transform.basis
	var direction := (view_direction * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		# Se houver input, define a velocidade máxima
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# Rotação suave
		var target_rotation = atan2(direction.x, direction.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_rotation, delta * ROTATION_SPEED)
	else:
		# LÓGICA DE DESLIZE:
		# Reduz a velocidade gradualmente até zero usando DECELERATION
		velocity.x = move_toward(velocity.x, 0, DECELERATION * delta)
		velocity.z = move_toward(velocity.z, 0, DECELERATION * delta)

	move_and_slide()
	_update_animations(input_dir)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_vertical.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera_vertical.rotation.x = clamp(camera_vertical.rotation.x, deg_to_rad(-45), deg_to_rad(45))

func _update_animations(input_dir):
	if not is_on_floor():
		return
	
	# Caso 1: Jogador está apertando botões de movimento
	if input_dir.length() > 0:
		if anim_player.current_animation != "Female/walking":
			anim_player.play("Female/walking", 0.3)
	
	# Caso 2: Jogador soltou os botões
	else:
		# Se a animação ainda era 'walking', significa que ele acabou de parar
		if anim_player.current_animation == "Female/walking":
			anim_player.play("Female/stop_walk", 0.2)
		
		# Se a animação de parar terminou OU a velocidade está quase zero:
		var speed_current = Vector2(velocity.x, velocity.z).length()
		
		if anim_player.current_animation == "Female/stop_walk":
			# Aguarda a animação de parada chegar perto do fim para trocar para idle
			if not anim_player.is_playing() or speed_current < 0.1:
				anim_player.play("Female/idle", 0.5)
		
		# Caso de segurança: se não estiver tocando nada, toca idle
		elif anim_player.current_animation != "Female/idle":
			anim_player.play("Female/idle", 0.5)

func change_hair(hair_name: String):
	for child in cabelo_slot.get_children():
		child.queue_free()

		var caminho = "res://customization/design/hair" + hair_name + ".tscn"
		var nova_cena_cabelo = load(caminho)

		if nova_cena_cabelo:
			var instancia = nova_cena_cabelo.instantiate()
			cabelo_slot.add_child(instancia)

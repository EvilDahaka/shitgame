extends Node3D

const MOVE_SPEED := 7.0
const ATTACK_RANGE := 3.0
var hp := 100
var mana := 60
var gold := 0
var xp := 0
var player: CharacterBody3D
var enemies: Array[CharacterBody3D] = []
var hud: CanvasLayer
var status_label: Label
var message_label: Label
var attack_cooldown := 0.0

func _ready() -> void:
    _make_world()
    _make_player()
    _make_enemies()
    _make_hud()
    _update_hud()

func _process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    _update_camera()

func _physics_process(_delta: float) -> void:
    if not is_instance_valid(player):
        return
    var input := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    var direction := Vector3(input.x, 0, input.y).normalized()
    player.velocity.x = direction.x * MOVE_SPEED
    player.velocity.z = direction.z * MOVE_SPEED
    player.velocity.y -= 24.0 * get_physics_process_delta_time()
    if player.is_on_floor():
        player.velocity.y = 0
    player.move_and_slide()
    if direction.length() > 0.1:
        player.look_at(player.global_position + direction, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("attack"):
        _melee_attack()
    elif event.is_action_pressed("spell"):
        _cast_spell()
    elif event.is_action_pressed("heal"):
        if hp < 100:
            hp = mini(100, hp + 30)
            _show_message("Випито зілля здоров'я")
            _update_hud()

func _make_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color("172235")
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color("b9c9e8")
    environment.ambient_light_energy = 0.75
    env.environment = environment
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-55, -35, 0)
    sun.light_energy = 1.5
    add_child(sun)
    var floor_body := StaticBody3D.new()
    var floor_mesh := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(100, 100)
    floor_mesh.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("42634b")
    mat.roughness = 1.0
    floor_mesh.material_override = mat
    floor_body.add_child(floor_mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(100, 0.3, 100)
    collision.shape = shape
    collision.position.y = -0.15
    floor_body.add_child(collision)
    add_child(floor_body)
    for i in range(24):
        var tree := MeshInstance3D.new()
        var trunk := CylinderMesh.new()
        trunk.top_radius = 0.18
        trunk.bottom_radius = 0.28
        trunk.height = 1.6
        tree.mesh = trunk
        tree.position = Vector3(randf_range(-18,18), 0.8, randf_range(-18,18))
        var tm := StandardMaterial3D.new()
        tm.albedo_color = Color("694b35")
        tree.material_override = tm
        add_child(tree)
        var crown := MeshInstance3D.new()
        var cm := SphereMesh.new()
        cm.radius = 1.0
        cm.height = 1.8
        crown.mesh = cm
        crown.position = tree.position + Vector3(0,1.2,0)
        var green := StandardMaterial3D.new()
        green.albedo_color = Color("397b50")
        crown.material_override = green
        add_child(crown)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Hero"
    player.position = Vector3(0, 1, 0)
    var body := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.8
    body.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color("e6b34f")
    body.material_override = material
    player.add_child(body)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.48
    capsule.height = 1.8
    collision.shape = capsule
    player.add_child(collision)
    add_child(player)
    var camera := Camera3D.new()
    camera.name = "Camera3D"
    camera.position = Vector3(0, 13, 11)
    camera.rotation_degrees = Vector3(-48, 0, 0)
    camera.current = true
    player.add_child(camera)

func _make_enemies() -> void:
    for i in range(7):
        var enemy := CharacterBody3D.new()
        enemy.name = "Mossling_%d" % i
        enemy.position = Vector3(randf_range(-10,10), 0.75, randf_range(-10,10))
        var visual := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.65
        sphere.height = 1.3
        visual.mesh = sphere
        var material := StandardMaterial3D.new()
        material.albedo_color = Color("79b65b")
        visual.material_override = material
        enemy.add_child(visual)
        var collision := CollisionShape3D.new()
        var shape := SphereShape3D.new()
        shape.radius = 0.65
        collision.shape = shape
        enemy.add_child(collision)
        add_child(enemy)
        enemies.append(enemy)

func _update_camera() -> void:
    if is_instance_valid(player):
        var camera := player.get_node_or_null("Camera3D") as Camera3D
        if camera:
            camera.global_position = player.global_position + Vector3(0, 13, 11)
            camera.look_at(player.global_position, Vector3.UP)

func _melee_attack() -> void:
    if attack_cooldown > 0:
        return
    attack_cooldown = 0.45
    for enemy in enemies:
        if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) <= ATTACK_RANGE:
            _defeat_enemy(enemy)
            _show_message("Удар! +10 досвіду")
            return
    _show_message("Немає ворога поруч")

func _cast_spell() -> void:
    if mana < 15:
        _show_message("Недостатньо мани")
        return
    mana -= 15
    var target: CharacterBody3D
    var best := 6.0
    for enemy in enemies:
        if is_instance_valid(enemy):
            var distance := player.global_position.distance_to(enemy.global_position)
            if distance < best:
                best = distance
                target = enemy
    if target:
        _defeat_enemy(target)
        _show_message("Таємна блискавка! +10 досвіду")
    else:
        _show_message("Закляття випущено")
    _update_hud()

func _defeat_enemy(enemy: CharacterBody3D) -> void:
    enemies.erase(enemy)
    enemy.queue_free()
    xp += 10
    gold += randi_range(2, 8)
    _update_hud()

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(330, 112)
    hud.add_child(panel)
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.055, 0.065, 0.09, 0.92)
    style.border_color = Color("c89a45")
    style.set_border_width_all(3)
    style.set_corner_radius_all(8)
    panel.add_theme_stylebox_override("panel", style)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 7)
    panel.add_child(column)
    var title := Label.new()
    title.text = "LEGENDS OF THE FALLEN KINGDOM"
    title.add_theme_color_override("font_color", Color("f1c66c"))
    title.add_theme_font_size_override("font_size", 17)
    column.add_child(title)
    status_label = Label.new()
    status_label.add_theme_color_override("font_color", Color("eeeeee"))
    column.add_child(status_label)
    var help := Label.new()
    help.text = "WASD — рух   ЛКМ / Space — удар   Q — магія   H — зілля"
    help.add_theme_font_size_override("font_size", 12)
    help.add_theme_color_override("font_color", Color("c8d0dc"))
    column.add_child(help)
    message_label = Label.new()
    message_label.position = Vector2(18, 145)
    message_label.add_theme_color_override("font_color", Color("ffe08a"))
    hud.add_child(message_label)
    _bind_keys()

func _bind_keys() -> void:
    _add_key("move_forward", KEY_W)
    _add_key("move_back", KEY_S)
    _add_key("move_left", KEY_A)
    _add_key("move_right", KEY_D)
    _add_key("attack", KEY_SPACE)
    _add_key("spell", KEY_Q)
    _add_key("heal", KEY_H)

func _add_key(action: String, key: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = key
    InputMap.action_add_event(action, event)

func _update_hud() -> void:
    if is_instance_valid(status_label):
        status_label.text = "Здоров'я: %d/100    Мана: %d/60\nЗолото: %d    Досвід: %d    Ворогів: %d" % [hp, mana, gold, xp, enemies.size()]

func _show_message(value: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = value

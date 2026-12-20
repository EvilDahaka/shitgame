extends Node3D

const KNIGHT = preload("res://assets/characters/knight.glb")
const SKELETON = preload("res://assets/characters/skeleton.glb")
const SLIME = preload("res://assets/characters/slime.glb")

var hero: Node3D
var hero_anim: AnimationPlayer
var enemies: Array[Node3D] = []
var hp := 100.0
var mana := 70.0
var gold := 0
var xp := 0
var attack_cd := 0.0
var ui: CanvasLayer
var status: Label
var camera: Camera3D

func _ready() -> void:
    _build_world()
    _spawn_hero()
    _spawn_enemy(SKELETON, Vector3(3,0,1))
    _spawn_enemy(SLIME, Vector3(-3,0,-2))
    _spawn_enemy(SKELETON, Vector3(5,0,-5))
    _build_camera()
    _build_hud()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var we := Environment.new()
    we.background_mode = Environment.BG_SKY
    we.sky = Sky.new()
    we.sky.sky_material = ProceduralSkyMaterial.new()
    we.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    we.ambient_light_color = Color(0.72, 0.79, 0.88)
    we.ambient_light_energy = 0.8
    we.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = we
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48,-35,0)
    sun.light_energy = 1.4
    sun.shadow_enabled = true
    add_child(sun)
    var ground := MeshInstance3D.new()
    var plane := PlaneMesh.new()
    plane.size = Vector2(42,42)
    ground.mesh = plane
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.24,0.43,0.22)
    mat.roughness = 1.0
    ground.material_override = mat
    add_child(ground)
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    for i in range(38):
        var x := rng.randf_range(-19,19)
        var z := rng.randf_range(-19,19)
        if Vector2(x,z).length() < 5.5:
            continue
        var tree_scene := load("res://assets/environment/FBX/CommonTree_1.fbx") if i % 3 != 0 else load("res://assets/environment/FBX/Pine_1.fbx")
        if tree_scene:
            var tree: Node3D = tree_scene.instantiate() as Node3D
            tree.position = Vector3(x,0,z)
            tree.scale = Vector3.ONE * rng.randf_range(0.8,1.35)
            add_child(tree)
    for i in range(28):
        var x := rng.randf_range(-16,16)
        var z := rng.randf_range(-16,16)
        if Vector2(x,z).length() < 4.0:
            continue
        var bush_scene := load("res://assets/environment/FBX/Bush_Common.fbx")
        if bush_scene:
            var bush: Node3D = bush_scene.instantiate() as Node3D
            bush.position = Vector3(x,0,z)
            bush.scale = Vector3.ONE * rng.randf_range(0.7,1.3)
            add_child(bush)

func _spawn_hero() -> void:
    hero = KNIGHT.instantiate()
    hero.position = Vector3.ZERO
    add_child(hero)
    hero_anim = _find_animation_player(hero)
    _play_anim(hero_anim, "knight_idle_loop")

func _spawn_enemy(scene: PackedScene, pos: Vector3) -> void:
    var enemy := scene.instantiate() as Node3D
    enemy.position = pos
    enemy.set_meta("hp", 45.0)
    enemy.set_meta("attack_timer", 0.0)
    add_child(enemy)
    enemies.append(enemy)

func _find_animation_player(n: Node) -> AnimationPlayer:
    if n is AnimationPlayer:
        return n
    for c in n.get_children():
        var found := _find_animation_player(c)
        if found:
            return found
    return null

func _play_anim(player: AnimationPlayer, anim: String) -> void:
    if player and player.has_animation(anim) and player.current_animation != anim:
        player.play(anim)

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0,13,11)
    camera.rotation_degrees = Vector3(-48,0,0)
    camera.current = true
    camera.fov = 48
    add_child(camera)

func _process(delta: float) -> void:
    if not is_instance_valid(hero):
        return
    attack_cd = maxf(0.0, attack_cd - delta)
    _move_hero(delta)
    _update_enemies(delta)
    camera.position = hero.position + Vector3(0,13,11)
    camera.look_at(hero.position + Vector3(0,0.7,0), Vector3.UP)
    status.text = "HP  %d / 100     MANA  %d / 70     GOLD  %d     XP  %d" % [int(hp),int(mana),gold,xp]

func _move_hero(delta: float) -> void:
    var dir := Vector3.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): dir.z -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): dir.z += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): dir.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir.x += 1
    if dir.length() > 0.1:
        dir = dir.normalized()
        hero.position += dir * 5.2 * delta
        hero.rotation.y = atan2(dir.x,dir.z)
        _play_anim(hero_anim,"knight_run_loop")
    else:
        _play_anim(hero_anim,"knight_idle_loop")
    hero.position.x = clampf(hero.position.x,-19,19)
    hero.position.z = clampf(hero.position.z,-19,19)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _attack()
    if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
        _attack()
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        get_tree().quit()

func _attack() -> void:
    if attack_cd > 0: return
    attack_cd = 0.55
    _play_anim(hero_anim,"knight_attack_loop")
    var target: Node3D
    var best := 3.5
    for enemy in enemies:
        if is_instance_valid(enemy):
            var d := hero.global_position.distance_to(enemy.global_position)
            if d < best:
                best = d
                target = enemy
    if target:
        var left := float(target.get_meta("hp")) - 25.0
        target.set_meta("hp",left)
        var anim := _find_animation_player(target)
        _play_anim(anim,"skeleton_warrior_hit" if target.scene_file_path.contains("skeleton") else "slime_hit")
        if left <= 0:
            _play_anim(anim,"skeleton_warrior_death" if target.scene_file_path.contains("skeleton") else "slime_death")
            target.queue_free()
            gold += 5
            xp += 20

func _update_enemies(delta: float) -> void:
    for enemy in enemies:
        if not is_instance_valid(enemy): continue
        var to_hero := hero.global_position - enemy.global_position
        var dist := to_hero.length()
        var anim := _find_animation_player(enemy)
        if dist > 1.8:
            var dir := to_hero.normalized()
            enemy.position += dir * 1.35 * delta
            enemy.rotation.y = atan2(dir.x,dir.z)
            _play_anim(anim,"skeleton_warrior_run_loop" if enemy.scene_file_path.contains("skeleton") else "slime_run_loop")
        elif dist < 1.8:
            var t := float(enemy.get_meta("attack_timer")) - delta
            if t <= 0:
                hp = maxf(0, hp - 7)
                t = 1.7
            enemy.set_meta("attack_timer",t)
            _play_anim(anim,"skeleton_warrior_attack" if enemy.scene_file_path.contains("skeleton") else "slime_attack")

func _build_hud() -> void:
    ui = CanvasLayer.new()
    add_child(ui)
    var top := Panel.new()
    top.position = Vector2(330,18)
    top.size = Vector2(940,58)
    top.add_theme_stylebox_override("panel",_panel_style(Color(0.055,0.035,0.025,0.94)))
    ui.add_child(top)
    status = Label.new()
    status.position = Vector2(24,17)
    status.add_theme_font_size_override("font_size",22)
    status.add_theme_color_override("font_color",Color(1.0,0.82,0.43))
    top.add_child(status)
    var bottom := Panel.new()
    bottom.position = Vector2(300,780)
    bottom.size = Vector2(1000,100)
    bottom.add_theme_stylebox_override("panel",_panel_style(Color(0.055,0.035,0.025,0.96)))
    ui.add_child(bottom)
    var actions := Label.new()
    actions.text = "  [LMB] SWORD STRIKE     [SPACE] ATTACK     [W A S D] MOVE     [ESC] EXIT"
    actions.position = Vector2(28,34)
    actions.add_theme_font_size_override("font_size",21)
    actions.add_theme_color_override("font_color",Color(0.95,0.78,0.48))
    bottom.add_child(actions)
    var title := Label.new()
    title.text = "LEGENDS OF THE FALLEN KINGDOM"
    title.position = Vector2(30,24)
    title.add_theme_font_size_override("font_size",25)
    title.add_theme_color_override("font_color",Color(1.0,0.78,0.36))
    ui.add_child(title)
    var hint := Label.new()
    hint.text = "THE WHISPERING WOODS  •  FIRST EXPEDITION"
    hint.position = Vector2(32,58)
    hint.add_theme_font_size_override("font_size",15)
    hint.add_theme_color_override("font_color",Color(0.83,0.86,0.72))
    ui.add_child(hint)

func _panel_style(color: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.border_color = Color(0.65,0.40,0.13)
    s.set_border_width_all(3)
    s.set_corner_radius_all(12)
    s.shadow_color = Color(0,0,0,0.55)
    s.shadow_size = 8
    return s

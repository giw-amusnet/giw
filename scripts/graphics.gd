extends Node
## Autoload "Graphics": the graphics quality, Low / Medium / High, chosen with the Graphics button in the main menu
## and the pause menu and kept in user://settings.cfg. The first run picks Low on an integrated GPU, Medium otherwise.
## - High: the game as it was made.
## - Medium: looks the same, costs less. The sun's shadows reach 30 m (not across the whole yard while you're
##   indoors) in two cascades on a 2048 map; grass, particles and small props cast none; ambient occlusion
##   (SSAO/SSIL) at half resolution; a smaller volumetric-fog grid; plainer glow upscaling.
## - Low: for integrated GPUs. As Medium, plus: shadows reach 20 m; no SSAO, SSIL or glow; plain distance fog in
##   place of volumetric fog; the 3D view rendered at 75% and sharpened back up (FSR).
## On a 2020s AMD integrated GPU at 1080p the house runs at about 35 fps on High, 41 on Medium, 60+ on Low.
## Scenes don't need to do anything: lights, meshes and environments are adjusted as they appear (and put back
## exactly as they were for High).
## The web build runs on the Compatibility renderer (WebGL 2), which has no volumetric fog, fog volumes, SSAO,
## SSIL, SDFGI or TAA, and ignores a ReflectionProbe's interior ambient. There, at every quality: plain distance
## fog stands in for the volumetric fog (as on Low), and indoors the scene's ambient light is brought down to the
## indoor probe's, as the probe does in Forward+ (the house would otherwise be lit inside by the sky).

enum Quality { LOW, MEDIUM, HIGH }

const NAMES: PackedStringArray = ["Low", "Medium", "High"]
const SETTINGS := "user://settings.cfg"
## How far the sun's shadows reach, in metres, on Low and Medium (High: as each light was set).
const SHADOW_REACH := [20.0, 30.0]
## Meshes smaller than this (their box's diagonal, in metres) cast no shadow on Low and Medium.
const SMALL := 0.6
## Low: the share of the screen the 3D view is rendered at before FSR scales it up.
const LOW_SCALE := 0.75
## Compatibility: how brightly the plain fog standing in for the volumetric haze is lit, relative to the ambient light
## (matched by eye to Forward+ on the menu at night and on the lane in the morning).
const WEB_FOG_LIGHT := 1.4

signal changed(quality: Quality)

var quality := Quality.MEDIUM:
	set = set_quality
## Off: changes aren't written to user://settings.cfg (tests).
var persist := true

var _pending: Array[Node] = []
var _indoor_probes: Array[ReflectionProbe] = []  # Compatibility only: the probes whose interior ambient we stand in for


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK and cfg.has_section_key("graphics", "quality"):
		quality = clampi(int(cfg.get_value("graphics", "quality")), Quality.LOW, Quality.HIGH) as Quality
	else:
		quality = Quality.LOW if integrated_gpu() else Quality.MEDIUM
	get_tree().node_added.connect(_on_node_added)


## True on a GPU built into the processor. Direct3D 12 reports some AMD ones as discrete ("AMD Radeon(TM) Graphics"),
## so the name is checked too: integrated Radeons have no model number or end in M (680M, 780M), and Intel's are
## integrated unless they're Arc.
static func integrated_gpu() -> bool:
	if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
		return true
	var gpu := RenderingServer.get_video_adapter_name().to_lower().replace("(tm)", " ").replace("(r)", " ").strip_edges()
	if gpu.begins_with("intel") and not "arc" in gpu:
		return true
	return RegEx.create_from_string(r"^amd\s+radeon\s+((vega\s+\d+\s+)?graphics|\d{3}m)$").search(gpu) != null


## True on the Compatibility renderer: the web build (WebGL 2), or `--rendering-method gl_compatibility`.
static func compatibility() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"


func set_quality(q: Quality) -> void:
	var was := quality
	quality = q
	if not is_node_ready():
		_apply_global()
		return
	if persist and q != was:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS)
		cfg.set_value("graphics", "quality", int(q))
		cfg.save(SETTINGS)
	_apply_global()  # the environment in use is put right by _process, which sees it was tuned for another quality
	if get_tree().current_scene:
		_tune_tree(get_tree().current_scene)
	changed.emit(q)


## The next quality, wrapping round: what the menus' Graphics button does.
func cycle() -> void:
	quality = ((quality + 1) % NAMES.size()) as Quality


func label() -> String:
	return "Graphics: " + NAMES[quality]


func _apply_global() -> void:
	var high := quality == Quality.HIGH
	RenderingServer.directional_shadow_atlas_set_size(
		ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size") if high else 2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(
		ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality") if high
		else (RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW if quality == Quality.LOW else RenderingServer.SHADOW_QUALITY_SOFT_LOW))
	if high:
		RenderingServer.environment_set_ssao_quality(
			ProjectSettings.get_setting("rendering/environment/ssao/quality"),
			ProjectSettings.get_setting("rendering/environment/ssao/half_size"),
			ProjectSettings.get_setting("rendering/environment/ssao/adaptive_target"),
			ProjectSettings.get_setting("rendering/environment/ssao/blur_passes"),
			ProjectSettings.get_setting("rendering/environment/ssao/fadeout_from"),
			ProjectSettings.get_setting("rendering/environment/ssao/fadeout_to"))
		RenderingServer.environment_set_ssil_quality(
			ProjectSettings.get_setting("rendering/environment/ssil/quality"),
			ProjectSettings.get_setting("rendering/environment/ssil/half_size"),
			ProjectSettings.get_setting("rendering/environment/ssil/adaptive_target"),
			ProjectSettings.get_setting("rendering/environment/ssil/blur_passes"),
			ProjectSettings.get_setting("rendering/environment/ssil/fadeout_from"),
			ProjectSettings.get_setting("rendering/environment/ssil/fadeout_to"))
		RenderingServer.environment_glow_set_use_bicubic_upscale(
			int(ProjectSettings.get_setting("rendering/environment/glow/upscale_mode")) == 1)
		RenderingServer.environment_set_volumetric_fog_volume_size(
			ProjectSettings.get_setting("rendering/environment/volumetric_fog/volume_size"),
			ProjectSettings.get_setting("rendering/environment/volumetric_fog/volume_depth"))
	else:
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
		RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_LOW, true, 0.5, 2, 50.0, 300.0)
		RenderingServer.environment_glow_set_use_bicubic_upscale(false)
		RenderingServer.environment_set_volumetric_fog_volume_size(48, 32)
	var vp := get_tree().root if is_inside_tree() else null
	if vp:
		var low := quality == Quality.LOW
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if low and not compatibility() else Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = LOW_SCALE if low else 1.0
		if compatibility():
			vp.use_taa = false  # Forward+ only (project setting): it would only warn


# ---- things in the scenes, as they come

func _on_node_added(n: Node) -> void:
	if n is DirectionalLight3D or n is GeometryInstance3D:
		_pending.append(n)  # next frame: meshes and transforms are in place by then
	elif n is ReflectionProbe and n.interior and n.ambient_mode == ReflectionProbe.AMBIENT_COLOR and compatibility():
		_indoor_probes.append(n)


func _process(_delta: float) -> void:
	if not _pending.is_empty():
		var batch := _pending
		_pending = []
		for n in batch:
			if is_instance_valid(n) and n.is_inside_tree():
				_tune_node(n)
	# the environment in use can change under a scene (the past swaps its own in): check it each frame
	var vp := get_tree().root
	var env := vp.world_3d.environment if vp.world_3d else null
	var cam := vp.get_camera_3d()
	if cam and cam.environment:
		env = cam.environment
	if env and int(env.get_meta(&"graphics_quality", -1)) != quality:
		_tune_environment(env)
	if env and cam and not _indoor_probes.is_empty():
		_indoor_light(env, cam)


## Compatibility: what an interior ReflectionProbe does to the ambient light in Forward+. The deeper the camera is
## inside the probe's box (fading over its last metre), the more the scene's ambient light becomes the probe's.
func _indoor_light(env: Environment, cam: Camera3D) -> void:
	for i in range(_indoor_probes.size() - 1, -1, -1):
		if not is_instance_valid(_indoor_probes[i]):
			_indoor_probes.remove_at(i)
	if not env.has_meta(&"graphics_original"):
		return
	var o: Dictionary = env.get_meta(&"graphics_original")
	var inside := 0.0
	var probe: ReflectionProbe = null
	for p in _indoor_probes:
		if not p.is_visible_in_tree():
			continue
		var depth := p.size * 0.5 - p.to_local(cam.global_position).abs()
		var d := smoothstep(0.0, 1.0, depth[depth.min_axis_index()])
		if d > inside:
			inside = d
			probe = p
	if probe == null:
		env.ambient_light_energy = o.ambient
		env.ambient_light_color = o.ambient_colour
	else:
		env.ambient_light_energy = lerpf(o.ambient, probe.ambient_color_energy, inside)
		env.ambient_light_color = o.ambient_colour.lerp(probe.ambient_color, inside)
	if o.vfog and not o.fog and env.fog_enabled:
		# the stand-in haze dims indoors with the light, as the volumetric haze does (bright indoors, it turns the rooms milky)
		var dim := _web_fog_colour(env) * (env.ambient_light_energy / maxf(o.ambient, 0.001))
		dim.a = 1.0
		env.fog_light_color = dim


func _tune_tree(root: Node) -> void:
	for n in root.find_children("*", "DirectionalLight3D", true, false):
		_tune_node(n)
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		_tune_node(n)


func _tune_node(n: Node) -> void:
	if (n as Node3D).get_world_3d() != get_tree().root.world_3d:
		return  # a world of its own (the portrait studio, a picture rendered in a SubViewport)
	if n is DirectionalLight3D:
		var l := n as DirectionalLight3D
		if not l.has_meta(&"graphics_reach"):
			l.set_meta(&"graphics_reach", [l.directional_shadow_max_distance, l.directional_shadow_mode])
		var was: Array = l.get_meta(&"graphics_reach")
		if quality == Quality.HIGH:
			l.directional_shadow_max_distance = was[0]
			l.directional_shadow_mode = was[1]
		else:
			l.directional_shadow_max_distance = minf(was[0], SHADOW_REACH[quality])
			l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	elif n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		if g.has_meta(&"graphics_shadow"):
			if quality == Quality.HIGH:
				g.cast_shadow = g.get_meta(&"graphics_shadow")
				g.remove_meta(&"graphics_shadow")
			return
		if quality != Quality.HIGH and g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON and _small(g):
			g.set_meta(&"graphics_shadow", g.cast_shadow)
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Grass and particles, and meshes under SMALL across. (Not CSG: its mesh is built later and it's the building.)
func _small(g: GeometryInstance3D) -> bool:
	if g is MultiMeshInstance3D or g is GPUParticles3D or g is CPUParticles3D:
		return true
	var mi := g as MeshInstance3D
	if mi == null or mi.mesh == null:
		return false
	var box := mi.get_aabb()
	return (box.size * mi.global_transform.basis.get_scale().abs()).length() < SMALL


func _tune_environment(e: Environment) -> void:
	if not e.has_meta(&"graphics_original"):
		e.set_meta(&"graphics_original", {
			ssao = e.ssao_enabled, ssil = e.ssil_enabled, sdfgi = e.sdfgi_enabled, glow = e.glow_enabled,
			vfog = e.volumetric_fog_enabled, fog = e.fog_enabled, fog_mode = e.fog_mode, fog_density = e.fog_density,
			fog_colour = e.fog_light_color, fog_energy = e.fog_light_energy, fog_sky = e.fog_sky_affect,
			ambient = e.ambient_light_energy, ambient_colour = e.ambient_light_color,
		})
	var o: Dictionary = e.get_meta(&"graphics_original")
	var low := quality == Quality.LOW
	var web := compatibility()  # none of these exist there: plain fog stands in for the haze at every quality
	e.ssao_enabled = o.ssao and not low and not web
	e.ssil_enabled = o.ssil and not low and not web
	e.sdfgi_enabled = o.sdfgi and not low and not web
	e.glow_enabled = o.glow and not low
	e.volumetric_fog_enabled = o.vfog and not low and not web
	if (low or web) and o.vfog and not o.fog:
		# plain distance fog standing in for the volumetric haze: as thick, and as dim as the haze looks in the house
		# (plain fog glows evenly; brighter turns the rooms milky)
		e.fog_enabled = true
		e.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		e.fog_density = e.volumetric_fog_density * 2.7
		e.fog_light_energy = 1.0
		if web:
			# The web build's only haze, outdoors too: lit as the volumetric haze is by the sky and the moon or sun (its
			# albedo in the ambient light), over the sky as well. _indoor_light dims it with the ambient indoors.
			e.fog_light_color = _web_fog_colour(e)
			e.fog_sky_affect = e.volumetric_fog_sky_affect
		else:
			e.fog_light_color = e.volumetric_fog_albedo * 0.42
			e.fog_sky_affect = 0.0
	else:
		e.fog_enabled = o.fog
		e.fog_mode = o.fog_mode
		e.fog_density = o.fog_density
		e.fog_light_color = o.fog_colour
		e.fog_light_energy = o.fog_energy
		e.fog_sky_affect = o.fog_sky
	e.set_meta(&"graphics_quality", quality)


## Compatibility: the plain fog's colour outdoors (WEB_FOG_LIGHT times the haze's albedo in the ambient light).
func _web_fog_colour(e: Environment) -> Color:
	var o: Dictionary = e.get_meta(&"graphics_original")
	var c: Color = e.volumetric_fog_albedo * Color(o.ambient_colour) * WEB_FOG_LIGHT
	c.a = 1.0
	return c

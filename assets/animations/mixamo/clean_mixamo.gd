@tool
extends EditorScenePostImport

const IDLE_MOTION_WEIGHT := 0.60
const SAD_IDLE_MOTION_WEIGHT := 0.78
const SAD_IDLE_LENGTH := 4.0
const SAD_IDLE_NEUTRAL_BLEND := {
	&"Spine": 0.55, &"Chest": 0.55, &"UpperChest": 0.55,
	&"Neck": 0.72, &"Head": 0.72,
	&"LeftShoulder": 0.90, &"RightShoulder": 0.90,
	&"LeftUpperArm": 0.90, &"RightUpperArm": 0.90,
	&"LeftLowerArm": 0.82, &"RightLowerArm": 0.82,
	&"LeftHand": 0.82, &"RightHand": 0.82,
}
const SAD_WALK_NEUTRAL_BLEND := {
	&"Spine": 0.48, &"Chest": 0.48, &"UpperChest": 0.48,
	&"Neck": 0.62, &"Head": 0.62,
	&"LeftShoulder": 0.72, &"RightShoulder": 0.72,
	&"LeftUpperArm": 0.65, &"RightUpperArm": 0.65,
	&"LeftLowerArm": 0.50, &"RightLowerArm": 0.50,
	&"LeftHand": 0.60, &"RightHand": 0.60,
}
const STANDING_IDLE_NEUTRAL_BLEND := {
	&"Spine": 0.30, &"Chest": 0.30, &"UpperChest": 0.30,
	&"Neck": 0.25, &"Head": 0.25,
	&"LeftShoulder": 0.78, &"RightShoulder": 0.78,
	&"LeftUpperArm": 0.85, &"RightUpperArm": 0.85,
	&"LeftLowerArm": 0.70, &"RightLowerArm": 0.70,
	&"LeftHand": 0.65, &"RightHand": 0.65,
}
const STANDING_IDLE_BREATH_WEIGHTS := {
	&"Spine": 0.42, &"Chest": 0.42, &"UpperChest": 0.42,
	&"Neck": 0.28,
}
const TALKING_NEUTRAL_BLEND := {
	&"Spine": 0.42, &"Chest": 0.42, &"UpperChest": 0.42,
	&"Neck": 0.45, &"Head": 0.45,
	&"LeftShoulder": 0.48, &"RightShoulder": 0.48,
	&"LeftUpperArm": 0.45, &"RightUpperArm": 0.45,
	&"LeftLowerArm": 0.48, &"RightLowerArm": 0.48,
	&"LeftHand": 0.38, &"RightHand": 0.38,
}
const REACH_LENGTH := 2.2
## Each pair maps the cleaned time to a beat in the original take.
const REACH_BEATS := [
	Vector2(0.0, 0.0),
	Vector2(0.74, 0.95),
	Vector2(1.00, 1.63),
]
const REACH_PLANTED_BONES := [
	&"Root", &"Hips",
	&"LeftUpperLeg", &"LeftLowerLeg", &"LeftFoot", &"LeftToes",
	&"RightUpperLeg", &"RightLowerLeg", &"RightFoot", &"RightToes",
]


func _post_import(scene: Node) -> Object:
	for player: AnimationPlayer in scene.find_children("*", "AnimationPlayer", true, false):
		if player.has_animation(&"Idle"):
			_soften_idle(player.get_animation(&"Idle"), IDLE_MOTION_WEIGHT)
		if player.has_animation(&"Sad_Idle") and player.has_animation(&"Idle"):
			_clean_sad_idle(player.get_animation(&"Sad_Idle"), player.get_animation(&"Idle"))
		if player.has_animation(&"Walk"):
			_trim_walk_hold(player.get_animation(&"Walk"))
		if player.has_animation(&"Sad_Walk") and player.has_animation(&"Idle"):
			var sad_walk := player.get_animation(&"Sad_Walk")
			_trim_walk_hold(sad_walk)
			_blend_upper_body_toward_idle(sad_walk, player.get_animation(&"Idle"), SAD_WALK_NEUTRAL_BLEND)
		if player.has_animation(&"Standing_Idle") and player.has_animation(&"Idle"):
			_clean_standing_idle(player.get_animation(&"Standing_Idle"), player.get_animation(&"Idle"))
		if player.has_animation(&"Talking") and player.has_animation(&"Idle"):
			_blend_upper_body_toward_idle(player.get_animation(&"Talking"), player.get_animation(&"Idle"), TALKING_NEUTRAL_BLEND)
		if player.has_animation(&"Interact") and player.has_animation(&"Idle"):
			_clean_reach(player.get_animation(&"Interact"), player.get_animation(&"Idle"))
	return scene


## Softens an idle around its original standing pose, when both feet are planted.
func _soften_idle(idle: Animation, motion_weight: float) -> void:
	for track in idle.get_track_count():
		var count := idle.track_get_key_count(track)
		if count < 2:
			continue
		match idle.track_get_type(track):
			Animation.TYPE_POSITION_3D:
				var start: Vector3 = idle.track_get_key_value(track, 0)
				for key in range(1, count):
					var pose: Vector3 = idle.track_get_key_value(track, key)
					idle.track_set_key_value(track, key, start.lerp(pose, motion_weight))
			Animation.TYPE_ROTATION_3D:
				var start: Quaternion = idle.track_get_key_value(track, 0)
				for key in range(1, count):
					var pose: Quaternion = idle.track_get_key_value(track, key)
					idle.track_set_key_value(track, key, start.slerp(pose, motion_weight))


## Keeps the quiet weight shift, lifts the gaze, and gives the sleeves more room to hang.
func _clean_sad_idle(clip: Animation, idle: Animation) -> void:
	_soften_idle(clip, SAD_IDLE_MOTION_WEIGHT)
	_blend_upper_body_toward_idle(clip, idle, SAD_IDLE_NEUTRAL_BLEND)
	if clip.length >= SAD_IDLE_LENGTH:
		return
	var stretch := SAD_IDLE_LENGTH / clip.length
	clip.length = SAD_IDLE_LENGTH
	for track in clip.get_track_count():
		# Move later keys first so earlier keys never need to pass them.
		for key in range(clip.track_get_key_count(track) - 1, 0, -1):
			clip.track_set_key_time(track, key, clip.track_get_key_time(track, key) * stretch)


func _blend_upper_body_toward_idle(clip: Animation, idle: Animation, weights: Dictionary) -> void:
	for track in clip.get_track_count():
		var path := clip.track_get_path(track)
		if clip.track_get_type(track) != Animation.TYPE_ROTATION_3D or path.get_subname_count() == 0:
			continue
		var weight := float(weights.get(path.get_subname(0), 0.0))
		if weight == 0.0:
			continue
		var neutral_track := idle.find_track(path, Animation.TYPE_ROTATION_3D)
		if neutral_track < 0:
			continue
		var neutral: Quaternion = idle.track_get_key_value(neutral_track, 0)
		for key in clip.track_get_key_count(track):
			var pose: Quaternion = clip.track_get_key_value(track, key)
			clip.track_set_key_value(track, key, pose.slerp(neutral, weight))


## Keeps the standing stance and gives the upper body a little of Idle's breathing motion.
func _clean_standing_idle(clip: Animation, idle: Animation) -> void:
	_blend_upper_body_toward_idle(clip, idle, STANDING_IDLE_NEUTRAL_BLEND)
	for bone: StringName in STANDING_IDLE_BREATH_WEIGHTS:
		var path := NodePath("%GeneralSkeleton:%s" % bone)
		var track := clip.find_track(path, Animation.TYPE_ROTATION_3D)
		var idle_track := idle.find_track(path, Animation.TYPE_ROTATION_3D)
		if track < 0 or idle_track < 0:
			continue
		var weight := float(STANDING_IDLE_BREATH_WEIGHTS[bone])
		var base := idle.rotation_track_interpolate(idle_track, 0.0)
		for key in clip.track_get_key_count(track):
			var phase := clip.track_get_key_time(track, key) / clip.length
			var motion := base.inverse() * idle.rotation_track_interpolate(idle_track, phase * idle.length)
			var pose: Quaternion = clip.track_get_key_value(track, key)
			clip.track_set_key_value(track, key, (pose * Quaternion.IDENTITY.slerp(motion.normalized(), weight)).normalized())

## Blender's export repeats the opening pose for one frame. That frame interrupts every stride.
func _trim_walk_hold(walk: Animation) -> void:
	var hold := walk.step
	if hold <= 0.0 or hold >= walk.length:
		return
	var found_hold := false
	# Recheck the whole pose in case a future export already has a continuous seam.
	for track in walk.get_track_count():
		if walk.track_get_key_count(track) < 2:
			continue
		if walk.track_get_type(track) not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			return
		var next := walk.track_get_key_time(track, 1)
		if not is_zero_approx(walk.track_get_key_time(track, 0)) or next < hold and not is_equal_approx(next, hold):
			return
		# Sparse tracks have no key on the held frame. Keep their original opening pose.
		if not is_equal_approx(next, hold):
			continue
		var first: Variant = walk.track_get_key_value(track, 0)
		if not first.is_equal_approx(walk.track_get_key_value(track, 1)):
			return
		found_hold = true
	if not found_hold:
		return

	for track in walk.get_track_count():
		if walk.track_get_key_count(track) < 2:
			continue
		var first_to_shift := 1
		if is_equal_approx(walk.track_get_key_time(track, 1), hold):
			walk.track_remove_key(track, 0)
			first_to_shift = 0
		for key in range(first_to_shift, walk.track_get_key_count(track)):
			walk.track_set_key_time(track, key, walk.track_get_key_time(track, key) - hold)
	walk.length -= hold


## Keeps the reach and contact, then eases the arm and torso back into Idle.
func _clean_reach(clip: Animation, idle: Animation) -> void:
	var release: Vector2 = REACH_BEATS.back()
	if clip.length < release.y or clip.step <= 0.0:
		return
	var frames := roundi(REACH_LENGTH / clip.step)
	for track in clip.get_track_count():
		var type := clip.track_get_type(track)
		if type != Animation.TYPE_POSITION_3D and type != Animation.TYPE_ROTATION_3D:
			continue
		var path := clip.track_get_path(track)
		var idle_track := idle.find_track(path, type)
		var rest: Variant = idle.track_get_key_value(idle_track, 0) if idle_track >= 0 else clip.track_get_key_value(track, 0)
		var planted := idle_track >= 0 and path.get_subname_count() > 0 and path.get_subname(0) in REACH_PLANTED_BONES
		var count := 1 if planted else frames + 1
		var poses: Array = []
		for frame in count:
			var time := REACH_LENGTH * frame / frames
			var source := _reach_source_time(time)
			var weight := smoothstep(0.0, 0.3, time) * (1.0 - smoothstep(release.x, REACH_LENGTH, time))
			if type == Animation.TYPE_POSITION_3D:
				var position: Vector3 = rest
				poses.append(position.lerp(clip.position_track_interpolate(track, source), weight))
			else:
				var rotation: Quaternion = rest
				poses.append(rotation.slerp(clip.rotation_track_interpolate(track, source), weight))

		for key in range(clip.track_get_key_count(track) - 1, -1, -1):
			clip.track_remove_key(track, key)
		for frame in count:
			clip.track_insert_key(track, REACH_LENGTH * frame / frames, poses[frame])
	clip.length = REACH_LENGTH
	clip.add_marker(&"contact", REACH_BEATS[1].x)


func _reach_source_time(time: float) -> float:
	for index in range(1, REACH_BEATS.size()):
		var end: Vector2 = REACH_BEATS[index]
		if time <= end.x:
			var start: Vector2 = REACH_BEATS[index - 1]
			return remap(time, start.x, end.x, start.y, end.y)
	return REACH_BEATS.back().y

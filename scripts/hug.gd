class_name Hug
extends RefCounted
## Family embraces. Each wrist follows the other person's moving body through contact and release.


class Arm extends BoneAttachment3D:
	var hand := Marker3D.new()
	var shoulder := BoneAttachment3D.new()
	var elbow := Marker3D.new()
	var ik: TwoBoneIK3D
	var grip: HandGrip
	var approach: Tween
	var reach: float
	var open_delay := 0.0

	func enter_after(seconds: float) -> void:
		approach.pause()
		create_tween().tween_callback(func() -> void:
			if approach.is_valid():
				approach.play()
		).set_delay(seconds)

	func clear() -> void:
		ik.queue_free()
		grip.queue_free()
		shoulder.queue_free()
		queue_free()


## A child's short forearm needs to clear an adult's ribs before the fingers turn in.
class SideArm extends Arm:
	var outside: Vector3
	var corner: Vector3
	var rest: Vector3
	var along_side: Quaternion
	var around_back: Quaternion
	var progress := 0.0

	func sweep(weight: float) -> void:
		progress = weight
		hand.position = outside.lerp(corner, smoothstep(0.26, 0.60, weight))
		hand.position = hand.position.lerp(rest, smoothstep(0.60, 1.0, weight))
		hand.quaternion = along_side.slerp(around_back, smoothstep(0.48, 0.95, weight))


## contact is measured in world metres from the recipient bone: out toward this elbow,
## up, and around the back. elbow_guide uses those same axes in lengths of the wearer's arm.
## For a short reach, pass the wearer's approach direction to sweep around the recipient's flank.
static func wrap_arm(stage: Stage, who: Node3D, other: Node3D, side: String, toward: Vector3,
		bone: String, contact: Vector3, rise := 0.25, seconds := 0.85,
		elbow_guide := Vector3(0.94, -0.20, 0.20), approach_toward := Vector3.ZERO) -> Arm:
	var own: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var their: Skeleton3D = other.find_child("GeneralSkeleton", true, false)
	approach_toward = approach_toward.slide(Vector3.UP).normalized()
	var arm: Arm = Arm.new() if approach_toward.is_zero_approx() else SideArm.new()
	arm.bone_name = bone
	their.add_child(arm)
	arm.transform = their.get_bone_global_pose(their.find_bone(bone))
	arm.add_child(arm.hand)
	arm.shoulder.bone_name = "UpperChest"
	own.add_child(arm.shoulder)
	arm.shoulder.transform = own.get_bone_global_pose(own.find_bone("UpperChest"))
	arm.shoulder.add_child(arm.elbow)
	toward = toward.slide(Vector3.UP).normalized()
	if toward.is_zero_approx():
		toward = own.global_basis.z.slide(Vector3.UP).normalized()
	var outward := toward.cross(Vector3.UP) * (1.0 if side == "Right" else -1.0)
	var wrist := bone_at(own, side + "Hand")
	var forearm := bone_at(own, side + "LowerArm")
	arm.reach = wrist.distance_to(forearm) + forearm.distance_to(bone_at(own, side + "UpperArm"))
	var pole := outward * elbow_guide.x + Vector3.UP * elbow_guide.y + toward * elbow_guide.z
	arm.elbow.global_position = arm.shoulder.global_position + pole * arm.reach
	var fingers := (-outward + toward * 0.28 + Vector3.UP * rise).normalized()
	var palm := (-toward - outward * 0.28).normalized()
	arm.hand.global_basis = Basis(fingers.cross(palm), fingers, palm)
	var band := arm.global_position + Vector3.UP * contact.y
	arm.hand.global_position = band + outward * (contact.x + arm.reach * 0.29)
	var rest := arm.to_local(band + outward * contact.x + toward * contact.z)
	arm.ik = stage.reach(who, side, arm.hand, arm.elbow)
	arm.ik.influence = 0.0
	arm.grip = HandGrip.on(who, side, arm.hand, true)
	arm.grip.influence = 0.0
	arm.grip.wrist_limit = deg_to_rad(60.0)
	arm.approach = arm.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if arm is SideArm:
		var flank := approach_toward.cross(Vector3.UP) * (1.0 if side == "Right" else -1.0)
		var offset := arm.to_global(rest) - band
		var clearance := maxf(offset.dot(flank), 0.18)
		var depth := offset.dot(approach_toward) + 0.055
		arm.outside = arm.to_local(band + flank * (clearance + arm.reach * 0.35))
		arm.corner = arm.to_local(band + flank * (clearance + arm.reach * 0.18) + approach_toward * depth)
		arm.rest = rest
		arm.around_back = arm.hand.quaternion
		var along := (approach_toward + Vector3.UP * 0.5).normalized()
		var side_basis := Basis(along.cross(-flank), along, -flank)
		arm.along_side = (arm.global_basis.inverse() * side_basis).orthonormalized().get_rotation_quaternion()
		arm.sweep(0.0)
		arm.approach.tween_method(arm.sweep, 0.0, 1.0, seconds).set_trans(Tween.TRANS_LINEAR)
		arm.approach.tween_property(arm.ik, "influence", 1.0, seconds * 0.53)
		arm.approach.tween_property(arm.grip, "influence", 1.0, seconds * 0.70)
	else:
		arm.approach.tween_property(arm.hand, "position", rest, seconds * 0.55).set_delay(seconds * 0.45)
		arm.approach.tween_property(arm.ik, "influence", 1.0, seconds * 0.60)
		arm.approach.tween_property(arm.grip, "influence", 1.0, seconds)
	return arm


static func release(stage: Stage, arms: Array, seconds := 0.65) -> Tween:
	var open := stage.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for arm: Arm in arms:
		# A quick tap can release the hold while the hands are still coming together.
		arm.approach.kill()
		if arm is SideArm:
			open.tween_method(arm.sweep, arm.progress, 0.0, seconds * 0.8).set_delay(arm.open_delay)
		else:
			var away := (-arm.hand.basis.y * 0.25 - arm.hand.basis.z * 0.09) * arm.reach * arm.grip.influence
			open.tween_property(arm.hand, "position", arm.hand.position + away, seconds * 0.65).set_delay(arm.open_delay)
		var relax_at := arm.open_delay + seconds * 0.2
		open.tween_property(arm.ik, "influence", 0.0, seconds * 0.8).set_delay(relax_at)
		open.tween_property(arm.grip, "influence", 0.0, seconds * 0.8).set_delay(relax_at)
		open.tween_callback(arm.clear).set_delay(arm.open_delay + seconds)
	return open


static func bone_at(sk: Skeleton3D, bone: String) -> Vector3:
	var i := sk.find_bone(bone)
	if i < 0:
		i = sk.find_bone("Chest")
	return sk.global_transform * sk.get_bone_global_pose(i).origin


## Hold E to embrace both parents. The dialogue keeps its place across shorter holds.
static func hold_on(stage: Stage, label: String, arms: Callable, lines: Array, say: Callable) -> void:
	var held := 0.0
	var said := 0
	while said < lines.size() or Input.is_action_pressed(&"interact"):
		stage.hud.show_prompt(true, label)
		while not Input.is_action_pressed(&"interact"):
			await stage.get_tree().process_frame
		stage.hud.show_prompt(false)
		var wrapped: Array = arms.call()
		while Input.is_action_pressed(&"interact"):
			await stage.get_tree().process_frame
			held += stage.get_process_delta_time()
			if said < lines.size() and held >= lines[said][0]:
				say.call(lines[said][1])
				said += 1
				held = 0.0
		await release(stage, wrapped).finished

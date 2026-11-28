class_name Hug
extends RefCounted
## Arms round someone, with two-bone IK on top of whatever clip plays (there is no hugging clip). The same reach
## as reunion.gd's embrace with Grandma, for scenes that hold on as long as E is held.


## Puts `who`'s arms round `other`, who stands `toward` of them: the right hand to `other`'s `high` bone, the left
## to `low`, the elbows out. The markers are added to `stage`. Stage.release() each arm to let go.
static func embrace(stage: Stage, who: Node3D, other: Node3D, toward: Vector3, high: String, low: String, ease_in := 1.0) -> Array[TwoBoneIK3D]:
	var their: Skeleton3D = other.find_child("GeneralSkeleton", true, false)
	var own: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var chest := bone_at(own, "UpperChest")
	var side := toward.cross(Vector3.UP).normalized()  # who's right
	var made: Array[TwoBoneIK3D] = []
	for s in [["Right", high, 1.0], ["Left", low, -1.0]]:
		var hand := Marker3D.new()
		var elbow := Marker3D.new()
		stage.add_child(hand)
		stage.add_child(elbow)
		hand.global_position = bone_at(their, s[1]) + toward * 0.05 + side * float(s[2]) * 0.09 + Vector3(0, -0.04, 0)
		elbow.global_position = chest + side * float(s[2]) * 0.5 + toward * 0.1 + Vector3(0, -0.22, 0)
		made.append(stage.reach(who, s[0], hand, elbow, ease_in))
	return made


static func bone_at(sk: Skeleton3D, bone: String) -> Vector3:
	var i := sk.find_bone(bone)
	if i < 0:
		i = sk.find_bone("Chest")
	return sk.global_transform * sk.get_bone_global_pose(i).origin


## Holding on for as long as E is held (a hug the player gives, not one that plays): shows `label` under the key;
## while E is down `arms` puts the arms round (it returns the IKs to release) and `lines` are said one after the
## other ([seconds held before it, text], through `say`); letting go early loses nothing, the prompt comes back.
## Returns once every line has been said and E is up.
static func hold_on(stage: Stage, label: String, arms: Callable, lines: Array, say: Callable) -> void:
	var held := 0.0
	var said := 0
	while said < lines.size() or Input.is_action_pressed(&"interact"):
		stage.hud.show_prompt(true, label)
		while not Input.is_action_pressed(&"interact"):
			await stage.get_tree().process_frame
		stage.hud.show_prompt(false)
		var iks: Array = arms.call()
		while Input.is_action_pressed(&"interact"):
			await stage.get_tree().process_frame
			held += stage.get_process_delta_time()
			if said < lines.size() and held >= lines[said][0]:
				say.call(lines[said][1])
				said += 1
				held = 0.0
		for ik: TwoBoneIK3D in iks:
			stage.release(ik, 0.6)
		await stage.wait(0.6)

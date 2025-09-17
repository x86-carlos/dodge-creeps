extends Node

@export var mob_scene: PackedScene
var score

func _process(delta):
	if Input.is_action_pressed("load"):
		LoadRemoteFile()

func LoadRemoteFile():
		var http_request = HTTPRequest.new()
		add_child(http_request)
		http_request.request_completed.connect(self._http_request_completed)
		http_request.request("http://projetopucbackend.infinityfree.me/savegame.txt")

func _http_request_completed(result, response_code, headers, body):
	if response_code == 200:
		var json = body.get_string_from_utf8()
		var saved_data = JSON.parse_string(json)
	
		$ColorRect.color = Color(saved_data["rect_background_color"])
		$ScoreTimer.wait_time = saved_data["scoreT_wait_time"]
		$MobTimer.wait_time = saved_data["mobT_wait_time"]
	
	else:
		print(response_code)
		print(body.get_string_from_utf8())
		
func game_over() -> void:
	$ScoreTimer.stop()
	$MobTimer.stop()
	$HUD.show_game_over()
	$Music.stop()
	$DeathSound.play()

func new_game():
	score = 0
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	$Music.play()
	get_tree().call_group("mobs", "queue_free")
	
func _on_mob_timer_timeout() -> void:
	var mob = mob_scene.instantiate()
	var mob_spawn_location = $MobPath/MobSpawnLocation
	
	mob_spawn_location.progress_ratio = randf()
	mob.position = mob_spawn_location.position
	
	var direction = mob_spawn_location.rotation + PI / 2
	
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction
	
	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	
	mob.linear_velocity = velocity.rotated(direction)
	
	add_child(mob)

func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)

func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()

func save_game():
	var file = FileAccess.open("user://savegame.txt",FileAccess.WRITE)
	var saved_data = {}
	var json
	
	saved_data["rect_background_color"] = $ColorRect.color.to_html()
	saved_data["scoreT_wait_time"] = $ScoreTimer.wait_time
	saved_data["mobT_wait_time"] = $MobTimer.wait_time
	
	json = JSON.stringify(saved_data)
	file.store_string(json)
	file.close()

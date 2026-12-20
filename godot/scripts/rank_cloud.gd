extends Node

const PROJECT := "https://npzbbdozazvdlgvvpujw.supabase.co"
const PUBLISHABLE_KEY := "sb_publishable_zLJfP44Cpz73EIIL4IodeA_K-LaRWO7"
const IDENTITY_PATH := "user://tarot_v1_leaderboard.cfg"
var _token := ""

func _ready() -> void:
	if not enabled():
		return
	var stored := ConfigFile.new()
	if stored.load(IDENTITY_PATH) == OK:
		var candidate := str(stored.get_value("rank","token",""))
		if candidate.length() == 64 and candidate.is_valid_hex_number():
			_token = candidate.to_lower()

func enabled() -> bool:
	return not OS.has_environment("TAROT_TEST") and not DayState.judge_demo

func fetch_board(metric: String) -> Dictionary:
	if not enabled() or metric not in DayState.SEASON_METRICS:
		return {}
	var payload := {"p_metric":metric,"p_token":_token if not _token.is_empty() else null}
	var response := await _rpc("tarot_v1_weekly_ranking",payload)
	return response.value if response.get("ok",false) and response.get("value") is Dictionary else {}

func submit_life() -> bool:
	if not enabled() or not _ensure_token():
		return false
	var response := await _rpc("tarot_v1_submit_score",{
		"p_token":_token,
		"p_age":DayState.age,
		"p_wealth":DayState.net_assets(),
		"p_friend":DayState.network_points,
		"p_items":DayState.item_points(DayState.catalog_counts),
	})
	return bool(response.get("ok",false))

func _ensure_token() -> bool:
	if not _token.is_empty():
		return true
	var bytes := Crypto.new().generate_random_bytes(32)
	if bytes.size() != 32:
		return false
	var candidate := bytes.hex_encode()
	var stored := ConfigFile.new()
	stored.set_value("rank","token",candidate)
	if stored.save(IDENTITY_PATH) != OK:
		return false
	_token = candidate
	return true

func _rpc(function_name: String, payload: Dictionary) -> Dictionary:
	var request := HTTPRequest.new()
	request.timeout = 7.0
	request.body_size_limit = 65536
	request.max_redirects = 0
	add_child(request)
	var headers := PackedStringArray([
		"apikey: "+PUBLISHABLE_KEY,
		"Content-Type: application/json",
		"Accept: application/json",
	])
	var error := request.request(PROJECT+"/rest/v1/rpc/"+function_name,headers,HTTPClient.METHOD_POST,JSON.stringify(payload))
	if error != OK:
		request.queue_free()
		return {}
	var result: Array = await request.request_completed
	request.queue_free()
	if result[0] != HTTPRequest.RESULT_SUCCESS or int(result[1]) not in [200,201]:
		return {}
	return {"ok":true,"value":JSON.parse_string(result[3].get_string_from_utf8())}

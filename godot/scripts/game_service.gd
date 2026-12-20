extends Node

signal changed

const API := "http://127.0.0.1:4190/api/"
const PORTRAIT_PREFS := "user://tarot_portrait_setup.cfg"
const PORTRAIT_PATH := "user://tarot_personal_atlas.png"
const PORTRAIT_AGES := [0,1,2,3,4,5,10,15,20,25,30,35]
const SHEET_COLUMNS := 4
const SHEET_ROWS := 3

var portrait_sheet: ImageTexture
var selected_photo: ImageTexture
var portrait_status := ""
var _photo_bytes := PackedByteArray()
var portrait_busy := false
var portrait_setup_done := false
var _portrait_request: HTTPRequest

func _ready() -> void:
	_portrait_request = HTTPRequest.new()
	_portrait_request.timeout = 112
	_portrait_request.body_size_limit = 8*1024*1024
	add_child(_portrait_request)
	_portrait_request.request_completed.connect(_finish_portrait)
	if OS.has_feature("android") or DayState.judge_demo:
		portrait_setup_done = true
		return
	if OS.has_environment("TAROT_TEST"):
		return
	var profile := ConfigFile.new()
	if profile.load(PORTRAIT_PREFS) == OK:
		portrait_setup_done = bool(profile.get_value("portrait","complete",false))
	if FileAccess.file_exists(PORTRAIT_PATH):
		var saved := Image.load_from_file(PORTRAIT_PATH)
		if _valid_sheet(saved):
			portrait_sheet=ImageTexture.create_from_image(saved)
			complete_portrait_setup()

func complete_portrait_setup() -> void:
	if portrait_setup_done:
		return
	portrait_setup_done = true
	_photo_bytes.clear()
	selected_photo = null
	if not OS.has_environment("TAROT_TEST"):
		var profile := ConfigFile.new()
		profile.set_value("portrait","complete",true)
		if profile.save(PORTRAIT_PREFS) != OK:
			push_warning("Could not remember portrait setup.")

func select_photo(path: String) -> void:
	if portrait_busy or portrait_setup_done:
		return
	var file := FileAccess.open(path,FileAccess.READ)
	if file == null or file.get_length()>4*1024*1024 or path.get_extension().to_lower() not in ["png","jpg","jpeg"]:
		_reject_photo()
		return
	var image := Image.load_from_file(path)
	if image==null or image.is_empty() or image.get_width()<64 or image.get_height()<64:
		_reject_photo()
		return
	var scale_factor := minf(1.0,768.0 / float(maxi(image.get_width(),image.get_height())))
	if scale_factor < 1.0:
		image.resize(roundi(image.get_width()*scale_factor),roundi(image.get_height()*scale_factor),Image.INTERPOLATE_LANCZOS)
	_photo_bytes=image.save_jpg_to_buffer(0.88)
	selected_photo=ImageTexture.create_from_image(image)
	portrait_status="사진을 골랐습니다. 아래 버튼을 누를 때만 전송합니다."
	changed.emit()

func _reject_photo() -> void:
	_photo_bytes.clear()
	selected_photo=null
	portrait_status="4MB 이하의 JPG 또는 PNG 사진을 골라 주세요."
	changed.emit()

func create_portraits() -> void:
	if portrait_busy or portrait_setup_done or _photo_bytes.is_empty():
		return
	portrait_busy=true
	portrait_status="0~5세와 그 이후의 나이별 초상을 만드는 중입니다."
	var error:=_portrait_request.request_raw(API+"portrait",["Content-Type: image/jpeg"],HTTPClient.METHOD_POST,_photo_bytes)
	if error!=OK:
		portrait_busy=false
		portrait_status="로컬 API 서버에 연결하지 못했어요."
	changed.emit()

func _valid_sheet(image: Image) -> bool:
	return image!=null and not image.is_empty() and image.get_width()>=512 and image.get_height()>=512 and image.get_width()%SHEET_COLUMNS==0 and image.get_height()%SHEET_ROWS==0

func _finish_portrait(result: int, status: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	portrait_busy=false
	if result!=HTTPRequest.RESULT_SUCCESS or status!=200:
		match status:
			503: portrait_status="서버 .env에 OpenAI API 키를 설정해 주세요."
			429: portrait_status="잠시 기다렸다가 다시 시도해 주세요."
			0: portrait_status="API 서버에 연결하지 못했어요. npm run godot:api를 확인해 주세요."
			_: portrait_status="초상을 가져오지 못했어요. 기본 인물로 계속할 수 있습니다."
		changed.emit()
		return
	var image:=Image.new()
	if image.load_png_from_buffer(body)!=OK or not _valid_sheet(image) or image.save_png(PORTRAIT_PATH)!=OK:
		portrait_status="받은 초상을 저장하지 못했어요."
		changed.emit()
		return
	portrait_sheet=ImageTexture.create_from_image(image)
	complete_portrait_setup()
	portrait_status="완료 · 초상은 0~5세까지 매년, 이후 5세마다 바뀝니다."
	changed.emit()

func portrait_for(age: int) -> Texture2D:
	if portrait_sheet==null:
		return null
	var index := 0
	for position in range(PORTRAIT_AGES.size()):
		if age >= PORTRAIT_AGES[position]:
			index = position
	var cell:=Vector2(portrait_sheet.get_size()) / Vector2(SHEET_COLUMNS,SHEET_ROWS)
	var part:=AtlasTexture.new()
	part.atlas=portrait_sheet
	part.region=Rect2(Vector2(index%SHEET_COLUMNS,int(index / float(SHEET_COLUMNS)))*cell,cell)
	part.filter_clip=true
	return part

func reset_portrait() -> void:
	if portrait_busy:
		return
	if FileAccess.file_exists(PORTRAIT_PATH) and DirAccess.remove_absolute(ProjectSettings.globalize_path(PORTRAIT_PATH))!=OK:
		portrait_status="저장한 초상 파일을 지우지 못했어요."
		changed.emit()
		return
	portrait_sheet=null
	selected_photo=null
	_photo_bytes.clear()
	portrait_status="기본 인물로 돌아왔습니다."
	changed.emit()

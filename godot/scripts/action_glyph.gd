extends Control

const INK := Color("#d7b985")
var symbol := ""

func _draw() -> void:
	var o := (size-Vector2(20,20))*0.5
	match symbol:
		"map":
			_stroke(o,[Vector2(2,5),Vector2(7,3),Vector2(13,5),Vector2(18,3),Vector2(18,15),Vector2(13,17),Vector2(7,15),Vector2(2,17),Vector2(2,5)])
			_stroke(o,[Vector2(7,3),Vector2(7,15)])
			_stroke(o,[Vector2(13,5),Vector2(13,17)])
		"life":
			_stroke(o,[Vector2(2,10),Vector2(10,3),Vector2(18,10)])
			_stroke(o,[Vector2(5,9),Vector2(5,17),Vector2(15,17),Vector2(15,9)])
		"journal":
			draw_rect(Rect2(o+Vector2(4,3),Vector2(12,14)),INK,false,1.4)
			_stroke(o,[Vector2(7,7),Vector2(13,7)])
			_stroke(o,[Vector2(7,11),Vector2(13,11)])
		"items":
			draw_rect(Rect2(o+Vector2(3,6),Vector2(14,11)),INK,false,1.4)
			_stroke(o,[Vector2(3,10),Vector2(17,10)])
			_stroke(o,[Vector2(10,10),Vector2(10,13)])
		"study":
			_stroke(o,[Vector2(10,5),Vector2(3,3),Vector2(3,15),Vector2(10,17),Vector2(17,15),Vector2(17,3),Vector2(10,5),Vector2(10,17)])
		"train":
			_stroke(o,[Vector2(2,13),Vector2(6,9),Vector2(9,12),Vector2(13,7),Vector2(17,11)])
			draw_arc(o+Vector2(14,5),2.4,0,TAU,12,INK,1.4,true)
		"work":
			draw_rect(Rect2(o+Vector2(3,7),Vector2(14,10)),INK,false,1.4)
			_stroke(o,[Vector2(7,7),Vector2(7,4),Vector2(13,4),Vector2(13,7)])
			_stroke(o,[Vector2(3,11),Vector2(17,11)])
		"network":
			draw_arc(o+Vector2(6,7),2.5,0,TAU,12,INK,1.4,true)
			draw_arc(o+Vector2(14,7),2.5,0,TAU,12,INK,1.4,true)
			draw_arc(o+Vector2(6,15),4,PI,TAU,12,INK,1.4,true)
			draw_arc(o+Vector2(14,15),4,PI,TAU,12,INK,1.4,true)
		"friend":
			_stroke(o,[Vector2(3,4),Vector2(17,4),Vector2(17,13),Vector2(9,13),Vector2(4,17),Vector2(4,13),Vector2(3,13),Vector2(3,4)])
			_stroke(o,[Vector2(7,8),Vector2(13,8)])
		"leisure":
			draw_arc(o+Vector2(9,12),5,0,PI,12,INK,1.4,true)
			_stroke(o,[Vector2(4,12),Vector2(4,7),Vector2(14,7),Vector2(14,12)])
			draw_arc(o+Vector2(14,10),3,-PI/2,PI/2,10,INK,1.4,true)
		"rest":
			_stroke(o,[Vector2(10,3),Vector2(6,4),Vector2(3,8),Vector2(4,13),Vector2(8,16),Vector2(13,16),Vector2(17,13),Vector2(13,12),Vector2(10,9),Vector2(10,3)])
		"goal":
			draw_arc(o+Vector2(10,10),7,0,TAU,16,INK,1.4,true)
			draw_arc(o+Vector2(10,10),3,0,TAU,12,INK,1.4,true)
			draw_circle(o+Vector2(10,10),1.4,INK,true,-1,true)

func _stroke(origin: Vector2, points: Array[Vector2]) -> void:
	var path := PackedVector2Array()
	for point in points:
		path.append(origin+point)
	draw_polyline(path,INK,1.4,true)


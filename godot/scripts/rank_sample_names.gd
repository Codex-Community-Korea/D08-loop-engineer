extends RefCounted

const KOREAN_LAST := [
	"김","이","박","최","정","강","조","윤","장","임","한","오","서","신","권","황",
	"안","송","류","홍","전","고","문","양","손","배","백","허","남","심","노","하",
]
const KOREAN_GIVEN := [
	"민서","지후","수민","하준","예린","지호","나은","준호","서연","도현","채원","유진",
	"이안","소연","지민","다은","현우","현서","유나","태현","아린","정우","가은","윤서",
	"민재","서우","예준","나현","준서","은호","수아","연우",
]
const ENGLISH_LAST := [
	"Adams","Bennett","Brooks","Carter","Chen","Diaz","Ellis","Foster","Garcia","Green",
	"Hayes","Hill","James","Khan","King","Lee","Lin","Lopez","Martin","Miller","Mitchell",
	"Moore","Morgan","Park","Patel","Reed","Rivera","Scott","Stone","Walker","Warren","Young",
]
const ENGLISH_GIVEN := [
	"Alex","Avery","Blake","Cameron","Casey","Charlie","Drew","Elliot","Emery","Frankie",
	"Harper","Jamie","Jessie","Jordan","Jules","Kai","Lane","Logan","Morgan","Noah","Parker",
	"Peyton","Quinn","Reese","Riley","Robin","Rowan","Sam","Sasha","Skyler","Taylor","Toby",
]

static func build(count: int) -> Array[String]:
	var korean: Array[String] = []
	var english: Array[String] = []
	for last in KOREAN_LAST:
		for given in KOREAN_GIVEN:
			korean.append(last+given)
	for last in ENGLISH_LAST:
		for given in ENGLISH_GIVEN:
			english.append(given+" "+last)
	var name_rng := RandomNumberGenerator.new()
	name_rng.seed = 702109
	var names: Array[String] = []
	for index in range(count):
		var pool := korean if index % 2 == 0 else english
		names.append(pool.pop_at(name_rng.randi_range(0,pool.size()-1)))
	return names

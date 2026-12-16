extends RefCounted
# Single source of truth for customer orders.
# The same dictionary drives the customer bubble and the transaction receipt.

const ITEMS: Array[Dictionary] = [
	{"name": "ikan", "unit": "ekor"},
	{"name": "susu", "unit": "botol"},
	{"name": "roti", "unit": "buah"},
	{"name": "apel", "unit": "buah"},
]

const TOTAL_SPEECH: Array[String] = [
	"Ini %s. Totalnya berapa ya?",
	"Tolong hitung %s, ya.",
	"%s. Berapa totalnya?",
]

const CHANGE_SPEECH: Array[String] = [
	"Saya bayar %d koin. Berapa kembaliannya?",
	"Ini uang %d koin. Berapa kembaliannya?",
	"Uang saya %d koin. Kembaliannya?",
]


static func create(rng: RandomNumberGenerator) -> Dictionary:
	match rng.randi_range(0, 2):
		0:
			return _create_multiplication(rng)
		1:
			return _create_addition(rng)
		_:
			return _create_change(rng)


static func _pick(rng: RandomNumberGenerator, options: Array[String]) -> String:
	return options[rng.randi_range(0, options.size() - 1)]


static func _create_multiplication(rng: RandomNumberGenerator) -> Dictionary:
	var item: Dictionary = ITEMS[rng.randi_range(0, ITEMS.size() - 1)]
	var quantity := rng.randi_range(2, 5)
	var price := rng.randi_range(2, 6)
	var answer := quantity * price
	var parts: Array[String] = []
	for i in quantity:
		parts.append(str(price))
	var summary := "%d %s %s" % [quantity, item.unit, item.name]
	return {
		"type": "multiply",
		"summary": summary,
		"speech": _pick(rng, TOTAL_SPEECH) % summary,
		"rows": [
			{"label": String(item.name).capitalize(), "value": "%d %s" % [quantity, item.unit]},
			{"label": "Harga per %s" % String(item.unit), "value": "%d koin" % price},
		],
		"total_label": "Total",
		"answer": answer,
		"reward": answer,
		"hint": "Kalikan jumlah barang dengan harga satuannya.",
		"steps": "%d × %d = %s = %d koin" % [
			quantity, price, " + ".join(PackedStringArray(parts)), answer
		],
		"distractors": [quantity + price, answer + quantity, answer - 1, answer + 1],
	}


static func _create_addition(rng: RandomNumberGenerator) -> Dictionary:
	var first_index := rng.randi_range(0, ITEMS.size() - 1)
	var second_index := (first_index + rng.randi_range(1, ITEMS.size() - 1)) % ITEMS.size()
	var first: Dictionary = ITEMS[first_index]
	var second: Dictionary = ITEMS[second_index]
	var first_price := rng.randi_range(2, 9)
	var second_price := rng.randi_range(2, 9)
	var answer := first_price + second_price
	var summary := "%s + %s" % [first.name, second.name]
	return {
		"type": "add",
		"summary": summary,
		"speech": _pick(rng, TOTAL_SPEECH) % summary,
		"rows": [
			{"label": String(first.name).capitalize(), "value": "%d koin" % first_price},
			{"label": String(second.name).capitalize(), "value": "%d koin" % second_price},
		],
		"total_label": "Total",
		"answer": answer,
		"reward": answer,
		"hint": "Jumlahkan kedua harga barang.",
		"steps": "%d + %d = %d koin" % [first_price, second_price, answer],
		"distractors": [
			first_price - second_price if first_price >= second_price else second_price - first_price,
			answer + 1, answer - 1, answer + 10,
		],
	}


static func _create_change(rng: RandomNumberGenerator) -> Dictionary:
	var total := rng.randi_range(8, 18)
	var paid_options := [20, 25, 50]
	var paid: int = paid_options[rng.randi_range(0, paid_options.size() - 1)]
	var answer := paid - total
	return {
		"type": "change",
		"summary": "Bayar %d koin" % paid,
		"speech": _pick(rng, CHANGE_SPEECH) % paid,
		"rows": [
			{"label": "Total belanja", "value": "%d koin" % total},
			{"label": "Uang dibayar", "value": "%d koin" % paid},
		],
		"total_label": "Kembalian",
		"answer": answer,
		"reward": total,
		"hint": "Kembalian = uang dibayar − total belanja.",
		"steps": "%d − %d = %d koin" % [paid, total, answer],
		"distractors": [total, paid, answer + 1, answer - 1],
	}

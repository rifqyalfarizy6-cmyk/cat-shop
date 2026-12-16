extends RefCounted
# Single source of truth for customer orders.
# The same dictionary drives the customer bubble and the transaction receipt.
#
# Endless mode: orders cycle through eight numeracy skills. Every TIER_SIZE
# (5) customers raises the numbers, up to MAX_TIER (4). Since skill slots and
# tier boundaries have different lengths, a new tier can start mid-cycle.
#   slot 0: penjumlahan dua barang
#   slot 1: perkalian
#   slot 2: kembalian kecil (uang 20, 40, 60, 80, 100)
#   slot 3: penjumlahan tiga barang
#   slot 4: kembalian besar (uang 50, 75, 100, 125, 150)
#   slot 5: perkalian + barang satuan (2 susu + 1 roti)
#   slot 6: harga barang yang hilang (total - harga diketahui)
#   slot 7: harga setelah diskon persentase
# Tier is based on each five-customer level; skill slot cycles every eight orders.

const ITEMS: Array[Dictionary] = [
	{"name": "ikan", "unit": "ekor"},
	{"name": "susu", "unit": "botol"},
	{"name": "roti", "unit": "buah"},
	{"name": "apel", "unit": "buah"},
]

const SLOTS := 8
const TIER_SIZE := 5
const MAX_TIER := 4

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

const MISSING_SPEECH: Array[String] = [
	"Total %d koin. %s %d koin. Harga %s?",
	"%d koin untuk semua. %s %d koin. Harga %s?",
]


static func create(rng: RandomNumberGenerator, level: int = 0) -> Dictionary:
	var safe_level := maxi(level, 0)
	var tier := mini(floori(float(safe_level) / TIER_SIZE), MAX_TIER)
	match safe_level % SLOTS:
		0:
			return _create_addition(rng, 2 + 2 * tier, 4 + 2 * tier)
		1:
			return _create_multiplication(rng, 2 + tier, 3 + tier, 2 + tier, 4 + tier)
		2:
			var paid := 20 + 20 * tier
			return _create_change(rng, paid - (12 + 2 * tier), paid - 8, paid)
		3:
			return _create_addition3(rng, 2 + 2 * tier, 6 + 2 * tier)
		4:
			var paid := 50 + 25 * tier
			return _create_change(rng, paid - (25 + 10 * tier), paid - 12, paid)
		5:
			var extra := mini(tier, 2)
			return _create_mul_add(rng, 2 + extra, 3 + extra, 2 + tier, 4 + tier)
		6:
			return _create_missing(rng, 3 + 2 * tier, 7 + 2 * tier, 2 + 2 * tier, 6 + 2 * tier)
		_:
			return _create_discount(rng, 2 + tier, 6 + 2 * tier)


static func _pick(rng: RandomNumberGenerator, options: Array[String]) -> String:
	return options[rng.randi_range(0, options.size() - 1)]


static func _create_multiplication(rng: RandomNumberGenerator, min_quantity: int, max_quantity: int, min_price: int, max_price: int) -> Dictionary:
	var item: Dictionary = ITEMS[rng.randi_range(0, ITEMS.size() - 1)]
	var quantity := rng.randi_range(min_quantity, max_quantity)
	var price := rng.randi_range(min_price, max_price)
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


static func _create_addition(rng: RandomNumberGenerator, min_price: int, max_price: int) -> Dictionary:
	var first_index := rng.randi_range(0, ITEMS.size() - 1)
	var second_index := (first_index + rng.randi_range(1, ITEMS.size() - 1)) % ITEMS.size()
	var first: Dictionary = ITEMS[first_index]
	var second: Dictionary = ITEMS[second_index]
	var first_price := rng.randi_range(min_price, max_price)
	var second_price := rng.randi_range(min_price, max_price)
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


static func _create_addition3(rng: RandomNumberGenerator, min_price: int, max_price: int) -> Dictionary:
	var pool: Array[int] = []
	for i in ITEMS.size():
		pool.append(i)
	var picks: Array[int] = []
	for i in 3:
		var at := rng.randi_range(0, pool.size() - 1)
		picks.append(pool[at])
		pool.remove_at(at)
	var first: Dictionary = ITEMS[picks[0]]
	var second: Dictionary = ITEMS[picks[1]]
	var third: Dictionary = ITEMS[picks[2]]
	var first_price := rng.randi_range(min_price, max_price)
	var second_price := rng.randi_range(min_price, max_price)
	var third_price := rng.randi_range(min_price, max_price)
	var answer := first_price + second_price + third_price
	var summary := "%s + %s + %s" % [first.name, second.name, third.name]
	return {
		"type": "add3",
		"summary": summary,
		"speech": _pick(rng, TOTAL_SPEECH) % summary,
		"rows": [
			{"label": String(first.name).capitalize(), "value": "%d koin" % first_price},
			{"label": String(second.name).capitalize(), "value": "%d koin" % second_price},
			{"label": String(third.name).capitalize(), "value": "%d koin" % third_price},
		],
		"total_label": "Total",
		"answer": answer,
		"reward": answer,
		"hint": "Jumlahkan ketiga harga barang.",
		"steps": "%d + %d + %d = %d koin" % [first_price, second_price, third_price, answer],
		"distractors": [first_price + second_price, answer + 1, answer - 1, answer + 10],
	}


static func _create_mul_add(rng: RandomNumberGenerator, min_quantity: int, max_quantity: int, min_price: int, max_price: int) -> Dictionary:
	var first_index := rng.randi_range(0, ITEMS.size() - 1)
	var second_index := (first_index + rng.randi_range(1, ITEMS.size() - 1)) % ITEMS.size()
	var first: Dictionary = ITEMS[first_index]
	var second: Dictionary = ITEMS[second_index]
	var quantity := rng.randi_range(min_quantity, max_quantity)
	var first_price := rng.randi_range(min_price, max_price)
	var second_price := rng.randi_range(min_price, max_price)
	var bulk := quantity * first_price
	var answer := bulk + second_price
	var summary := "%d %s %s + %s" % [quantity, first.unit, first.name, second.name]
	return {
		"type": "mul_add",
		"summary": summary,
		"speech": _pick(rng, TOTAL_SPEECH) % summary,
		"rows": [
			{"label": String(first.name).capitalize(), "value": "%d × %d koin" % [quantity, first_price]},
			{"label": String(second.name).capitalize(), "value": "%d koin" % second_price},
		],
		"total_label": "Total",
		"answer": answer,
		"reward": answer,
		"hint": "Kalikan jumlah dengan harga satuan, lalu tambahkan barang kedua.",
		"steps": "%d × %d + %d = %d + %d = %d koin" % [quantity, first_price, second_price, bulk, second_price, answer],
		"distractors": [bulk, first_price + second_price, answer + 1, answer - 1, answer + quantity],
	}


static func _create_missing(rng: RandomNumberGenerator, min_known: int, max_known: int, min_hidden: int, max_hidden: int) -> Dictionary:
	var first_index := rng.randi_range(0, ITEMS.size() - 1)
	var second_index := (first_index + rng.randi_range(1, ITEMS.size() - 1)) % ITEMS.size()
	var known: Dictionary = ITEMS[first_index]
	var hidden: Dictionary = ITEMS[second_index]
	var known_price := rng.randi_range(min_known, max_known)
	var hidden_price := rng.randi_range(min_hidden, max_hidden)
	var total := known_price + hidden_price
	var hidden_name := String(hidden.name)
	return {
		"type": "missing",
		"summary": "Harga %s?" % hidden_name,
		"speech": _pick(rng, MISSING_SPEECH) % [total, String(known.name), known_price, hidden_name],
		"rows": [
			{"label": "Total belanja", "value": "%d koin" % total},
			{"label": String(known.name).capitalize(), "value": "%d koin" % known_price},
		],
		"total_label": "Harga %s" % hidden_name,
		"answer": hidden_price,
		"reward": total,
		"hint": "Kurangi total belanja dengan harga barang yang sudah diketahui.",
		"steps": "%d − %d = %d koin" % [total, known_price, hidden_price],
		"distractors": [known_price, total, total + known_price, hidden_price + 1, hidden_price - 1],
	}


static func _create_change(rng: RandomNumberGenerator, min_total: int, max_total: int, paid: int) -> Dictionary:
	var total := rng.randi_range(min_total, max_total)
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


static func _create_discount(rng: RandomNumberGenerator, min_factor: int, max_factor: int) -> Dictionary:
	# A multiple of 20 keeps 10%, 20%, and 25% discounts in whole coins.
	var original_price := rng.randi_range(min_factor, max_factor) * 20
	var percentages: Array[int] = [10, 20, 25]
	var percentage: int = percentages[rng.randi_range(0, percentages.size() - 1)]
	var discount := floori(float(original_price * percentage) / 100.0)
	var final_price := original_price - discount
	return {
		"type": "discount",
		"summary": "%d%% diskon" % percentage,
		"speech": "Harga barang %d koin, sedang diskon %d%%. Berapa harga setelah diskon?" % [original_price, percentage],
		"rows": [
			{"label": "Harga awal", "value": "%d koin" % original_price},
			{"label": "Promo diskon", "value": "%d%%" % percentage},
			{"label": "Potongan harga", "value": "%d koin" % discount},
		],
		"total_label": "Harga setelah diskon",
		"answer": final_price,
		"reward": original_price,
		"hint": "Hitung besar potongan dari persentase, lalu kurangi harga awal.",
		"steps": "%d × %d%% = %d; %d − %d = %d koin" % [original_price, percentage, discount, original_price, discount, final_price],
		"distractors": [discount, original_price, final_price + 1, final_price - 1],
	}

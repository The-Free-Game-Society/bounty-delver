class_name Inventory

var item_amounts: Dictionary[Item, int] = {}


func add_item(item: Item, n: int = 1):
	if item_amounts.has(item):
		item_amounts[item] += n
	item_amounts[item] = n


func remove_item(item: Item, n: int = 1):
	assert(item_amounts.has(item))
	assert(item_amounts[item] >= n)
	item_amounts[item] -= n
	if item_amounts[item] == 0:
		item_amounts.erase(item)

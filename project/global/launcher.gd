extends Node


func _ready() -> void:
	Timers.create_timer("autosave", 120, SaveManager.fast_save, true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup.call_deferred()


func _setup() -> void:
	if SaveManager.load_game():
		SignalBus.buy_succeeded.emit()
	else:
		for slot in GameData.preset_inventory.slots:
			PersistentData.inventory.add_item(slot.item, slot.amount)

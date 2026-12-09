extends Node

var report: Report
var money: int = 0
var inventory: Inventory

var tutorial: bool = true:
	set(v):
		if v != tutorial:
			tutorial = v
			SignalBus.tutorial_changed.emit()

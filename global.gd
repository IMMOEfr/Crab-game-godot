extends Node

var high_min: int = 0
var high_sec: int = 0

func update_high_score(current_min, current_sec):

	if current_min >= high_min:
		if current_sec > high_sec:
			high_min = current_min
			high_sec = current_sec
			

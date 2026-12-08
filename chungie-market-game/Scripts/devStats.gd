class_name DevStats
extends Resource

signal died(dev: DevStats)
enum Role {LEAD_DEV, CONCEPT, ARTIST, COMPOSER}
var role: Role = Role.LEAD_DEV #default, will change with hiring script.
var first_name: String = ""
var last_name: String = ""
var health: int = 100
var skill_level: int = 1
var alive: bool = true

func take_damage(dmgAmount: int)-> void: #change int value to based upon disease meter
	if not alive:
		return
	health -= dmgAmount
	if health <= 0:
		health = 0
		alive = false
		died.emit(self)

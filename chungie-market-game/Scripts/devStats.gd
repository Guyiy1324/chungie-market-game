class_name DevStats
extends Resource

enum Role {LEAD_DEV, CONCEPT, ARTIST, COMPOSER}
var role: Role = Role.LEAD_DEV #default, will change with hiring script.
var first_name: String = ""
var last_name: String = ""
var health: int = 100
var skill_level: int = 1
var alive: bool = true
#(leo) the damage variable you asked for Idk what you wanted
var damage: float

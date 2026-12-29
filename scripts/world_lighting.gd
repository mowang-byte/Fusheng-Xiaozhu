extends RefCounted
## Readable golden dawn, warm dusk, and genuinely deep blue night.
## Pure visual function: never advances time or modifies world state.
const NIGHT:=Color(.45,.52,.77,1)
const DAWN:=Color(.98,.90,.83,1)
const DUSK:=Color(.92,.78,.68,1)
static func ambient(minute:int)->Color:
	if minute<300:return NIGHT
	if minute<360:return NIGHT.lerp(DAWN,float(minute-300)/60.0)
	if minute<420:return DAWN.lerp(Color.WHITE,float(minute-360)/60.0)
	if minute<1080:return Color.WHITE
	if minute<1140:return Color.WHITE.lerp(DUSK,float(minute-1080)/60.0)
	if minute<1320:return DUSK.lerp(NIGHT,float(minute-1140)/180.0)
	return NIGHT

static func lantern_strength(minute:int)->float:
	if minute<300:return .90
	if minute<360:return .90*(1.0-float(minute-300)/60.0)
	if minute<1080:return 0.0
	return .90*clampf(float(minute-1080)/240.0,0.0,1.0)

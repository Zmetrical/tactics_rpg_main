extends RefCounted
## What a place shows on arrival, now and then: found, not told (docs/decisions/2026-11-02-found-not-told.md). Data only; edit freely.
## Picked by a hash of the seed and the location, so a place always says the same thing, and no game rng is touched.

const CHANCE_IN := 4   # about one location in this many has a line

const LINES: Array[String] = [
	"A gravestone, the name cut away with care.",
	"Nine graves in a row. All nine are empty.",
	"A grave, freshly dug. It was never used.",
	"A signpost. Every arm points to the castle, and every arm has been hacked short.",
	"A sign: OSWIN'S ROAD. Someone has scratched out the name, and someone else has cut it back in.",
	"A sign, in a careful hand: Do not stop here to carry anything.",
	"A wayside shrine. The offerings are all left hands of gloves.",
	"A shrine with three empty niches, one of them smashed.",
	"A shrine. The candle stubs are old, and the wax is still soft.",
	"A pale stone sits by the path. People have worn a track around it.",
	"A stone cut with a tally, row upon row. The last row stops halfway.",
	"Three banners, faded to one colour.",
	"Two banners sewn together, badly. Someone cut them apart again.",
	"A boot, set neatly by the road. There is another further on.",
	"A helmet on a pole. It faces the castle.",
	"A cart loaded with shovels. None have been used.",
	"Someone has swept this road, recently, for no one.",
	"A burned tax roll. The sum at the bottom is still legible, and it is very large.",
	"A marker: HERE THE THIRD OATH. The rest has been cut away.",
	"A child's rhyme scratched on a wall: one for the gate, two for the gate, three for the grave.",
	"A well with a lid nailed shut. The nails are on the inside.",
	"An orc's axe, driven into a stone. Nobody has taken it, and it isn't rusting.",
	"A tally of kings on a door. The same name, again and again.",
	"A deserter's coat, folded. The badge has been unpicked.",
	"Crows, but they stay well back from the pale stones.",
	"A cold hearth with a bed made beside it. The blanket is years old and hasn't rotted.",
	"A bell with no clapper, hung where anyone could reach it.",
	"Someone has carved KEEP WALKING into the bridge rail, and again underneath, and again.",
	"A royal seal in the mud. It has been pressed here on purpose.",
	"A gate post, no gate. Fresh rope on it, tied in a mourner's knot.",
]

## The choices at the end of a run: id -> [label, the one line of result]. Nothing explains them.
const ENDINGS := {
	&"take": ["Take the crown", "It fits. It has always fit."],
	&"break": ["Break it", "It breaks easily. Across the island, the pale stones crack."],
	&"leave": ["Leave it", "The gate shuts behind you. Someone else is already on the road."],
}

## The line for this place, or "" for most places.
static func line_for(run_seed: int, location: int) -> String:
	var h := absi(hash([run_seed, location, "found"]))
	if h % CHANCE_IN != 0:
		return ""
	return LINES[(h / CHANCE_IN) % LINES.size()]

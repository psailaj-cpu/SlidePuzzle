import Foundation

/// Curated common English words (3–7 letters) for Crossword Jam, embedded as
/// source so the app stays asset-free. Parsed once into a Set for O(1) lookup.
enum CJWordList {
    /// All valid words, lowercased.
    static let all: Set<String> = Set(
        raw.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)
    )

    /// A stable, sorted array — used for deterministic base-word iteration.
    static let sorted: [String] = all.sorted()

    private static let raw = """
ace ache acid acre act add ado age ago aid ail aim air alcove ale all amp anchor and animal
animate ant antenna any ape apt arc are ark arm art artist ash ask asp ate atom aunt auto
ave awe axe aye bad bag bake bald ball balloon balm band bane bang bank bar bare barn base
bash basket bat bath bay beacon bead beak beam bean bear beat bed bedroom bee beef been beer
beet beetle bell belt bend bent best bet bid big bike bile bill bin bind bird bishop bit
bite blanket blob blot blow blue blur boa boar boat body bog boil bold bolt bond bone bony
book boom boot bore born boss bot bottle bow bowl box boy brag bran branch brat bread break
brew brick bride bridge brim broke broom brow brown bucket bud bug bulb bulk bull bump bun
bunk burn bus bush bust busy but butter button buy buzz cab cabinet caboose cage cake calf
call calm came camera camp can candle cane canvas cap cape captain car caravan carbon card
care carpet carrot cart cascade case cash cast castle cat cattle cave ceiling cell cellar
cement census cent chai chair chalk champ chance change channel chap chapter charge charm
chart chase cheap cheat check cheek cheese chef cherry chess chest chew chick chicken chief
child chill chin chip chirp chop chore chose chow chunk cider cigar cinch circle city clad
claim clam clap clash class claw clay clean clear cleat clerk click cliff climb cling clip
cloak clock clog clone close closet cloth cloud clout clove clover clown club clue clump
cluster coach coal coast coat cob cock code coffee coil coin cola cold colt column comb
combat come compass concert cone cook cool cop cope copy cord core cork corn cornet cost cot
cotton couch cough count court cousin cove cow cozy crab crack cradle craft cramp crane
crank crash crate crawl crayon craze creak cream creek creep crept crest crew crib cricket
crime crimson crisp crop cross crow crowd crown crude cruel crumb crush crust cry crystal
cub cube cue cuff cup curb curd cure curl curse curve cut cute cyclone dab dad daily dairy
dam damp dance dandy danger dare dark darn dart dash date dawn day dazzle dead deal dean
dear debt deck deed deep deer den dent dentist deny desk dial diamond dice die diet dig dim
dime din dine dinner dip dire dirt dish disk ditch dive dock doctor dodge doe dog doll
dollar dolphin dome done door dorm dose dot dove down doze drab draft drag dragon drain
drama drank draw dread dream dress drew dried drift drill drink drip drive drizzle drone
drop drove drown drug drum dry dryer duck due duel dug duke dull dumb dune dung dungeon dunk
dusk dust duty dwarf dye each ear earl earn ease east eastern easy eat echo edge editor eel
egg ego elbow elder elf elk else elude ember emit emperor empty end engine enter entry envy
epic equal era erase err escape even event ever evil exam exit expand extra eye fable fabric
face fact factory fade fail fair fairy faith fake falcon fall fame family fan fang fantasy
far fare farm farmer fast fat fate fault fawn fear feast feat feather feature fed fee feed
feel feet fell fellow felt fence fend fender fern fetch fever few fib field fiend fig fight
file fill film filth fin find fine finger fink fire firm first fish fist fit five fix fizz
flag flair flake flame flannel flap flash flask flat flaw flea fled flee flesh flew flick
flint flip float flock flood floor flop flour flow flower fluff fluid flung flush flute fly
foam foe fog foil fold folk food fool foot for force forest fork form formal fort fossil
found four fowl fox frame free fresh fret frog from front frost frown froze fruit fry fudge
fuel full fume fun fund fur fury fuse fuzz gain gala galaxy gale gall gallery game gang gap
gape garb garden garlic gate gateway gather gave gaze gear gem gene general gentle germ
gesture get ghost giant gift gig gill gilt ginger giraffe girl give glacier glad gland glare
glass glaze gleam glide glider glint gloat global globe gloom glory gloss glove glow glue
goad goal goat goblet god gold golden golf gone gong good goose gopher gore gorilla gory
gosh got govern gown grab grace grade grader grain grand granite grant grape graph grasp
grass grave gray graze great greed green greet grew grid grief grill grim grin grind grip
grit groan groom groove grope gross ground group grove growl grown grub gruff grunt guard
guess guest guide guilt guitar gulf gull gulp gum gun gush gust gut guy gym hail hair half
hall halo halt ham hammer hamper hand hang hanger happy harbor hard hare harm harmony harp
harsh harvest haste hat hatch hate haul have haven havoc hawk hay hazard haze head heal
health heap hear heart heat heavy heck heed heel heft heir held hell helm help hen herb herd
here hero hers hex hey hid hidden hide high hike hill hilt hint hip hire hiss hit hive hoax
hobby hoe hog hold holder hole holiday hollow holy home honest honey hood hoof hook hoop hop
hope horn horse hose host hot hound hour house hover how howl hub hue hug huge hulk hull hum
hump hunch hunt hunter hurl hurt hush hut hydrant ice iceberg icon icy idea idle idol ill
image imp inch income index indoor infect injury ink inn insect into iron island isle item
its ivory ivy jab jack jacket jade jaguar jail jam jar jaw jazz jean jeep jelly jerk jersey
jest jet jewel job jockey jog join joint joke jolly jolt jot journey joy judge juice july
jump june jungle junk jupiter jury just keen keep kelp kept kettle key kick kid kidney kill
kilt kind king kingdom kiss kit kitchen kite kitten kiwi knee kneel knew knife knight knit
knob knock knot know lab lace lack lad ladder lady lagoon laid lair lake lamb lamp land lane
lantern lap lapse laptop lard large lark lash last late lately latter laugh lava law lawn
lawyer lay lazy lead leader leaf league leak lean leap learn lease leash least leave led
ledge leek left leg legend lemon lend lens lent leopard less lesson let letter lettuce level
lever library lice lick lid lie life lift light like limb lime limit limp line link lint
lion lip lisp list lit live lizard load loaf loan lob lock locket locust lodge loft log
logic lone lonely long look loom loop loose loot lord lore lose loss lost lot lotus loud
love low loyal luck lumber lump lunar lunch lung lure lurk lush lust lute lynx machine mad
made magic magnet maid mail main make male mall mallet malt mammal mammoth man manage mane
manner mansion many map maple mar marble march mare margin marine mariner mark market mars
mascot mash mask mast master mat match mate math matter maze meadow meal mean meat medal
meet mellow melody melon melt member memory men mend mentor menu mercy mere merge merit
mermaid mesh mess met metal meter method mice mid middle midst might mighty mild mildew mile
milk mill mind mine mineral mingle mint minus minute mirror mission mist mister mitten mix
moan moat mob mock mode model modest moist mold mole mom moment money monk monkey monster
month mood moon moor moose moral more morn morning mortar moss most moth mother motion motor
mound mount mouse mouth move movie mow much mud muffin mug mule mummy mumps munch mural
muscle muse museum mush music musk must mustang mustard mute mutt mutter mystery myth nail
name nap nape napkin narrow nasty native natural nature navy near neat neck need needle neon
nephew neptune nerve nest net network never new news newt next nice niche nick nickel night
nine nip node noise none noodle noon nor north nose nosy not note notice noun nova now nudge
null numb number nurse nut oak oar oat oath obey object ocean october octopus odd odor off
offer office often oil okay old olive omit once one onion online only onto ooze open opera
opt oral orange orbit orchid ore organ organic orphan oscar other otter ought ounce our oust
out outfit oval oven over owl own oxygen pace pack packet pact pad paddle page paid pail
pain paint pair pal palace pale palm pan pancake panda pane panel pang panic pant panther
paper parade pardon parent park parlor parole parrot part party pass past paste pat patch
path patio patrol pattern pause paw pawn pay pea peace peach peacock peak peal pear pearl
peat pebble peck peel peer peg pelican pelt pen pencil penguin penny pep pepper perch peril
period perk pest pet petal phantom phase phone photo piano pick pickle picnic picture pie
piece pier pig pigeon pike pile pill pillow pilot pin pinch pine ping pink pint pioneer pipe
pirate pit pitch pity pixel pizza place plaid plain plan plane planet plank plant plasma
plastic plate play player plaza plea plead pleat pledge plenty plot plow pluck plug plum
plumb plume plump plunge plus pocket pod poem poet point poise poison poke polar pole police
polish poll pollen pond pony pool poor pop popcorn poplar porch pore pork port portal pose
posh post pot potato pouch pound pour pout powder power pray premium press prey price pride
prime prince print printer prior prism prison prize probe prod program prom promise prong
proof prop prose proud prove prowl prune pry pub public puck pudding puff pull pulp pulse
pump pumpkin punch punk pup pupil puppet puppy pure purge purple purse push put putt puzzle
pyramid quack quail quake qualm quart quarter quash queen query quest queue quick quiet
quill quilt quip quit quiz quote rabbit race rack racket radar radio radish raft rag rage
raid rail rain rainbow raise rake rally ram ramp ran ranch random range rank ransom rant rap
rare rash rat rate rave ravine raw ray razor reach reactor read real realm ream reap rear
reason rebel recall recipe record red reed reef reek reel refer region reign rein relate
relax relay relic rely remark remedy remit renew rent repair report rescue rest result
reward rhino rhyme rib ribbon rice rich rid ride ridge rift rig right rigid rim rind ring
rinse riot rip ripe ripple rise risk rival river road roam roar roast rob robe robin robot
rock rocket rod rode rogue role roll roller roof rook room roost rooster root rope rose rosy
rot rough round route rove row royal rub rubber ruby rudder rude rug ruin rule rum run rung
runt rush rust rut sack sad saddle safari safe saga sage said sail sailor saint sake salad
sale salmon salt same sample sand sandal sandbox sane sang sank sap sash sat sauce savage
save saw say scab scale scalp scan scar scarce scare scarf scarlet scene scent scheme school
science scoff scold scoop scooter scope score scorn scout scowl scrap scream screen screw
scrub scuba sea seal seam search seaside seat secret sector sedan seed seek seem seen seep
seize self sell send senior sense sent sermon servant serve set settle seven sew shack shade
shadow shaft shake shale shall shame shape share shark sharp shatter shave shawl she shear
shed sheep sheer sheet shelf shell shelter shield shift shine shiny ship shirt shock shoe
shone shook shoot shop shore short shot should shout shove show shown shred shrimp shrine
shrink shrub shrug shut shy sick side siege sieve sift sigh sight sign signal silk sill
silly silo silt silver simple sin since sing singer sip sir siren sister sit site six size
skate sketch ski skid skill skin skip skirt skit skull sky slab slack slain slalom slam
slang slant slap slash slate slave sled sleek sleep sleet slept slice slick slide slim slime
slip slit slogan slop slope slot sloth slow slug slum slump slur slush sly small smart smash
smear smell smile smirk smog smoke smooth snack snag snail snake snap snare snarl sneak
sneer sniff snip snob snoop snooze snore snort snout snow snub snug soak soap soar sob sober
social sock soda sofa soft soften soil sold soldier sole solid solo solve some son sonata
song soon soot sore sorry sort soul sound soup sour source south sow space spade span spare
spark spawn speak spear speck sped spell spend spent sperm spice spider spike spill spin
spine spiral spite splash spleen split spoil spoke sponge spoof spook spool spoon sport spot
spout spray spread spring sprint sprout spry spun spur spy squad square squash squeak squid
squire stab stable stack staff stage stain stair stake stale stalk stall stamp stand star
stare stark start stash state station statue stay steady steak steal steam steel steep steer
stellar stem step stereo stern stew stick sticky stiff still stilt sting stink stir stitch
stock stole stomp stone stood stool stoop stop store storm stormy story stout stove strain
strand straw stray streak stream street stress strict strike string strip stripe strive
stroke strong struck strut stub stuck stud student studio study stuff stump stun stung stunt
style subject subway sudden suede sugar suit sulk sum summer sun sunk sunny sunset super
supper sure surf survey swab swamp swan swap swarm swat sway swear sweat sweep sweet swell
swept swift swim swine swing swipe swirl swish switch swivel swoop sword swore sworn swum
symbol sync system table tablet tacit tack tackle taco tact tag tail tailor take tale talent
talk tall tame tan tang tangle tank tap tape tar target tarp tart task taste taunt taut
tavern tax taxi tea teach teacher team tear tease tech teeth tell temple ten tend tender
tennis tense tent term test text texture than thank that thaw theater theft their them theme
then there these they thick thief thigh thin thing think third thorn those thread threat
three threw throat throne throw thrust thumb thump thunder thus tick ticket tidal tide tidy
tie tiger tight tile till tilt timber time tin tinsel tint tiny tip tire tissue toad toast
today toe tofu toil toilet token told toll tomato tomb tone tong tongue tonic tonight took
tool tooth top topic torch torn tornado toss total tote toucan touch tough tour tow towel
tower town toxic toy trace track trade trail train trait tram trap trash travel tray tread
treat tree trek trend trial tribe trick trim trio trip trod troop trophy trot trout truce
truck true trump trumpet trunk trust truth try tub tube tuck tug tulip tumble tuna tune
tunic tunnel turf turkey turmoil turn turtle tusk tutor tux twang tweak tweed twelve twenty
twice twig twin twine twirl twist two tying type tyrant ugly ulcer umpire uncle under undo
unfold uniform unify union unique unit unite united unlock until unzip update upon upper
upward urban urge urgent use usher usual utility utter vacuum vague vain vale valid valley
value valve vampire van vane vanish vary vase vast vat veil vein velvet vend vendor venom
vent verb verse very vessel vest vet veto via vial vibe vice victor video view vigor vile
villa village vine vinyl viola violet violin viper viral virtue virus visa vise vision visit
vista vital vitamin vivid vocal vodka vogue voice void volcano volt vote vouch vow vowel
voyage wad wade wafer waffle wag wage wagon wail waist wait wake walk wall walnut waltz wand
wander want war ward warden ware warm warn warp warrior wart wary was wash wasp waste watch
water wave wax way weak wealth wean wear weary weasel weather weave weaver web webbing wed
wedge weed week weep weigh weird weld well went wept were west western wet whale wharf what
wheat wheel when where which whiff while whim whine whip whirl whisk whisker whisper white
who whole whom whoop whose why wick wide widow width wield wife wig wild will wilt win wince
winch wind window wine wing wink winner winter wipe wire wisdom wise wish wisp wit witch
with wizard woe wok woke wolf woman womb won wonder wood wooden wool word wore work world
worm worn worry worse worst worth would wound woven wow wrap wreck wren wring wrist write
wrong wrote yacht yak yam yank yard yarn yawn year yeast yell yellow yelp yes yet yield yoga
yogurt yoke yolk yonder you young your youth zeal zealous zebra zephyr zero zest zigzag zinc
zip zombie zone zoo zoom
"""
}

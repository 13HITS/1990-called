' Title: Ladder
' Kind: Daily
' About: Climb from one word to another, a letter at a time. New each day.
' Keys: Arrows choose a place and a letter, or type it. Enter takes the word. Space opens the menu, Esc goes back.
' Touch: Tap or hold the place above or below a letter to turn it. Then tap the ladder to take the word. Buttons: keyboard, enter
DEFINT A-Z
CONST GAME = "LADDER", NICENAME = "Ladder"
CONST GOODBYE = "The ladder is back tomorrow."
CONST RULES = "Change one letter at a time. Every step must be a real word."
CONST MAXWORDS = 650          ' Room for the words below
CONST MAXSTEPS = 60           ' On the longest ladder

' For each day of the week, from Monday: how hard it is, and how many steps it takes at least.
LevelData:
DATA easy, 3,  easy, 4,  fair, 4,  fair, 5,  tricky, 6,  hard, 7,  very hard, 8

KeyData:
DATA "Arrows  choose a", "        letter", "A to Z  or type it", "Enter   take the word"
DATA "Space   this menu", "Esc     go back"

CONST MAXDAYS = 1500          ' How many results the file keeps
CONST PLAYING = 0, SOLVED = 1, GAVEUP = 2, AWAY = 3       ' How the game stands
CONST ONTIME = 1, LATE = 2, SEEN = 3          ' How a day ended: SEEN is given up

DIM SHARED shape(32 TO 126, 15), bit(8)       ' Letters for BigText
DIM SHARED today, puzzle, weekday             ' Days have numbers. 1 is 1 January 1990
DIM SHARED made                               ' The puzzle that is ready to play, or 0
DIM SHARED ending, seconds, hints, said       ' said is -1 if there is a message to wipe out
DIM SHARED menu$(4), menuAt, menuOpen, sure
DIM SHARED tapX, tapY                         ' Where the screen was touched
' The results: the day, seconds, hints and how it ended. They are in the file too
DIM SHARED dayOf(MAXDAYS + 1), timeOf(MAXDAYS + 1), hintsOf(MAXDAYS + 1), kindOf(MAXDAYS + 1)
DIM SHARED extra, extraOf(MAXDAYS + 1)
DIM SHARED results, streak, longest, trouble

' The words. A pair of letters is kept in one number, so that two words are compared quickly
DIM SHARED word$(MAXWORDS), words, pair1(MAXWORDS), pair2(MAXWORDS)
DIM SHARED far(MAXWORDS)                      ' How many steps a word is away from the goal, or -1
DIM SHARED start, goal, fewest                ' The day's two words, and the steps between them
DIM SHARED climb$(MAXSTEPS), steps             ' The words on the ladder. Number 0 is the start
DIM SHARED entry$, place                      ' The word that is being made, and which letter
DIM SHARED turning, turnAt#                   ' For a finger that is held above or below it
DIM SHARED helper, helped                     ' The best word to come, and what a hint has told
DIM SHARED houseY, rungs                      ' Where the tree house is, and for Working

SCREEN 12
PEN ON
LoadFont
SetColours
Prepare
today = DayNumber
puzzle = today
LoadResults
DO
  DrawTitle
  ChooseDay
  IF puzzle = 0 THEN EXIT DO
  PlayPuzzle
LOOP
SCREEN 0
PRINT GOODBYE
END

FileTrouble:                  ' Errors with files come here, and the program goes on
trouble = -1
RESUME NEXT

' Red, green and blue, from 0 to 63, for each of the sixteen colours.
' 0 is the sky, 15 the dark ink, 1 to 3 are wood, 4 and 5 grass, 6 the roof.
ColourData:
DATA 43,55,63,  45,29,14,  28,17,7,  61,51,33,  25,48,18,  13,33,11,  50,13,11,  15,28,45
DATA 57,62,63,  63,58,45,  63,55,17,  63,63,63,  33,46,58,  60,8,8,  59,21,5,  5,9,24

' The words of the ladders, each with its clue. Those that are only one letter apart make the
' steps, so a new word is useful if it has such neighbours.
WordData:
DATA BAKE, "Make bread", CAKE, "It has candles once a year", FAKE, "Not genuine"
DATA LAKE, "Water with land all around it", MAKE, "Build or create", RAKE, "It gathers fallen leaves"
DATA SAKE, "For goodness' ...", TAKE, "The opposite of give", WAKE, "Stop sleeping", WOKE, "Opened your eyes"
DATA BALE, "Hay tied into a block", GALE, "A very strong wind", MALE, "Like a ram or a rooster"
DATA PALE, "With little color", SALE, "When prices drop", TALE, "A story", BALL, "You throw or kick it"
DATA CALL, "Phone somebody", FALL, "The season after summer", HALL, "A big room, or a corridor"
DATA MALL, "Many stores under one roof", TALL, "Like a giraffe", WALL, "It holds up the roof", CAME, "Arrived"
DATA FAME, "What a star enjoys", GAME, "Chess, for example", LAME, "Like a weak excuse"
DATA NAME, "What people call you", SAME, "Not different", TAME, "Not wild", CANE, "A walking stick"
DATA LANE, "A narrow road", MANE, "A lion's hair", PANE, "The glass of a window", SANE, "Of sound mind"
DATA BAND, "It plays music", HAND, "It has five fingers", LAND, "What a sailor longs to see"
DATA SAND, "A beach is made of it", WAND, "A magician waves it", BANK, "It looks after your money"
DATA RANK, "Sergeant, for example", TANK, "It holds gas, or fish", CARD, "Ace of hearts, for example"
DATA HARD, "Difficult, or like stone", WARD, "Part of a hospital", YARD, "Three feet"
DATA BARE, "Without any clothes on", CARE, "Look after somebody", DARE, "Be brave enough"
DATA FARE, "What a taxi ride costs", HARE, "It lost to the tortoise", MARE, "A female horse"
DATA RARE, "Seldom seen", BARK, "A dog's voice, or a tree's skin", DARK, "Without light"
DATA MARK, "A grade, or a stain", PARK, "Leave the car", FARM, "Cows and tractors are here", HARM, "Damage"
DATA WARM, "Between cool and hot", BARN, "Where a farmer keeps hay", YARN, "What you knit with"
DATA WARN, "Tell of danger", CART, "A horse pulls it", DART, "Thrown at a round board", PART, "Not the whole"
DATA CASH, "Coins and bills", DASH, "A short, fast run", WASH, "Use soap and water"
DATA CAST, "The actors in a play", FAST, "Quick", LAST, "After all the others", MAST, "It holds up a sail"
DATA PAST, "What is history", VAST, "Enormous", EAST, "Where the sun rises", DATE, "Month, day and year"
DATA FATE, "What must happen", GATE, "A door in a fence", LATE, "Not on time", MATE, "The end of a chess game"
DATA RATE, "How fast something happens", CAVE, "Where bats sleep", GAVE, "Handed over as a present"
DATA SAVE, "Put money aside", WAVE, "Surfers wait for one", HEAD, "It wears the hat", LEAD, "Go in front"
DATA READ, "Enjoy a book", LOAD, "What a truck carries", ROAD, "Cars drive on it"
DATA TOAD, "Like a frog, but with warts", DEAL, "Hand out the cards", HEAL, "Get well again"
DATA MEAL, "Breakfast, for example", REAL, "Not imagined", SEAL, "It balances a ball on its nose"
DATA BEAM, "A ray of light", TEAM, "Nine players, in baseball", SEAM, "Where cloth is sewn together"
DATA BEAR, "It sleeps through the winter", DEAR, "How a letter begins", FEAR, "What a hero doesn't show"
DATA GEAR, "Shift it to go faster", HEAR, "Use your ears", NEAR, "Not far"
DATA PEAR, "A fruit that is thin at the top", TEAR, "It runs down your cheek", WEAR, "Have clothes on"
DATA YEAR, "Twelve months", BEAT, "What a drummer keeps", HEAT, "What an oven gives"
DATA MEAT, "A butcher sells it", NEAT, "Tidy", SEAT, "Something to sit on", FEED, "Give food to"
DATA NEED, "Can't do without", SEED, "A plant grows from it", WEED, "Not welcome in the garden"
DATA FEEL, "Touch, or have an emotion", HEEL, "The back of the foot", PEEL, "Take the skin off an orange"
DATA REEL, "Fishing line is wound on it", DEEP, "A long way down", KEEP, "Don't give away"
DATA BEEP, "The sound of a machine", WEEP, "Shed tears", BELL, "It rings", FELL, "Tripped and went down"
DATA TELL, "Let somebody know", WELL, "Water comes up from it", CELL, "A prisoner sits in it"
DATA SELL, "What stores do", YELL, "Shout loudly", BELT, "It holds your pants up"
DATA FELT, "Cloth for hats, not woven", MELT, "What ice does in the sun", BEND, "Make a curve"
DATA LEND, "Give, but want it back", SEND, "Mail a letter", MEND, "Repair"
DATA TEND, "Look after, as a shepherd does", RENT, "Paid for an apartment each month", SENT, "Put in the mail"
DATA TENT, "You sleep in it when camping", WENT, "Didn't stay", BENT, "Not straight"
DATA CENT, "What a penny is worth", BEST, "Better than all others", NEST, "Eggs lie in it"
DATA REST, "Take a break", TEST, "An exam", WEST, "Where the sun sets", PEST, "A bug that bothers people"
DATA VEST, "It has no sleeves", DICE, "They have dots on six sides", MICE, "Cats chase them", NICE, "Friendly"
DATA RICE, "Sushi is made with it", KICK, "Use your foot on the ball", PICK, "Choose, or gather apples"
DATA SICK, "Ill", TICK, "The sound of a clock", LICK, "Taste an ice cream", HIDE, "Go where nobody finds you"
DATA RIDE, "Sit on a horse", SIDE, "A cube has six of them", TIDE, "The sea coming and going"
DATA WIDE, "The opposite of narrow", FILE, "Papers are kept in it", MILE, "It has 5,280 feet", PILE, "A heap"
DATA TILE, "It lies on a roof or a floor", BILL, "What you owe, or a dollar", FILL, "Make it full"
DATA HILL, "Smaller than a mountain", MILL, "Grain becomes flour in it", PILL, "Medicine to swallow"
DATA WILL, "It says who inherits", DIME, "A tenth of a dollar", LIME, "A green, sour fruit"
DATA TIME, "A clock shows it", BIND, "Tie together", FIND, "End a search with success", KIND, "Good to others"
DATA MIND, "Where thoughts are", WIND, "It moves the clouds", DINE, "Have an elegant dinner"
DATA FINE, "What you pay for speeding", LINE, "Straight, from A to B", MINE, "Coal comes out of it"
DATA NINE, "Three times three", PINE, "A tree with needles", WINE, "It's made from grapes"
DATA KING, "He moves one square in chess", RING, "Worn on a finger", SING, "Use your voice in a choir"
DATA WING, "A bird has two", LINK, "One piece of a chain", PINK, "The color of a flamingo"
DATA SINK, "Go down in water", WINK, "Close one eye", HINT, "You can ask for one here"
DATA MINT, "A cool taste, as in toothpaste", FIRE, "It needs wood and a match", HIRE, "Give somebody a job"
DATA TIRE, "A car has four of them", WIRE, "Electricity runs through it", DISH, "A plate, or the food on it"
DATA FISH, "It breathes in water", WISH, "A fairy grants you one", LIST, "What Santa checks twice"
DATA MIST, "Thin fog", FIST, "A closed hand", DIVE, "Jump in head first", FIVE, "Fingers on a hand"
DATA LIVE, "Be alive", BOAT, "It floats", COAT, "Worn over all else in winter"
DATA GOAT, "It has horns and a beard", BOLD, "Brave", COLD, "Like ice", FOLD, "What you do with a napkin"
DATA GOLD, "The first medal is made of it", HOLD, "Have in your hands", SOLD, "No longer for sale"
DATA TOLD, "Let somebody know, yesterday", HOLE, "A donut has one", MOLE, "It digs under the lawn"
DATA POLE, "A flag flies on it", ROLE, "An actor plays it", SOLE, "The bottom of a shoe"
DATA BONE, "A dog buries it", CONE, "Ice cream is served in it", TONE, "A sound of one pitch", ZONE, "An area"
DATA GONE, "Not here any more", DONE, "Finished", BOOK, "It has pages", COOK, "The person in the kitchen"
DATA HOOK, "A coat hangs on it", LOOK, "Use your eyes", COOL, "Between warm and cold", POOL, "You swim in it"
DATA TOOL, "A hammer, for example", WOOL, "A sheep gives it", ROOM, "A house has several"
DATA ZOOM, "Make the picture come closer", BOOM, "The sound of an explosion", BOOT, "Worn in snow or mud"
DATA FOOT, "It has five toes", ROOT, "A tree drinks through it", CORD, "A thin rope"
DATA FORD, "Where you can wade the river", LORD, "A nobleman", WORD, "You are looking for one"
DATA CORE, "What is left of an apple", MORE, "Not less", SORE, "It hurts", WORE, "Had clothes on"
DATA TORE, "Ripped", CORK, "It closes a wine bottle", FORK, "It lies beside the knife"
DATA WORK, "What you do in an office", CORN, "It pops at the movies", HORN, "A unicorn has just one"
DATA TORN, "Ripped, like old jeans", WORN, "Old and used", BORN, "What happened on a birthday"
DATA PORT, "Ships come in here", SORT, "Put in order", HOSE, "It waters the garden"
DATA NOSE, "It's in the middle of the face", ROSE, "A flower with thorns", POSE, "Stand still for a painter"
DATA LOSE, "Not win", COST, "The price", HOST, "The one who invites the guests"
DATA LOST, "Without a map in the woods", MOST, "Nearly all", POST, "A fence stands on more than one"
DATA DOVE, "A white bird of peace", LOVE, "Hearts stand for it", MOVE, "Go to another place"
DATA DUCK, "It quacks", LUCK, "A four-leaf clover brings it", TUCK, "... in: put to bed"
DATA BULL, "A cow's husband", FULL, "Nothing more fits in", PULL, "The opposite of push"
DATA BUMP, "It slows cars down", JUMP, "What a kangaroo does", DUMP, "Where trash goes"
DATA LUMP, "One piece of sugar", PUMP, "It puts air in a tire", CAMP, "Tents around a fire"
DATA LAMP, "It lights the room", DAMP, "A little wet", LIMP, "Walk with a sore foot", TUNE, "A melody"
DATA DUNE, "A hill of sand", JUNE, "The month after May", BURN, "What toast can do", TURN, "Go left or right"
DATA DUST, "It lies on top of the shelf", JUST, "Fair", MUST, "Has to", RUST, "Old iron turns into it"
DATA GUST, "A sudden blow of wind", BUSH, "Smaller than a tree", PUSH, "The opposite of pull"
DATA RUSH, "Be in a great hurry", SHIP, "It crosses the ocean", SHOP, "Go to the mall to buy things"
DATA SHOE, "It has a sole and laces", SHOW, "Let somebody see", SNOW, "White, and good for skiing"
DATA SLOW, "Like a snail", FLOW, "What rivers do", GLOW, "What embers do", GROW, "Get bigger"
DATA CROW, "A black bird", BLOW, "Put out a candle", KNOW, "Be sure of it", STOP, "A red sign says it"
DATA STEP, "One stair", STEM, "A flower stands on it", STEW, "Meat cooked for hours"
DATA SLIP, "What you do on ice", CLIP, "It holds papers together", SKIP, "Leave out, or jump a rope"
DATA CHIP, "A thin slice of fried potato", WHIP, "Beat cream until it's stiff", CHOP, "Cut wood with an axe"
DATA DROP, "Let fall", CROP, "What a farmer harvests", TRIP, "A short journey"
DATA DRIP, "What a leaky faucet does", GRIP, "Hold on tightly", SNAP, "Break with a sharp sound"
DATA SOAP, "It makes bubbles in the bath", SOUP, "You eat it with a spoon", SOUR, "Like a lemon"
DATA HOUR, "Sixty minutes", FOUR, "The legs of a table", POUR, "Get tea into the cup"
DATA TOUR, "A trip with a guide", STAR, "It twinkles at night", STIR, "Use a spoon in the cup"
DATA SCAR, "What an old wound leaves", SPOT, "A leopard's mark", SHOT, "What a cannon fires"
DATA SLOT, "A coin goes into it", PLOT, "What happens in a novel", KNOT, "A sailor ties it"
DATA SPIN, "Turn like a top", SKIN, "It covers all of you", THIN, "The opposite of thick"
DATA CHIN, "A beard grows on it", TWIN, "One of two born together", COIN, "It has heads and tails"
DATA RAIN, "It falls from the clouds", RAIL, "A train runs on it", MAIL, "Letters and packages"
DATA NAIL, "A hammer hits it", SAIL, "It catches the wind", TAIL, "A dog wags it", PAIL, "A bucket"
DATA PAIN, "What a sore tooth gives you", MAIN, "Most important", GAIN, "Get more"
DATA FAIR, "Where the Ferris wheel turns", HAIR, "A comb goes through it", PAIR, "Two socks"
DATA FAIL, "Not succeed", JAIL, "Bars are on its windows", BOIL, "What water does at 212 degrees"
DATA SOIL, "Plants grow in it", FOIL, "It keeps a sandwich fresh", COIL, "A spring has this shape"
DATA TOIL, "Hard work", FOOD, "What's in the fridge", GOOD, "The opposite of bad", WOOD, "It comes from trees"
DATA MOOD, "How you feel today", MOON, "It shines at night", SOON, "In a short time"
DATA NOON, "The middle of the day", ROOF, "The top of a house", HOOD, "The red one met a wolf"
DATA HOOF, "The foot of a horse", LOOP, "A circle in a rope", HOOP, "Something round to jump through"
DATA DOOR, "It has a handle and a lock", POOR, "Without money", POET, "Someone who writes verses"
DATA MOOR, "Tie up a boat", LACE, "Fine cloth with holes", FACE, "A clock has one too"
DATA PACE, "The speed of walking", RACE, "The fastest one wins it", PAGE, "One side of a leaf in a book"
DATA CAGE, "A canary lives in it", RAGE, "Great anger", WAGE, "Money for work"
DATA SAGE, "A herb, or a wise person", CASE, "A detective solves it", BASE, "The lowest part"
DATA VASE, "Flowers stand in it", EASE, "Lack of difficulty", MAZE, "It's easy to get lost in it"
DATA GAZE, "Look for a long time", HAZE, "Thin fog on a hot day", SOFT, "Like a pillow"
DATA LIFT, "Pick up something heavy", GIFT, "It's wrapped in paper", LEFT, "Not right"
DATA LOFT, "An open floor under the roof", SIFT, "Get the lumps out of flour", DESK, "Where a student sits"
DATA DISK, "Data is kept on it", RISK, "A chance of danger", TASK, "A job to be done"
DATA MASK, "It hides your face", MILK, "A cow gives it", SILK, "Cloth from a worm"
DATA SULK, "Be silent and cross", HALF, "Fifty percent", CALF, "A young cow", CALM, "Without wind"
DATA PALM, "A tree on a desert island", SALT, "It stands beside the pepper", HALT, "Stop! says the soldier"
DATA MALT, "Beer is made from it", BOLT, "It goes with a nut", COLT, "A young horse"
DATA SOCK, "It gets lost in the laundry", LOCK, "A key opens it", ROCK, "A big stone", DOCK, "Where ships lie"
DATA BACK, "The rear side", PACK, "Fill a suitcase", SACK, "Santa carries one"
DATA RACK, "Hats or wine bottles rest here", LACK, "Not have enough", NECK, "A giraffe's is long"
DATA DECK, "Sailors scrub it", PECK, "Eat like a hen", BIRD, "It has feathers", BIKE, "It has two pedals"
DATA HIKE, "A long walk in the hills", LIKE, "Be fond of", PIKE, "A big fish with sharp teeth"
DATA KITE, "It flies on a string", BITE, "Use your teeth", SITE, "Where something is built"
DATA RIPE, "Ready to be picked", PIPE, "Water runs through it", WIPE, "Clean with a cloth"
DATA WIFE, "A husband's partner", LIFE, "It begins at birth", SIZE, "Small, medium or large", RISE, "Go up"
DATA WISE, "Like an old owl", WINS, "Comes first", ROPE, "Two teams pull at it", HOPE, "Expect the best"
DATA NOTE, "A sign for a sound", VOTE, "Choose a president", HOME, "There's no place like it"
DATA DOME, "A round roof", COME, "Move this way", SOME, "A few", ROBE, "A judge wears it"
DATA CODE, "A secret way of writing", RODE, "Sat on a horse", RUDE, "Not polite"
DATA RULE, "A game has more than one", MULE, "Half horse, half donkey", CUBE, "Ice for a drink has this shape"
DATA TUBE, "Toothpaste comes in it", CUTE, "Like a kitten", MUTE, "Without a sound", FLAG, "A country has one"
DATA FLAT, "Without hills", FLAP, "Move wings", CLAP, "What an audience does", SLAP, "Hit with an open hand"
DATA CLAY, "A potter's material", PLAY, "Have fun with toys", PLAN, "Think it out before"
DATA CLAN, "A big family in Scotland", SWAN, "A white bird with a long neck", SWIM, "Move through water"
DATA SLIM, "Not fat", SPAN, "A bridge does it", THAN, "Bigger ... a mouse", THEN, "After that"
DATA WHEN, "At what time?", CHAT, "A friendly talk", THAT, "Not this", WHAT, "Which thing?"
DATA COAL, "Black fuel", GOAL, "A soccer player scores it", FOAL, "A young horse"
DATA FOAM, "Bubbles on top of the sea", ROAM, "Wander around", ROAR, "The sound of a lion"
DATA SOAR, "Fly high without effort", BOAR, "A wild pig", DOLL, "A child dresses it"
DATA ROLL, "Turn over and over", POLL, "Asking what people think", TOLL, "You pay it to use a bridge"
DATA HERO, "Someone who saves the day", ZERO, "Nothing at all", HERD, "Many cows together"
DATA HERB, "Parsley, for example", HERE, "In this place", WERE, "Used to be", MOTH, "It flies to the light"
DATA BOTH, "The two of them", BATH, "A tub full of warm water", PATH, "A narrow way through a wood"
DATA MATH, "Numbers at school", MYTH, "An old story about gods", WITH, "Not without"
DATA WOLF, "It howls at the moon", GOLF, "Played with clubs and 18 holes", GULF, "A big bay"
DATA GULP, "Swallow in one go", PULP, "It's in orange juice", WALK, "Go on foot", TALK, "Speak"
DATA FOLK, "People, or their music", YOLK, "The yellow part of an egg", HURT, "Feel pain"
DATA CURL, "Hair with a twist", CURE, "It makes you well again", SURE, "Without any doubt"
DATA PURE, "With nothing mixed in", SOFA, "More than one can sit on it", SODA, "A drink with bubbles"
DATA LAWN, "Grass that is cut", DAWN, "When the day begins", YAWN, "Open your mouth when tired"
DATA PAWN, "The smallest one in chess", DOWN, "Not up", TOWN, "Smaller than a city"
DATA GOWN, "A long evening dress", BOWL, "A round, deep dish", FOWL, "A hen or a duck"
DATA HOWL, "Cry like a wolf", FOUL, "Against the rules", SOUL, "Body and ...", HUNG, "Was on a wall by a nail"
DATA HUNT, "Go after deer", HANG, "Put a picture on the wall", RANG, "What the phone did"
DATA SANG, "Used a voice in a choir", SONG, "It has words and a tune", LONG, "Not short"
DATA GONG, "Struck to call you to dinner", MASS, "A church service", PASS, "Not fail", LASS, "A Scottish girl"
DATA LOSS, "The opposite of a profit", MOSS, "It's green and grows on stones"
DATA BOSS, "The one who gives the orders", TOSS, "Throw a coin", MESS, "What a tidy person hates"
DATA LESS, "Not so much", KISS, "It turned a frog into a prince", MISS, "Not hit the target"
DATA HISS, "The sound of a snake"
DATA *, *

' Other words that you may use on the way. Four letters each, without gaps.
MoreData:
DATA ABLEACESACHEACIDACREACTSADDSAFARAGEDAGESAIDEAIMSAIRSAIRYAJARAKINALASALLYALOEALSOALTOAMIDANEWANTSAPESAPEXAQUA
DATA ARCHAREAARIDARMSARMYARTSASKSATOMATOPAUNTAURAAUTOAVIDAWAYAWEDAXESAXISAXLEBABEBABYBADEBAILBAITBALDBALKBALMBANE
DATA BANGBANSBARBBARDBARSBASHBASKBASSBATEBATSBAWLBAYSBEADBEAKBEANBECKBEDSBEEFBEENBEERBEESBEETBEGSBERGBERMBETABETS
DATA BEVYBIASBIBSBIDEBIDSBIERBILEBILKBINSBITSBLABBLAHBLEDBLEWBLIPBLOBBLOCBLOGBLOTBLUEBLURBOASBODEBODYBOGSBOLLBOND
DATA BONYBOONBOORBOOSBOREBOUTBOWSBOYSBRAGBRANBRATBRAYBREDBREWBRIGBRIMBROWBUDSBUFFBUGSBULBBULKBUNKBUNSBUOYBURPBURR
DATA BURYBUSYBUTSBUYSBUZZBYTECABSCAFECANSCAPECAPSCARPCARSCATSCEDECHAPCHARCHEFCHEWCHICCHITCHOWCHUMCITECITYCLADCLAM
DATA CLAWCLEFCLODCLOGCLOTCLOYCLUBCLUECOAXCOBSCOCOCODSCOEDCOGSCOLACOMACOMBCONKCOOPCOOTCOPECOPSCOPYCORMCOSYCOTSCOUP
DATA COVECOWLCOWSCOZYCRABCRAGCRAMCREWCRIBCUBSCUESCUFFCUPSCURBCURDCURTCUTSCYSTCZARDABSDADSDAFTDAISDALEDAMEDAMSDANK
DATA DATADAUBDAYSDAZEDEADDEAFDEANDEBTDEEDDEEMDEERDEFTDEFYDELIDELLDEMODENSDENTDENYDEWYDIALDIEDDIESDIETDIGSDIMSDING
DATA DINODINSDINTDIPSDIREDIRKDIRTDISCDISSDIVADOCSDODODOESDOFFDOGSDOLEDOOMDORMDOSEDOTEDOTSDOURDOZEDRABDRAGDRAWDREW
DATA DRUMDUALDUCTDUDEDUELDUESDUETDUKEDULLDULYDUMBDUNKDUOSDUPEDUSKDUTYDYEDDYESEACHEARLEARNEARSEASYEATSEAVEEBBSECHO
DATA EDDYEDGEEDGYEDITEELSEGGSEGOSELKSELMSELSEEMITENDSENVYEPICERASEVENEVEREVESEVILEXAMEXITEYEDEYESFACTFADEFADSFAIN
DATA FANGFANSFAUNFAWNFAZEFEATFEESFEETFENDFERNFEUDFIATFIBSFIEFFIFEFIGSFILMFINSFIRMFIRSFITSFIZZFLABFLAKFLANFLAWFLAX
DATA FLAYFLEAFLEDFLEEFLEWFLEXFLIPFLITFLOEFLOPFLUEFLUXFOCIFOESFOGSFONDFONTFOOLFOPSFOREFORMFORTFOXYFRATFRAYFREEFRET
DATA FROGFROMFUELFUMEFUNDFURLFURSFURYFUSEFUSSFUZZGAGSGALAGALLGANGGAPEGAPSGARBGASHGASPGAWKGEEKGELSGEMSGENEGENTGERM
DATA GETSGIGSGILDGILLGILTGIRLGISTGIVEGLADGLEEGLENGLIBGLOBGLUEGLUMGNATGNAWGOADGOBSGOBYGODSGOESGOOFGOONGOSHGOUTGRAB
DATA GRADGRAMGRAYGREWGREYGRIDGRIMGRINGRITGRUBGULLGUMSGURUGUSHGUTSGUYSGYMSHACKHAILHALEHALOHAMSHARKHARPHATEHATSHAUL
DATA HAVEHAWKHAYSHEAPHEEDHEIRHELDHELPHEMPHENSHERSHIGHHINDHIPSHITSHIVEHOAXHOBSHOCKHOEDHOERHOGSHOLTHOLYHOMYHONEHONK
DATA HOOTHOPSHOTSHUBSHUEDHUESHUFFHUGEHUGSHULAHULKHULLHUMPHUMSHUNKHURLHUSHHUSKHUTSHYMNHYPEIBEXIBISICEDICONIDEAIDLE
DATA IDLYIDOLINCHINKSINKYINNSINTOIONSIRISIRKSIRONISLEITCHITEMJABSJACKJADEJAMSJARSJAWSJAZZJEEPJERKJESTJETSJIBEJIGS
DATA JILTJINXJIVEJOBSJOEYJOGSJOINJOKEJOLTJOTSJOWLJOYSJUDOJUGSJULYJUNKJURYJUTEJUTSKALEKEELKEENKELPKEPTKERBKEYSKIDS
DATA KILLKILNKILOKILTKITSKIWIKNEEKNEWKNITKNOBLABSLACYLADSLADYLAGSLAIDLAINLAIRLAMBLAPSLARDLARKLASHLAUDLAVALAWSLAYS
DATA LAZELAZYLEAFLEAKLEANLEAPLEASLEEKLEERLEGSLENSLENTLESTLETSLEVYLIARLICELIDSLIEDLIESLIEULILTLILYLIMBLINTLIONLIPS
DATA LIRALISPLOAFLOAMLOANLOBELOBSLOCHLOCILODELOGOLOGSLOINLOLLLONELOOMLOONLOOTLOPELOPSLORELOTSLOUDLOUTLUGELULLLUNG
DATA LURELURKLUSHLUTELYESLYNXLYREMACEMADEMAGEMAGIMAIDMANSMANYMAPSMARSMARTMASHMATSMAULMAYOMEADMEANMEEKMEETMELDMEMO
DATA MENUMEOWMEREMESHMETEMEWSMICAMILDMILTMIMEMINIMINKMINXMIREMITEMITTMOANMOATMOBSMOCKMODEMOLDMOLTMOMSMONKMONOMOOS
DATA MOOTMOPEMOPSMORNMOTEMOWNMOWSMUCHMUCKMUDSMUFFMUGSMULLMURKMUSEMUSHMUSKMUTTNAGSNAPENAPSNAVENAVYNAYSNEONNETSNEWS
DATA NEWTNEXTNIBSNICKNIGHNOBSNODENODSNOELNONENOOKNOPENORMNOSYNOUNNOVANULLNUMBNUNSNUTSOAKSOARSOATHOATSOBEYOBOEODDS
DATA ODESODOROGREOILSOILYOINKOKAYOKRAOMENOMITONCEONESONLYONTOONUSONYXOOZEOPALOPENOPTSOPUSORALORBSORCAORESOURSOUST
DATA OVALOVENOVEROWEDOWESOWLSOWNSOXENPACTPADSPAIDPALLPALSPANGPANSPANTPAPAPAREPARSPATEPATSPAVEPAWSPAYSPEAKPEALPEAS
DATA PEATPEEKPEEPPEERPEGSPELTPENDPENSPENTPEONPERKPERMPERTPETSPEWSPIERPIESPIGSPINGPINSPINTPINYPIPSPITAPITHPITSPITY
DATA PLEAPLEDPLIEPLODPLOPPLOWPLOYPLUGPLUMPLUSPOCKPODSPOEMPOKEPOLOPOMPPONDPONGPONYPOOHPOPEPOPSPOREPORKPOSHPOSYPOTS
DATA POUTPRAMPRAYPREPPREYPRIMPRODPROMPROPPROSPROWPUBSPUCKPUFFPUGSPUMAPUNKPUNSPUNTPUNYPUPSPURRPUTSPUTTQUADQUAYQUIP
DATA QUITQUIZRACYRAFTRAGSRAIDRAMPRAMSRANDRANTRAPSRASHRASPRATSRAVERAYSRAZERAZZREAMREAPREARREDSREEDREEFREEKREINRELY
DATA REPSRIBSRICHRICKRIFERIFFRIFTRIGSRILERILLRIMSRINDRINKRIOTRIPSRITEROBSRODSROESROMPROOKROSYROTEROTSROUTROVEROWS
DATA RUBSRUBYRUESRUFFRUGSRUINRUMPRUNERUNGRUNSRUNTRUSERUSKRUTSSAFESAGASAGOSAGSSAIDSANKSAPSSARISASHSAWNSAWSSAYSSCAB
DATA SCANSCATSCOTSCUMSEARSEASSECTSEEKSEEMSEENSEEPSEERSEESSELFSEMISERFSETSSEWNSEWSSHAMSHEDSHINSHODSHOOSHUNSHUTSIGH
DATA SIGNSILLSILOSILTSINESIPSSIRESIRSSITSSKEWSKIDSKIMSKISSKITSLABSLAMSLATSLAWSLAYSLEDSLEWSLIDSLITSLOBSLOESLOGSLOP
DATA SLUGSLUMSLURSMOGSMUGSNAGSNIPSNOBSNUBSNUGSOAKSOBSSOLOSONSSOOTSOWNSOWSSOYASPAMSPARSPATSPAYSPECSPEDSPEWSPITSPRY
DATA SPUDSPUNSPURSTABSTAGSTAYSTOWSTUBSTUDSTUNSUCHSUDSSUEDSUESSUITSUMOSUMPSUMSSUNGSUNKSUNSSURFSWABSWAGSWAMSWAPSWAT
DATA SWAYSWIGSWOPTABSTACKTACOTACTTAGSTALCTANGTANSTAPETAPSTARPTARSTARTTAUTTAXITEAKTEALTEASTEEDTEEMTEENTEESTENSTERM
DATA TERNTEXTTHAWTHEETHEMTHEYTHISTHUDTHUGTHUSTICSTIDYTIEDTIERTIESTIFFTILLTILTTINETINGTINSTINTTINYTIPSTOESTOFUTOGA
DATA TOMBTOMETONSTOOKTOOTTOPSTORTTOTETOTSTOUTTOWSTOYSTRAMTRAPTRAYTREETREKTRIMTRIOTRODTROTTRUETSARTUBATUBSTUFTTUGS
DATA TUNATURFTUSKTUTSTUTUTWIGTWITTWOSTYKETYPETYPOTYREUGLYUNDOUNITUNTOUPONURGEURNSUSEDUSERUSESVAINVALEVANEVANSVATS
DATA VEALVEERVEILVEINVENDVENTVERBVERYVETOVETSVIALVICEVIEDVIESVIEWVILEVINEVISAVOIDVOLEVOLTVOWSWADEWADSWAFTWAGSWAIF
DATA WAILWAITWANEWANTWAREWARPWARSWARTWARYWASPWATTWAVYWAXYWAYSWEAKWEANWEBSWEDSWEEKWEFTWEIRWELDWELTWEPTWHAMWHETWHEY
DATA WHIMWHIRWHITWHIZWHOAWHOMWICKWIGSWILDWILEWILTWILYWIMPWIRYWISPWITSWOESWOMBWONTWOOFWOOSWORMWOVEWRAPWRENWRITYAMS
DATA YANKYAPSYAWLYAWSYEAHYEASYELPYETIYEWSYOGAYOGIYOKEYOREYOURYOWLYULEZANYZAPSZEALZESTZINCZIPSZOOS
DATA *

SUB BigText (x, y, s$, scale, c)
  ' Draws text of any scale over whatever is there. PRINT can't do either.
  FOR i = 1 TO LEN(s$)
    char = ASC(MID$(s$, i, 1))
    charX = x + (i - 1) * 8 * scale
    FOR down = 0 TO 15
      bits = shape(char, down)
      IF bits > 0 THEN
        dots = 0
        FOR across = 0 TO 8
          IF bits AND bit(across) THEN
            dots = dots + 1
          ELSEIF dots > 0 THEN
            px = charX + (across - dots) * scale
            LINE (px, y + down * scale)-STEP(dots * scale - 1, scale - 1), c, BF
            dots = 0
          END IF
        NEXT
      END IF
    NEXT
  NEXT
END SUB

SUB Celebrate
  ' At the tree house a flag goes up.
  PLAY "MB T180 L16 O3 C E G > C < G > C E G L4 > C"
  FOR i = 0 TO 40
    LINE (236, houseY)-(238, houseY - i), 2, BF
    Pause .01
  NEXT
  FOR i = 0 TO 14: LINE (239, houseY - 40 + i)-STEP(32 - ABS(i - 7) * 3, 0), 14: NEXT
END SUB

SUB Center (x, y, s$, scale, c)
  ' Text with its middle at x.
  BigText x - LEN(s$) * 4 * scale, y, s$, scale, c
END SUB

SUB ChooseDay
  ' The lower part of the title screen. Leaves the chosen day in puzzle, or 0 to stop.
  Center 320, 456, "Left, Right  a day    Up, Down  a week    Enter  play    Esc  stop", 1, 7
  drawn = 0
  DO
    IF DayNumber <> today THEN today = DayNumber: puzzle = today: drawn = 0   ' Midnight!
    IF drawn <> puzzle THEN
      LINE (0, 292)-(639, 350), 0, BF
      LINE (0, 420)-(639, 450), 0, BF
      Center 320, 294, DateText$(puzzle), 2, 15
      IF puzzle > 1 THEN BigText 40, 294, "<", 2, 14
      IF puzzle < today THEN BigText 584, 294, ">", 2, 14
      s$ = "Puzzle" + STR$(puzzle) + ", " + Level$((puzzle - 1) MOD 7 + 1) + ". "
      IF made = puzzle THEN
        s$ = s$ + "It waits for you at " + Clock$(seconds) + "."
      ELSE
        s$ = s$ + ResultText$(puzzle)
      END IF
      Center 320, 330, s$, 1, 14
      CountStreak
      first = today - 13                      ' A row of 14 days, up to today if that fits
      IF puzzle < first THEN first = puzzle
      IF stays THEN first = oldFirst: stays = 0           ' The day stays under the finger
      IF drawn = 0 OR first <> oldFirst THEN LINE (0, 352)-(639, 416), 0, BF
      FOR i = 0 TO 13
        number = first + i
        fresh = drawn = 0 OR first <> oldFirst OR number = drawn OR number = puzzle
        IF fresh AND number > 0 THEN DrawDay number, 56 + i * 38, 374
      NEXT
      oldFirst = first
      drawn = puzzle
      s$ = "Streak: " + Plural$(streak, "day") + "      Longest: " + Plural$(longest, "day")
      IF Shareable(puzzle) THEN s$ = s$ + "      S  share"
      Center 320, 424, s$, 1, 15
    END IF
    k$ = PressedKey$
    IF k$ = "tap" THEN
      SELECT CASE tapY
        CASE IS < 286: k$ = "enter"           ' The picture
        CASE IS < 352                         ' The date, between its arrows
          k$ = "enter"
          IF tapX < 120 THEN k$ = "left"
          IF tapX > 519 THEN k$ = "right"
        CASE IS < 412                         ' A day. The one that is chosen starts
          i = (tapX - 54) \ 38
          IF i < 0 THEN i = 0
          IF i > 13 THEN i = 13
          IF first + i = puzzle THEN k$ = "enter" ELSE puzzle = first + i: stays = -1
        CASE IS < 450: IF tapX > 432 THEN k$ = "s"
        CASE ELSE                             ' The words in the last line
          k$ = "left"
          IF tapX > 99 THEN k$ = "right"
          IF tapX > 215 THEN k$ = "up"
          IF tapX > 259 THEN k$ = "down"
          IF tapX > 375 THEN k$ = "enter"
          IF tapX > 495 THEN k$ = ""
      END SELECT
    END IF
    SELECT CASE k$
      CASE "left": puzzle = puzzle - 1
      CASE "right": puzzle = puzzle + 1
      CASE "up": puzzle = puzzle - 7
      CASE "down": puzzle = puzzle + 7
      CASE "s"
        IF Shareable(puzzle) THEN
          WriteShare
          LINE (0, 420)-(639, 444), 0, BF
          Center 320, 424, "Ready to share, in the file SHARE.TXT", 1, 14
        END IF
      CASE "enter", "space": EXIT SUB
      CASE "esc": puzzle = 0: EXIT SUB
    END SELECT
    IF puzzle < 1 THEN puzzle = 1
    IF puzzle > today THEN puzzle = today
    IF puzzle <> drawn THEN SOUND 500, .3
  LOOP
END SUB

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
END FUNCTION

SUB Cloud (x, y)
  Disc x, y, 26, 12, 11
  Disc x + 24, y - 7, 20, 14, 11
  Disc x + 46, y, 24, 11, 11
END SUB

FUNCTION Clue$ (i)
  RESTORE WordData
  FOR j = 1 TO i: READ w$, s$: NEXT
  Clue$ = s$
END FUNCTION

SUB CopyResult (source, target)
  dayOf(target) = dayOf(source)
  timeOf(target) = timeOf(source)
  hintsOf(target) = hintsOf(source)
  extraOf(target) = extraOf(source)
  kindOf(target) = kindOf(source)
END SUB

SUB CountStreak
  ' Counts the days in a row that were solved on their day. Today may still be open.
  streak = 0
  day = today
  i = FindDay(day)
  IF i = 0 THEN day = today - 1: i = FindDay(day)
  DO WHILE i > 0
    IF dayOf(i) <> day OR kindOf(i) <> ONTIME THEN EXIT DO
    streak = streak + 1
    day = day - 1
    i = i - 1
  LOOP
  IF streak > longest THEN longest = streak
END SUB

FUNCTION DateText$ (n)
  ' Turns the number of a day into something like Thursday, December 24, 2026.
  day = n: month = 1: year = 1990
  DO WHILE day > 337 + DaysIn(2, year)        ' Whole years, then whole months
    day = day - 337 - DaysIn(2, year)
    year = year + 1
  LOOP
  DO WHILE day > DaysIn(month, year)
    day = day - DaysIn(month, year)
    month = month + 1
  LOOP
  s$ = "January  February March    April    May      June     July     August   SeptemberOctober  November December"
  DateText$ = DayName$(n) + ", " + RTRIM$(MID$(s$, month * 9 - 8, 9)) + STR$(day) + "," + STR$(year)
END FUNCTION

FUNCTION DayName$ (n)
  ' Day 1 was a Monday.
  s$ = "Monday   Tuesday  WednesdayThursday Friday   Saturday Sunday"
  DayName$ = RTRIM$(MID$(s$, ((n - 1) MOD 7) * 9 + 1, 9))
END FUNCTION

FUNCTION DayNumber
  ' How many days it is since 1 January 1990, which is number 1.
  s$ = DATE$                                  ' Like 12-24-2026
  month = VAL(LEFT$(s$, 2))
  year = VAL(RIGHT$(s$, 4))
  IF year > 2078 THEN year = 2078             ' An INTEGER can't hold more days
  count = VAL(MID$(s$, 4, 2))
  FOR y = 1990 TO year - 1
    count = count + 365
    IF y MOD 4 = 0 THEN count = count + 1
  NEXT
  FOR m = 1 TO month - 1
    count = count + DaysIn(m, year)
  NEXT
  IF year < 1990 THEN count = 1
  DayNumber = count
END FUNCTION

FUNCTION DaysIn (month, year)
  SELECT CASE month
    CASE 4, 6, 9, 11: DaysIn = 30
    CASE 2: IF year MOD 4 = 0 THEN DaysIn = 29 ELSE DaysIn = 28
    CASE ELSE: DaysIn = 31
  END SELECT
END FUNCTION

FUNCTION Different (a$, b$)
  ' In how many places two words have different letters.
  FOR i = 1 TO 4
    IF MID$(a$, i, 1) <> MID$(b$, i, 1) THEN count = count + 1
  NEXT
  Different = count
END FUNCTION

SUB Disc (x, y, wide, high, c)
  ' A filled ellipse, line by line.
  FOR i = -high TO high
    half = wide * SQR(1 - (i / (high + .5)) ^ 2)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawBoard
  LINE (0, 0)-(447, 453), 0, BF
  Disc 410, 34, 20, 20, 10
  Cloud 280, 62
  LINE (0, 434)-(447, 453), 4, BF             ' The grass
  DrawLadder
  DrawEntry
  DrawClue
END SUB

SUB DrawClimber (x, y)
  ' Somebody with a red hat, at the side of the ladder.
  LINE (x - 6, y + 14)-(x + 6, y + 28), 7, BF
  LINE (x - 12, y + 12)-(x - 6, y + 16), 7, BF
  Disc x, y + 7, 7, 7, 9
  FOR i = 0 TO 7: LINE (x - i, y - 8 + i)-(x + i, y - 8 + i), 6: NEXT
  LINE (x - 4, y + 6)-STEP(1, 1), 15, BF
  LINE (x + 2, y + 6)-STEP(1, 1), 15, BF
END SUB

SUB DrawClue
  ' The clue for the next step, in up to two lines.
  LINE (240, 262)-(447, 424), 0, BF
  IF helper = 0 THEN
    BigText 248, 268, "No clue leads on from", 1, 7
    BigText 248, 286, "here. Step back?", 1, 7
  ELSE
    BigText 248, 268, "Clue for the next step:", 1, 7
    s$ = Clue$(helper)
    y = 290
    DO
      cut = LEN(s$)
      IF cut > 24 THEN
        cut = 25
        DO WHILE MID$(s$, cut, 1) <> " ": cut = cut - 1: LOOP
      END IF
      BigText 248, y, LEFT$(s$, cut), 1, 15
      s$ = MID$(s$, cut + 1)
      y = y + 18
    LOOP WHILE s$ <> ""
  END IF
  s$ = "On step" + STR$(steps) + ". It can be"
  BigText 248, 356, s$, 1, 7
  BigText 248, 374, "done in" + STR$(fewest) + ".", 1, 7
END SUB

SUB DrawDay (n, x, y)
  ' One day of the row on the title screen, bright if it was solved.
  c = 8: ink = 7
  i = FindDay(n)
  IF i > 0 THEN
    IF kindOf(i) = ONTIME THEN c = 14: ink = 0
    IF kindOf(i) = LATE THEN c = 7: ink = 0
  END IF
  Center x + 17, y - 18, LEFT$(DayName$(n), 1), 1, 7
  LINE (x, y)-STEP(33, 33), 0, BF
  LINE (x + 2, y + 2)-STEP(29, 29), c, BF
  IF n = puzzle THEN
    LINE (x, y)-STEP(33, 33), 15, B
    LINE (x + 1, y + 1)-STEP(31, 31), 15, B
  END IF
  s$ = DateText$(n)
  s$ = MID$(s$, INSTR(s$, ",") + 2)           ' The day of the month is behind the month
  number = VAL(MID$(s$, INSTR(s$, " ")))
  Center x + 17, y + 9, Num$(number), 1, ink
END SUB

SUB DrawEntry
  ' Four letters to turn. The one that is chosen shows its neighbours in the alphabet.
  LINE (240, 100)-(447, 256), 0, BF
  FOR i = 1 TO 4
    x = 248 + (i - 1) * 48
    c$ = MID$(entry$, i, 1)
    paper = 11: ink = 15
    IF c$ <> MID$(climb$(steps), i, 1) THEN ink = 14
    edge = 7
    IF i = place THEN edge = 14
    LINE (x, 150)-STEP(43, 55), edge, BF
    LINE (x + 3, 153)-STEP(37, 49), paper, BF
    Center x + 22, 154, c$, 3, ink
    IF i = place THEN
      Center x + 22, 114, CHR$(65 + (ASC(c$) - 65 + 25) MOD 26), 2, 7
      Center x + 22, 210, CHR$(65 + (ASC(c$) - 65 + 1) MOD 26), 2, 7
    END IF
    IF helped > 0 AND helper > 0 THEN         ' The hint: this letter changes
      IF MID$(word$(helper), i, 1) <> MID$(climb$(steps), i, 1) THEN
        LINE (x + 6, 244)-STEP(31, 4), 13, BF
      END IF
    END IF
  NEXT
END SUB

SUB DrawHouse (x, y, s$, c)
  ' The tree house, with the word of the goal on it. x, y is its left lower corner.
  LINE (x, y - 34)-(x + 188, y), 2, BF
  LINE (x + 2, y - 32)-(x + 186, y - 2), 9, BF
  FOR i = 0 TO 23
    LINE (x + i * 3 - 8, y - 34 - i)-(x + 196 - i * 3, y - 34 - i), 6
  NEXT
  Center x + 94, y - 32, s$, 2, c
END SUB

SUB DrawLadder
  ' The steps, from below. Those that are still missing are empty, and the goal is on top of
  ' them. If the way is long, only the last steps can be seen.
  LINE (0, 0)-(239, 433), 0, BF
  top = fewest: IF steps >= top THEN top = steps + 1
  IF climb$(steps) = word$(goal) THEN top = steps
  first = 0: IF top > 9 THEN first = top - 9
  houseY = 428 - (top - first) * 40
  IF houseY > 150 THEN Cloud 90, 50
  FOR i = 0 TO 1
    LINE (40 + i * 144, houseY)-(51 + i * 144, 433), 2, BF
    LINE (42 + i * 144, houseY)-(48 + i * 144, 433), 1, BF
  NEXT
  FOR j = first TO top - 1
    y = 400 - (j - first) * 40
    LINE (30, y)-STEP(176, 29), 2, BF
    LINE (32, y + 2)-STEP(172, 25), 1, BF
    IF j <= steps THEN
      LINE (52, y + 2)-STEP(132, 25), 3, BF
      Center 118, y - 1, climb$(j), 2, 15
    ELSE
      Center 118, y - 1, "....", 2, 3
    END IF
  NEXT
  DrawHouse 24, houseY, word$(goal), 14
  DrawClimber 222, 398 - (steps - first) * 40
  FOR i = 0 TO 447 STEP 7                     ' Grass in front of all
    LINE (i, 434)-(i + 2, 428 - i MOD 5), 4
    LINE (i + 3, 434)-(i + 2, 428 - i MOD 5), 4
  NEXT
END SUB

SUB DrawMenu
  ' The buttons on the right. Enter goes there and back.
  FOR i = 1 TO 4
    IF menu$(i) <> "" THEN
      y = 180 + i * 32
      c = 8: ink = 15
      IF menuOpen AND i = menuAt THEN c = 14: ink = 0
      LINE (456, y)-STEP(176, 27), c, BF
      Center 544, y + 6, menu$(i), 1, ink
    END IF
  NEXT
END SUB

SUB DrawPanel
  ' Everything on the right of the board.
  BigText 456, 10, GAME, 2, 14
  BigText 456, 50, DayName$(puzzle), 1, 7
  BigText 456, 68, "Puzzle" + STR$(puzzle), 1, 7
  BigText 456, 86, Level$(weekday), 1, 7
  ShowTime
  ShowHints
  DrawMenu
  RESTORE KeyData
  FOR i = 0 TO 5
    READ s$
    BigText 456, 350 + i * 17, s$, 1, 7
  NEXT
END SUB

SUB DrawTitle
  ' A ladder that lies on its side, with a letter between every two rungs.
  CLS
  LINE (0, 0)-(639, 479), 0, BF
  Disc 560, 44, 26, 26, 10
  Cloud 70, 40
  Cloud 400, 34
  LINE (0, 222)-(639, 262), 4, BF
  FOR i = 0 TO 639 STEP 9
    LINE (i, 222)-(i + 3, 214 - i MOD 7), 4
    LINE (i + 5, 222)-(i + 3, 214 - i MOD 7), 4
  NEXT
  FOR i = 0 TO 1
    LINE (40, 72 + i * 122)-STEP(560, 17), 2, BF
    LINE (40, 75 + i * 122)-STEP(560, 9), 1, BF
  NEXT
  FOR i = 0 TO 6
    LINE (66 + i * 82, 89)-STEP(15, 104), 2, BF
    LINE (69 + i * 82, 89)-STEP(8, 104), 1, BF
    IF i < 6 THEN Center 118 + i * 82, 94, MID$(GAME, i + 1, 1), 6, 14
  NEXT
  DrawClimber 612, 186
  Center 320, 268, "From one word to another, a letter at a time.", 1, 7
END SUB

FUNCTION FindDay (n)
  ' Where the result of day n is in the list, or 0. The list goes from old to new.
  low = 1: high = results
  DO WHILE low <= high
    middle = (low + high) \ 2
    IF dayOf(middle) = n THEN FindDay = middle: EXIT FUNCTION
    IF dayOf(middle) < n THEN low = middle + 1 ELSE high = middle - 1
  LOOP
END FUNCTION

SUB FindHelp
  ' The best word to go on with: one letter away, and as near to the goal as can be.
  helper = 0: helped = 0
  a = ASC(MID$(climb$(steps), 1, 1)) * 32 + ASC(MID$(climb$(steps), 2, 1)) - 2145
  b = ASC(MID$(climb$(steps), 3, 1)) * 32 + ASC(MID$(climb$(steps), 4, 1)) - 2145
  nearest = 999
  FOR i = 1 TO words
    IF far(i) >= 0 AND far(i) < nearest THEN
      IF OneApart(pair1(i), pair2(i), a, b) THEN nearest = far(i): helper = i
    END IF
  NEXT
END SUB

SUB GiveHint
  ' First it shows which letter changes, and then the word.
  IF helper = 0 THEN Say "There is no way on from this word. Take a step back.", 15: EXIT SUB
  hints = hints + 1
  ShowHints
  IF helped = 0 THEN
    helped = 1
    FOR i = 1 TO 4
      IF MID$(word$(helper), i, 1) <> MID$(climb$(steps), i, 1) THEN place = i
    NEXT
    entry$ = climb$(steps)
    DrawEntry
    Say "This letter changes.", 15
  ELSE
    entry$ = word$(helper)
    TakeWord
  END IF
END SUB

FUNCTION IsWord (w$)
  ' Looks for a word in both lists.
  FOR i = 1 TO words
    IF word$(i) = w$ THEN IsWord = -1: EXIT FUNCTION
  NEXT
  RESTORE MoreData
  DO
    READ s$
    i = INSTR(s$, w$)
    DO WHILE i > 0
      IF i MOD 4 = 1 THEN IsWord = -1: EXIT FUNCTION
      i = INSTR(i + 1, s$, w$)
    LOOP
  LOOP UNTIL s$ = "*"
END FUNCTION

SUB KeepResult
  ' Puts the result of this puzzle in the list and in the file. Only the first one of a day counts.
  today = DayNumber
  repeated = FindDay(puzzle) > 0
  IF repeated = 0 THEN
    IF results = MAXDAYS THEN                 ' Full: forget the oldest
      FOR i = 1 TO results - 1
        CopyResult i + 1, i
      NEXT
      results = results - 1
    END IF
    i = results
    DO WHILE i > 0
      IF dayOf(i) < puzzle THEN EXIT DO
      CopyResult i, i + 1
      i = i - 1
    LOOP
    results = results + 1
    i = i + 1
    dayOf(i) = puzzle
    timeOf(i) = seconds: IF seconds = 0 THEN timeOf(i) = 1
    hintsOf(i) = hints
    extraOf(i) = extra
    kindOf(i) = LATE
    IF puzzle = today THEN kindOf(i) = ONTIME
    IF ending = GAVEUP THEN kindOf(i) = SEEN
    CountStreak
    SaveResults
  END IF
  CountStreak
END SUB

FUNCTION Level$ (d)
  RESTORE LevelData
  FOR i = 1 TO d: READ s$, count: NEXT
  Level$ = Num$(count) + " steps, " + s$
END FUNCTION

SUB LoadFont
  ' Reads the shapes of the letters from the screen, for BigText.
  FOR across = 0 TO 7: bit(across) = 2 ^ (7 - across): NEXT
  PALETTE 8, 0                    ' Nobody sees this: black on black
  COLOR 8
  FOR char = 32 TO 126
    LOCATE 1, 1: PRINT CHR$(char);
    FOR down = 0 TO 15
      FOR across = 0 TO 7
        IF POINT(across, down) > 0 THEN shape(char, down) = shape(char, down) + bit(across)
      NEXT
    NEXT
  NEXT
  LOCATE 1, 1: PRINT " ";
END SUB

SUB LoadResults
  ' Reads the file: a line with the name and the longest streak, then a line for each day.
  ' It may be missing or damaged. Lines that make no sense are left out.
  DIM part#(5)
  results = 0: longest = 0
  trouble = 0
  ON ERROR GOTO FileTrouble
  OPEN GAME + ".DAT" FOR INPUT AS #1
  IF trouble = 0 THEN LINE INPUT #1, s$
  mark$ = CHR$(34) + GAME + CHR$(34) + ","
  IF LEFT$(s$, LEN(mark$)) <> mark$ THEN trouble = -1
  most# = VAL(MID$(s$, LEN(mark$) + 1))
  IF trouble = 0 AND most# > 0 AND most# < today THEN longest = most#
  DO WHILE trouble = 0
    IF EOF(1) THEN EXIT DO
    LINE INPUT #1, s$
    s$ = s$ + ",,,,,"
    FOR i = 1 TO 5                            ' The numbers between the commas
      j = INSTR(s$, ",")
      part#(i) = VAL(LEFT$(s$, j - 1))
      s$ = MID$(s$, j + 1)
    NEXT
    good = part#(1) > dayOf(results) AND part#(1) <= today
    good = good AND part#(2) > 0 AND part#(2) < 6000 AND part#(3) >= 0 AND part#(3) < 1000
    good = good AND part#(4) >= ONTIME AND part#(4) <= SEEN
    good = good AND part#(5) >= 0 AND part#(5) < 1000
    IF good AND trouble = 0 AND results < MAXDAYS THEN
      results = results + 1
      dayOf(results) = part#(1)
      timeOf(results) = part#(2)
      hintsOf(results) = part#(3)
      kindOf(results) = part#(4)
      extraOf(results) = part#(5)
    END IF
  LOOP
  CLOSE #1
  ON ERROR GOTO 0
END SUB

SUB MakePuzzle
  ' Everything here follows from the number of the day, so it is the same for everybody.
  x! = RND(-puzzle)
  RESTORE LevelData
  FOR i = 1 TO weekday: READ s$, fewest: NEXT
  Center 320, 40, "Ladder" + STR$(puzzle) + " goes up", 2, 14
  rungs = 0
  begin# = TIMER
  apart = fewest: IF apart > 4 THEN apart = 4
  DO                                          ' Which words are that far from the first one?
    start = INT(RND * words) + 1
    MeasureFrom start, fewest
    count = 0: goal = 0
    FOR i = 1 TO words
      IF far(i) = fewest THEN
        IF Different(word$(i), word$(start)) = apart THEN
          count = count + 1
          IF RND * count < 1 THEN goal = i    ' Each of them has the same chance
        END IF
      END IF
    NEXT
    Working
  LOOP UNTIL goal > 0
  MeasureFrom goal, 999
  DO WHILE TIMER < begin# + .8 AND TIMER >= begin#        ' Too quick to see anything
    Working
    Pause .03
  LOOP
  steps = 0
  climb$(0) = word$(start)
  entry$ = climb$(0): place = 1
  FindHelp
END SUB

SUB MeasureFrom (first, most)
  ' Finds how far every word is from the first one: its neighbours, then theirs, and so on.
  DIM queue(MAXWORDS), rest(MAXWORDS)         ' rest has the words that aren't found yet
  FOR i = 1 TO words: far(i) = -1: rest(i) = i: NEXT
  count = words
  queue(1) = first: far(first) = 0
  at = 1: last = 1
  DO WHILE at <= last
    a = pair1(queue(at)): b = pair2(queue(at))
    distance = far(queue(at)) + 1
    IF distance > most THEN EXIT DO
    i = 1
    DO WHILE i <= count
      w = rest(i)
      IF pair1(w) = a OR pair2(w) = b THEN
        IF OneApart(pair1(w), pair2(w), a, b) THEN
          IF far(w) < 0 THEN far(w) = distance: last = last + 1: queue(last) = w
          rest(i) = rest(count)
          count = count - 1
          i = i - 1
        END IF
      END IF
      i = i + 1
    LOOP
    at = at + 1
    IF at MOD 80 = 0 THEN Working
  LOOP
END SUB

SUB MenuAction (i)
  SELECT CASE i
    CASE 1: GiveHint
    CASE 2: StepBack
    CASE 3
      steps = 0
      entry$ = climb$(0): place = 1
      FindHelp
      DrawLadder
      DrawEntry
      DrawClue
    CASE 4
      steps = 0
      DO                                      ' Climb with the best words
        FindHelp
        steps = steps + 1
        climb$(steps) = word$(helper)
        entry$ = word$(helper)
        DrawLadder
        DrawEntry
        SOUND 300 + 40 * steps, 1
        Pause .4
      LOOP UNTIL helper = goal
      LINE (240, 262)-(447, 424), 0, BF
      ending = GAVEUP
  END SELECT
END SUB

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

FUNCTION OneApart (a1, a2, b1, b2)
  ' True if two words differ in exactly one letter. XOR leaves only the bits that differ, and
  ' there are five of them for each letter.
  IF a1 = b1 THEN x = a2 XOR b2 ELSE IF a2 = b2 THEN x = a1 XOR b1
  IF x > 0 THEN OneApart = x < 32 OR (x AND 31) = 0
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

SUB PlayPuzzle
  ' Plays the puzzle of the chosen day. If you left it before, it goes on where it was.
  weekday = (puzzle - 1) MOD 7 + 1            ' 1 is Monday
  CLS
  IF made <> puzzle THEN
    made = puzzle
    seconds = 0: hints = 0
    MakePuzzle
    CLS
  END IF
  ending = PLAYING: extra = 0
  menuOpen = 0: menuAt = 1: sure = 0
  DrawPanel
  DrawBoard
  Say "", 0
  DO: LOOP UNTIL PressedKey$ = ""             ' Forget the keys pressed too early
  start# = TIMER
  start# = start# - seconds
  DO
    k$ = PressedKey$
    IF k$ = "" AND began THEN IF PEN(3) THEN k$ = "drag"
    IF k$ = "tap" THEN began = tapX < 448
    IF k$ = "tap" THEN TapButton
    IF k$ <> "" THEN
      IF menuOpen THEN UseMenu k$ ELSE UseBoard k$
    END IF
    now# = TIMER
    IF now# < start# - 1 THEN start# = start# - 86400 ' Midnight
    IF INT(now# - start#) > seconds AND seconds < 5999 THEN seconds = seconds + 1: ShowTime
  LOOP WHILE ending = PLAYING
  IF ending <> AWAY THEN ShowEnd
END SUB

FUNCTION Plural$ (amount, thing$)
  ' Like 1 day, 2 days.
  s$ = Num$(amount) + " " + thing$
  IF amount <> 1 THEN s$ = s$ + "s"
  Plural$ = s$
END FUNCTION

SUB Prepare
  ' Reads the words, and sets up the menu.
  RESTORE WordData
  DO
    READ w$, s$
    IF w$ = "*" THEN EXIT DO
    words = words + 1
    word$(words) = w$
    pair1(words) = ASC(MID$(w$, 1, 1)) * 32 + ASC(MID$(w$, 2, 1)) - 2145         ' AA is 0
    pair2(words) = ASC(MID$(w$, 3, 1)) * 32 + ASC(MID$(w$, 4, 1)) - 2145
  LOOP
  menu$(1) = "Hint": menu$(2) = "Step back": menu$(3) = "Start again": menu$(4) = "Show the solution"
END SUB

FUNCTION PressedKey$
  ' INKEY$ with names for the keys that have no letter. A tap or a click arrives as the touch
  ' of a light pen, and gives "tap".
  k$ = INKEY$
  IF k$ = "" THEN IF PEN(0) THEN tapX = PEN(1): tapY = PEN(2): k$ = "tap"
  SELECT CASE k$
    CASE CHR$(0) + "H": k$ = "up"
    CASE CHR$(0) + "P": k$ = "down"
    CASE CHR$(0) + "K": k$ = "left"
    CASE CHR$(0) + "M": k$ = "right"
    CASE CHR$(13): k$ = "enter"
    CASE CHR$(27): k$ = "esc"
    CASE " ": k$ = "space"
    CASE CHR$(8): k$ = "back"
    CASE ELSE: k$ = LCASE$(k$)
  END SELECT
  PressedKey$ = k$
END FUNCTION

FUNCTION Remark$
  ' What there is to say about the day's result: how many steps, and how many are enough.
  RESTORE LevelData
  FOR i = 1 TO (puzzle - 1) MOD 7 + 1: READ s$, best: NEXT
  taken = extraOf(FindDay(puzzle))
  s$ = Num$(taken) + " steps"
  IF taken = best THEN s$ = s$ + ", the fewest"
  IF taken < best THEN s$ = s$ + ", a record"
  IF taken > best THEN s$ = s$ + "," + STR$(best) + " would do"
  Remark$ = s$
END FUNCTION

FUNCTION ResultText$ (n)
  i = FindDay(n)
  s$ = "Not solved yet."
  IF i > 0 THEN
    s$ = "Solved in "
    IF kindOf(i) = LATE THEN s$ = "Solved later, in "
    s$ = s$ + Clock$(timeOf(i)) + ", " + Plural$(hintsOf(i), "hint") + "."
    IF hintsOf(i) = 0 THEN s$ = LEFT$(s$, LEN(s$) - 8) + "no hints."
    IF kindOf(i) = SEEN THEN s$ = "You have seen the solution."
  END IF
  ResultText$ = s$
END FUNCTION

SUB SaveResults
  ' If the disk is full or locked, the game goes on without the file.
  ON ERROR GOTO FileTrouble
  trouble = 0
  OPEN GAME + ".DAT" FOR OUTPUT AS #1
  IF trouble = 0 THEN
    WRITE #1, GAME, longest
    FOR i = 1 TO results
      WRITE #1, dayOf(i), timeOf(i), hintsOf(i), kindOf(i), extraOf(i)
    NEXT
  END IF
  CLOSE #1
  ON ERROR GOTO 0
END SUB

SUB Say (s$, c)
  ' A message in the bottom line, or the rules if there is none.
  LINE (0, 454)-(639, 479), 0, BF
  IF s$ = "" THEN Center 320, 458, RULES, 1, 7 ELSE Center 320, 458, s$, 1, c
  said = (s$ <> "")
END SUB

SUB SetColours
  RESTORE ColourData
  FOR i = 0 TO 15
    READ r, g, b
    PALETTE i, 65536 * b + 256 * g + r
  NEXT
END SUB

FUNCTION Shareable (n)
  ' True if day n was solved. A puzzle that you gave up is nothing to boast about.
  i = FindDay(n)
  IF i > 0 THEN Shareable = kindOf(i) <> SEEN
END FUNCTION

SUB ShowEnd
  ' Keeps the result and shows it on the right, next to the finished board.
  repeated = FindDay(puzzle) > 0
  KeepResult
  made = 0
  Say " ", 0
  LINE (448, 0)-(639, 452), 0, BF
  LINE (452, 60)-(635, 440), 8, BF
  LINE (454, 62)-(633, 438), 14, B
  BigText 456, 10, GAME, 2, 14
  IF ending = SOLVED THEN
    Celebrate
    Center 544, 78, "SOLVED!", 2, 14
    Center 544, 122, Clock$(seconds), 3, 15
    s$ = Plural$(hints, "hint")
    IF hints = 0 THEN s$ = "no hints"
    Center 544, 176, s$, 1, 15
    IF repeated THEN
      Center 544, 212, "Your first result", 1, 7
      Center 544, 230, "is the one that", 1, 7
      Center 544, 248, "counts.", 1, 7
    ELSEIF puzzle = today THEN
      Center 544, 212, "Streak: " + Plural$(streak, "day"), 1, 15
      Center 544, 230, "Longest: " + Plural$(longest, "day"), 1, 15
    ELSE
      Center 544, 212, "Only the puzzle of", 1, 7
      Center 544, 230, "today counts for", 1, 7
      Center 544, 248, "the streak.", 1, 7
    END IF
  ELSE
    PLAY "MB T120 L8 O2 G E C < L4 G"
    Center 544, 78, "NOT", 2, 15
    Center 544, 110, "THIS TIME", 2, 15
    Center 544, 176, "That was the", 1, 7
    Center 544, 194, "solution.", 1, 7
    Center 544, 230, "The next puzzle", 1, 7
    IF puzzle = today THEN s$ = "comes at midnight." ELSE s$ = "is waiting."
    Center 544, 248, s$, 1, 7
  END IF
  IF Shareable(puzzle) THEN
    WriteShare
    Center 544, 284, Remark$, 1, 15
    Center 544, 330, "Press S to share", 1, 14
  END IF
  Center 544, 392, "Enter  go on", 1, 15
  DO: LOOP UNTIL PressedKey$ = ""             ' Forget the keys pressed too early
  DO
    k$ = WaitKey$
    IF k$ = "tap" THEN                        ' It goes on, but not on the line about sharing
      k$ = "enter"
      IF tapX > 447 AND tapY > 306 AND tapY < 370 AND Shareable(puzzle) THEN k$ = "s"
    END IF
    IF k$ = "s" AND Shareable(puzzle) THEN
      WriteShare
      SOUND 900, 1
      Say "Ready to share, in the file SHARE.TXT", 14
    END IF
  LOOP UNTIL k$ = "enter" OR k$ = "esc" OR k$ = "space"
END SUB

SUB ShowHints
  LINE (456, 172)-(639, 190), 0, BF
  BigText 456, 172, "Hints" + STR$(hints), 1, 7
END SUB

SUB ShowTime
  LINE (456, 118)-(639, 160), 0, BF
  BigText 456, 116, Clock$(seconds), 3, 15
END SUB

SUB StepBack
  IF steps = 0 THEN Say "You are on the ground already.", 15: EXIT SUB
  steps = steps - 1
  entry$ = climb$(steps)
  FindHelp
  DrawLadder
  DrawEntry
  DrawClue
  SOUND 200, 1
END SUB

SUB TakeWord
  ' Goes up a step if the new word is good.
  SELECT CASE Different(entry$, climb$(steps))
    CASE 0: s$ = "Change a letter first."
    CASE 1
      s$ = ""
      FOR i = 0 TO steps
        IF climb$(i) = entry$ THEN s$ = "You were on " + entry$ + " already."
      NEXT
      IF s$ = "" THEN IF NOT IsWord(entry$) THEN s$ = "I don't know the word " + entry$ + "."
      IF steps = MAXSTEPS THEN s$ = "The ladder is full. Take some steps back."
    CASE ELSE: s$ = "Only one letter may change, not" + STR$(Different(entry$, climb$(steps))) + "."
  END SELECT
  IF s$ <> "" THEN SOUND 110, 2: Say s$, 13: EXIT SUB
  steps = steps + 1
  climb$(steps) = entry$
  SOUND 300 + 40 * steps, 1: SOUND 400 + 40 * steps, 1
  place = 1
  IF entry$ = word$(goal) THEN ending = SOLVED: extra = steps
  FindHelp
  DrawLadder
  DrawEntry
  IF ending = PLAYING THEN DrawClue ELSE LINE (240, 100)-(447, 424), 0, BF
END SUB

SUB TapBoard
  ' Above or below a letter turns it, on it chooses it, and the ladder takes the word.
  turning = 0
  IF tapX < 240 THEN TakeWord: EXIT SUB
  IF tapX > 447 OR tapY < 90 OR tapY > 262 THEN EXIT SUB
  place = (tapX - 244) \ 48 + 1: IF place > 4 THEN place = 4
  IF tapY < 150 THEN turning = -1
  IF tapY > 205 THEN turning = 1
  IF turning THEN TurnLetter turning ELSE DrawEntry
  turnAt# = TIMER + .5
END SUB

SUB TapButton
  ' A tap on a button goes there, and UseMenu does the rest. Elsewhere it closes the menu.
  IF tapX > 447 AND tapY > 195 AND tapY < 346 THEN
    i = (tapY - 178) \ 32
    IF i < 1 THEN i = 1
    IF i > 4 THEN i = 4
    IF i <> menuAt THEN sure = 0
    menuOpen = -1: menuAt = i
  ELSEIF menuOpen THEN
    menuOpen = 0: sure = 0
    Say "", 0
    DrawMenu
  END IF
END SUB

SUB TurnLetter (change)
  ' The next letter of the alphabet, or the one before. Z and A are neighbours.
  c = (ASC(MID$(entry$, place, 1)) - 65 + change + 26) MOD 26
  MID$(entry$, place, 1) = CHR$(65 + c)
  SOUND 500 + 10 * c, .2
  DrawEntry
END SUB

SUB UseBoard (k$)
  IF k$ = "drag" THEN                         ' A finger that stays there turns the letter on
    IF turning <> 0 AND TIMER > turnAt# THEN TurnLetter turning: turnAt# = TIMER + .15
    EXIT SUB
  END IF
  IF said THEN Say "", 0
  IF k$ = "tap" THEN TapBoard: EXIT SUB
  SELECT CASE k$
    CASE "left": place = place - 1: IF place < 1 THEN place = 4
      DrawEntry
    CASE "right": place = place MOD 4 + 1: DrawEntry
    CASE "up": TurnLetter -1
    CASE "down": TurnLetter 1
    CASE "enter": TakeWord
    CASE "space": menuOpen = -1: menuAt = 1: DrawMenu: SOUND 600, .3
    CASE "back"
      IF entry$ = climb$(steps) THEN StepBack ELSE entry$ = climb$(steps): place = 1: DrawEntry
    CASE "esc": ending = AWAY
    CASE "a" TO "z"
      IF LEN(k$) = 1 THEN
        MID$(entry$, place, 1) = UCASE$(k$)
        place = place MOD 4 + 1
        SOUND 500, .2
        DrawEntry
      END IF
  END SELECT
END SUB

SUB UseMenu (k$)
  SELECT CASE k$
    CASE "up": DO: menuAt = (menuAt + 2) MOD 4 + 1: LOOP WHILE menu$(menuAt) = "": sure = 0
    CASE "down": DO: menuAt = menuAt MOD 4 + 1: LOOP WHILE menu$(menuAt) = "": sure = 0
    CASE "enter", "space", "tap"
      s$ = LEFT$(menu$(menuAt), 4)
      IF s$ = "Show" AND sure = 0 THEN
        sure = -1
        Say "Do you give up? Press it again to see the solution, or Esc to go on.", 15
      ELSEIF s$ = "Star" AND sure = 0 AND k$ = "tap" THEN         ' A finger may miss
        sure = -1
        Say "Do you want to start again? Then press it once more.", 15
      ELSE
        menuOpen = 0: sure = 0
        Say "", 0
        MenuAction menuAt
      END IF
    CASE "esc", "left", "right": menuOpen = 0: sure = 0: Say "", 0
    CASE ELSE: EXIT SUB
  END SELECT
  SOUND 600, .3
  DrawMenu
  IF sure AND k$ = "tap" THEN Pause .4: x = PEN(0)          ' A double tap isn't enough
END SUB

FUNCTION WaitKey$
  DO: k$ = PressedKey$: LOOP WHILE k$ = ""
  WaitKey$ = k$
END FUNCTION

SUB Working
  ' Something to look at while the puzzle is made: a ladder that grows.
  IF rungs > 16 THEN EXIT SUB
  y = 440 - rungs * 21
  FOR i = 0 TO 1
    LINE (260 + i * 108, y - 20)-STEP(11, 21), 2, BF
    LINE (262 + i * 108, y - 20)-STEP(6, 21), 1, BF
  NEXT
  LINE (256, y - 12)-STEP(128, 7), 2, BF
  LINE (257, y - 11)-STEP(126, 4), 3, BF
  SOUND 200 + 30 * rungs, .2
  rungs = rungs + 1
END SUB

SUB WriteShare
  ' The page finds this file and offers to share it.
  i = FindDay(puzzle)
  s$ = "Solved in " + Clock$(timeOf(i)) + ", " + Plural$(hintsOf(i), "hint") + "."
  IF hintsOf(i) = 0 THEN s$ = "Solved in " + Clock$(timeOf(i)) + ", no hints."
  IF streak > 0 THEN s$ = s$ + " Streak:" + STR$(streak)
  ON ERROR GOTO FileTrouble
  trouble = 0
  OPEN "SHARE.TXT" FOR OUTPUT AS #1
  IF trouble = 0 THEN
    PRINT #1, "1990 Called: " + NICENAME + STR$(puzzle)
    PRINT #1, s$
    PRINT #1, Remark$ + "."
  END IF
  CLOSE #1
  ON ERROR GOTO 0
END SUB

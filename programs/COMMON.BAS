' Title: Common
' Kind: Daily
' About: What have these words in common? Say it early. New each day.
' Keys: Type an answer, or choose its letters with Arrows and Space. Enter says it. Esc goes back.
' Touch: Tap the letters, and then your answer to say it. A tap on a ? shows the next word.
DEFINT A-Z
CONST GAME = "COMMON", NICENAME = "Common"
CONST GOODBYE = "Something new to have in common, tomorrow."
CONST RULES = "What do all five have in common? The fewer words you need, the better."
CONST PERDAY = 24             ' Groups for each day of the week
CONST LASTTRIES = 3           ' How many wrong answers it takes in the end. Try 1

KeyData:
DATA "A to Z  type, or use", "        Arrows, Space", "Enter   say it. Empty:"
DATA "        the next word", "Esc     go back", ""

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

DIM SHARED theme$, accepted$, word$(5)       ' The day's group
DIM SHARED shown, tries                       ' Words that are open, and wrong answers at the end
DIM SHARED entry$, letters                    ' What is typed, and letters that hints have shown
DIM SHARED keyAt, pointing                    ' The key on the screen. pointing is -1 if it is used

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
' 1 to 5 are the notes, 6 their back, 9 the keys, 10 the pins, 11 the string.
ColourData:
DATA 15,7,18,  63,60,36,  63,47,53,  42,57,63,  46,61,41,  63,51,32,  29,17,34,  44,35,49
DATA 26,14,31,  34,21,39,  61,12,14,  51,13,22,  13,6,16,  63,20,18,  63,37,42,  63,62,58

' The groups: 24 for each day of the week, from the easy ones of Monday to the hard ones of Sunday.
' First what they have in common, then every answer that is right (words in the plural and small
' mistakes are fine anyway), and then the five words, from vague to clear.
GroupData:
' Monday
DATA Fruit, FRUIT, Date, Kiwi, Orange, Plum, Banana
DATA Colors, COLOR/COLOUR/PAINT, Rose, Orange, Violet, Green, Blue
DATA Planets, PLANET/SOLAR SYSTEM/SPACE, Mercury, Saturn, Earth, Mars, Jupiter
DATA Tools, TOOL/HARDWARE/DIY/CARPENTER/WORKSHOP, Plane, File, Drill, Saw, Hammer
DATA Birds, BIRD, Crane, Swift, Robin, Swallow, Eagle
DATA Fish, FISH/SEAFOOD, Perch, Sole, Skate, Tuna, Salmon
DATA Trees, TREE/WOOD/FOREST, Palm, Ash, Maple, Willow, Oak
DATA Flowers, FLOWER/PLANT/BLOSSOM, Iris, Poppy, Lily, Tulip, Daisy
DATA Musical instruments, INSTRUMENT/MUSIC/ORCHESTRA, Triangle, Recorder, Horn, Drum, Violin
DATA Furniture, FURNITURE, Bench, Cabinet, Bed, Table, Sofa
DATA Shapes, SHAPE/GEOMETRY/FIGURE, Star, Square, Oval, Circle, Rectangle
DATA Weather, WEATHER, Front, Hail, Shower, Fog, Thunderstorm
DATA Drinks, DRINK/BEVERAGE, Punch, Water, Milk, Tea, Lemonade
DATA Vegetables, VEGETABLE/VEG/VEGGIE, Squash, Leek, Pea, Cabbage, Carrot
DATA Sports, SPORT/OLYMPIC, Golf, Rowing, Hockey, Tennis, Baseball
DATA Clothes, CLOTHES/CLOTHING/WEAR/GARMENT/APPAREL/OUTFIT, Tie, Vest, Skirt, Sweater, Pants
DATA Parts of the body, BODY/BODY PART/ANATOMY, Palm, Calf, Chest, Elbow, Nose
DATA Jobs, JOB/PROFESSION/OCCUPATION/CAREER/WORK, Judge, Pilot, Nurse, Plumber, Teacher
DATA Farm animals, FARM/FARM ANIMAL/LIVESTOCK/BARNYARD, Goose, Goat, Horse, Pig, Cow
DATA Vehicles, VEHICLE/TRANSPORT/TRANSPORTATION/TRAFFIC/AUTOMOBILE, Tank, Van, Bus, Truck, Car
DATA Insects, INSECT/BUG, Cricket, Beetle, Wasp, Ant, Butterfly
DATA Metals, METAL, Lead, Tin, Iron, Copper, Gold
DATA Rooms of a house, ROOM/HOUSE/HOME, Den, Study, Hall, Kitchen, Bedroom
DATA Things to cook with, KITCHEN/COOK/COOKING/UTENSIL/COOKWARE, Whisk, Ladle, Spatula, Spoon, Frying pan
' Tuesday
DATA Languages, LANGUAGE/TONGUE, Polish, Latin, Dutch, French, English
DATA School supplies, SCHOOL/PENCIL CASE/STATIONERY/WRITING/OFFICE/CLASSROOM, Compass, Ruler, Eraser, Crayon, Pencil
DATA In the bathroom, BATHROOM/RESTROOM/BATH/WASH/WASHING/WASHROOM, Mirror, Towel, Sponge, Shower, Toothbrush
DATA At the beach, BEACH/OCEAN/SEASIDE/SEA/COAST/SHORE/VACATION/HOLIDAY, Crab, Umbrella, Towel, Shell, Sandcastle
DATA At the circus, CIRCUS, Ring, Lion, Tent, Juggler, Clown
DATA Dances, DANCE/DANCING, Twist, Salsa, Polka, Tango, Waltz
DATA Hats, HAT/HEADGEAR/HEADWEAR, Derby, Cap, Beret, Helmet, Sombrero
DATA Shoes, SHOE/FOOTWEAR/FEET/FOOT, Pump, Slipper, Clog, Boot, Sandal
DATA Dogs, DOG/BREED/PUPPY, Boxer, Pointer, Setter, Bulldog, Poodle
DATA Chess pieces, CHESS/BOARD GAME, Queen, Bishop, Knight, Rook, Pawn
DATA In fairy tales, FAIRY TALE/FAIRY/STORY/TALE, Apple, Wolf, Prince, Witch, Dragon
DATA Cold things, COLD/ICE/ICY/WINTER/FREEZING/FROZEN, Penguin, Fridge, Ski slope, Snowman, Iceberg
DATA Hot things, HOT/HEAT/WARM, Pepper, Desert, Oven, Sun, Fire
DATA Christmas things, CHRISTMAS/XMAS/SANTA/HOLIDAY, Star, Bell, Stocking, Carol, Reindeer
DATA At a wedding, WEDDING/MARRIAGE/MARRY/MARRIED, Speech, Cake, Ring, Groom, Bride
DATA At a birthday party, BIRTHDAY/PARTY, Card, Balloon, Present, Candle, Cake
DATA At breakfast, BREAKFAST/MORNING, Bacon, Juice, Toast, Cereal, Pancakes
DATA Things with wings, WING/FLY/FLYING, Stage, Angel, Bat, Plane, Bird
DATA Things with wheels, WHEEL, Suitcase, Skateboard, Stroller, Train, Bicycle
DATA African animals, AFRICA/AFRICAN/SAFARI/ZOO/SAVANNAH/WILD ANIMAL, Rhino, Hippo, Zebra, Giraffe, Lion
DATA Sweet things, SWEET/SUGAR/SUGARY/CANDY, Honey, Jam, Syrup, Chocolate, Lollipop
DATA White things, WHITE, Swan, Salt, Milk, Polar bear, Snow
DATA Yellow things, YELLOW, Canary, Butter, Sunflower, Lemon, Banana
DATA At the airport, AIRPORT/FLIGHT/FLYING/TRAVEL/PLANE/AIRPLANE/AIRLINE, Gate, Suitcase, Passport, Pilot, Runway
' Wednesday
DATA Red things, RED, Rose, Brick, Fire truck, Tomato, Blood
DATA Green things, GREEN, Envy, Emerald, Lawn, Cucumber, Frog
DATA Things with teeth, TEETH/TOOTH, Comb, Saw, Zipper, Shark, Dentist
DATA Things with keys, KEY/KEYBOARD, Map, Piano, Prison guard, Typewriter, Lock
DATA Things with strings, STRING/CORD, Kite, Tennis racket, Puppet, Harp, Guitar
DATA Things with a shell, SHELL, Nut, Egg, Snail, Oyster, Turtle
DATA Things with leaves, LEAVES/LEAF/PAGE, Table, Book, Salad, Tea, Forest
DATA Things with horns, HORN, Car, Devil, Goat, Bull, Unicorn
DATA Things with stripes, STRIPE/STRIPED/STRIPY/LINE, Barcode, Toothpaste, Wasp, Tiger, Zebra
DATA Things with spots, SPOT/SPOTTED/SPOTTY/DOT, Dice, Leopard, Measles, Ladybug, Dalmatian
DATA Things that melt, MELT/MELTING, Cheese, Butter, Candle, Snowman, Ice cream
DATA Round things, ROUND/BALL/SPHERE/ROLL/CIRCLE, Pea, Globe, Orange, Marble, Bubble
DATA Things with holes, HOLE, Button, Flute, Golf course, Swiss cheese, Donut
DATA Things that you fold, FOLD/FOLDING/FOLDED, Map, Letter, Lawn chair, Napkin, Paper hat
DATA Things that ring, RING/RINGING/BELL, Ears, Alarm clock, Church, Doorbell, Telephone
DATA Things that you peel, PEEL/PEELING/PEELED, Sticker, Shrimp, Potato, Onion, Banana
DATA Things that you climb, CLIMB/CLIMBING/GO UP, Rope, Stairs, Tree, Ladder, Mountain
DATA Things that you blow, BLOW/BLOWING/BREATH/AIR, Nose, Bubble, Whistle, Trumpet, Candle
DATA Things that you open, OPEN/OPENING/CLOSE/SHUT, Eyes, Umbrella, Envelope, Can, Door
DATA Things with a handle, HANDLE/HOLD, Suitcase, Mug, Umbrella, Frying pan, Door
DATA Things with a smell, SMELL/SMELLY/SCENT/ODOR/ODOUR/AROMA/STINK/STINKY, Garlic, Rose, Gasoline, Skunk, Perfume
DATA Sharp things, SHARP/POINT/POINTED/POINTY/CUT/PRICK/STAB, Thorn, Cactus, Razor, Needle, Knife
DATA Things with a screen, SCREEN/DISPLAY, Porch, Movie theater, Laptop, Phone, Television
DATA In the night sky, SKY/NIGHT/SPACE/UNIVERSE/ASTRONOMY, Satellite, Comet, Planet, Moon, Star
' Thursday
DATA Things with a trunk, TRUNK, Attic, Human body, Car, Oak, Elephant
DATA Things with scales, SCALE, Map, Justice, Kitchen, Snake, Fish
DATA Things with needles, NEEDLE, Compass, Record player, Hospital, Pine tree, Sewing box
DATA Things with a crown, CROWN, Tooth, Statue of Liberty, Princess, King, Queen
DATA Things with a bridge, BRIDGE, Violin, Nose, Ship, River, San Francisco
DATA Things with a tongue, TONGUE, Shoe, Bell, Snake, Dog, Mouth
DATA Things with a neck, NECK, Bottle, Guitar, Sweater, Swan, Giraffe
DATA Things with a head, HEAD, Nail, Beer, Lettuce, Coin, Hammer
DATA Things with a face, FACE, Cliff, Coin, Clock, Doll, Smiley
DATA Things with an eye, EYE, Potato, Storm, Needle, Pirate, Cyclops
DATA Things with legs, LEG, Journey, Pants, Table, Chair, Spider
DATA Things with arms, ARM/SLEEVE, Knight, Sofa, Sweater, Octopus, Human being
DATA Things with a foot, FOOT/FEET, Mountain, Page, Bed, Poem, Duck
DATA Things with hands, HAND, Clock, Card player, Worker, Pianist, Glove
DATA Things with a tail, TAIL, Comet, Coin, Kite, Tadpole, Monkey
DATA Things with seats, SEAT/SIT, Congress, Pants, Bicycle, Theater, Bench
DATA Things with a skin, SKIN, Drum, Pudding, Sausage, Grape, Human being
DATA Things with branches, BRANCH, Government, Bank, Family, River, Tree
DATA Things with roots, ROOT, Word, Hair, Tooth, Carrot, Tree
DATA Things with a ring, RING, Boxer, Circus, Bathtub, Saturn, Bride
DATA Things with a net, NET, Trapeze, Butterfly hunter, Goal, Fisherman, Tennis court
DATA Things with a cap, CAP, Mushroom, Knee, Pen, Bottle, Baseball player
DATA Things with buttons, BUTTON, Elevator, Accordion, Remote control, Shirt, Coat
DATA Things with a bed, BED, River, Garden, Truck, Hospital, Hotel
' Friday
DATA You can BREAK them, BREAK/BREAKING/BROKEN/BROKE, Silence, Record, Promise, Leg, Window
DATA You can CATCH them, CATCH/CATCHING/CAUGHT, Cold, Bus, Thief, Fish, Ball
DATA You can DRAW them, DRAW/DRAWING/DRAWN, Breath, Conclusion, Curtain, Line, Picture
DATA You can RUN them, RUN/RUNNING/RAN, Bath, Business, Risk, Errand, Marathon
DATA You can THROW them, THROW/THROWING/THROWN/THREW/TOSS, Party, Tantrum, Dice, Snowball, Javelin
DATA You can CRACK them, CRACK/CRACKING/CRACKED, Joke, Whip, Code, Safe, Egg
DATA You can BEAT them, BEAT/BEATING/BEATEN, Carpet, Record, Opponent, Egg white, Drum
DATA You can LOSE them, LOSE/LOSING/LOST/LOOSE, Weight, Temper, Your way, Game, Keys
DATA You can SAVE them, SAVE/SAVING/SAVED/RESCUE, Seat, Time, Energy, Document, Money
DATA You can PLAY them, PLAY/PLAYING/PLAYED, Trick, Fool, Record, Card, Piano
DATA You can RAISE them, RAISE/RAISING/LIFT/PUT UP, Eyebrow, Question, Children, Flag, Hand
DATA You can TIE them, TIE/TYING/TIED, Score, Ribbon, Package, Shoelace, Knot
DATA You can SPREAD them, SPREAD/SPREADING, Rumor, Wings, News, Germs, Butter
DATA You can TURN them, TURN/TURNING/TURNED/ROTATE/TWIST, Page, Corner, Key, Screw, Steering wheel
DATA You can CUT them, CUT/CUTTING/SCISSORS, Costs, Corner, Cake, Hair, Paper
DATA You can HOLD them, HOLD/HOLDING/HELD, Breath, Meeting, Line, Hand, Baby
DATA You can SKIP them, SKIP/SKIPPING/SKIPPED, Breakfast, Class, Page, Stone, Rope
DATA You can PICK them, PICK/PICKING/PICKED, Lock, Fight, Winner, Flower, Apple
DATA You can RIDE them, RIDE/RIDING/RODE/RIDDEN, Wave, Roller coaster, Camel, Bicycle, Horse
DATA You can FOLLOW them, FOLLOW/FOLLOWING/FOLLOWED, Recipe, Fashion, Advice, Leader, Footprints
DATA You can PAY them, PAY/PAYING/PAID, Attention, Compliment, Visit, Rent, Bill
DATA You can KEEP them, KEEP/KEEPING/KEPT, Bees, Diary, Promise, Change, Secret
DATA You can TAKE them, TAKE/TAKING/TAKEN/TOOK, Nap, Bus, Exam, Photo, Medicine
DATA You can STRIKE them, STRIKE/STRIKING/STRUCK/HIT, Oil, Pose, Deal, Match, Gong
' Saturday
DATA They go before BALL, BALL, Eye, Meat, Fire, Snow, Basket
DATA They go before LIGHT, LIGHT, High, Day, Flash, Candle, Traffic
DATA They go before HOUSE, HOUSE, Power, Full, Ware, Green, Dog
DATA They go before PAPER, PAPER, Sand, Wall, News, Toilet, Wrapping
DATA They go before BOOK, BOOK, Check, Year, Cook, Note, Text
DATA They go before FISH, FISH, Cat, Star, Sword, Jelly, Gold
DATA They go after WATER, WATER, Fall, Mill, Color, Melon, Proof
DATA They go before BOARD, BOARD, Card, Cup, Skate, Key, Surf
DATA They go after SNOW, SNOW, Drift, Storm, Plow, Flake, Man
DATA They go after SUN, SUN, Dial, Day, Flower, Burn, Glasses
DATA They go before ROOM, ROOM, Elbow, Mush, Class, Waiting, Bath
DATA They go before WAY, WAY, Gate, Half, Run, Sub, High
DATA They go before POT, POT, Jack, Melting, Flower, Coffee, Tea
DATA They go before BAG, BAG, Punch, Sleeping, Tea, Hand, Shopping
DATA They go before CARD, CARD, Score, Wild, Post, Credit, Birthday
DATA They go before LINE, LINE, Air, Dead, Head, Clothes, Finish
DATA They go before TIME, TIME, Over, Spring, Half, Dinner, Bed
DATA They go before BIRD, BIRD, Jail, Early, Black, Blue, Humming
DATA They go after HAND, HAND, Some, Book, Shake, Bag, Writing
DATA They go after FOOT, FOOT, Note, Step, Path, Print, Ball
DATA They go after FIRE, FIRE, Arm, Fly, Place, Works, Extinguisher
DATA They go before STONE, STONE, Key, Mile, Lime, Precious, Grave
DATA They go before TREE, TREE, Shoe, Family, Palm, Apple, Christmas
DATA They go before BOX, BOX, Juke, Sand, Match, Mail, Lunch
' Sunday
DATA An animal hides in each, ANIMAL/HIDDEN ANIMAL/CREATURE/BEAST, Escape, Crate, Scowl, Beard, Foxglove
DATA The same backwards, PALINDROME/BACKWARD/BACK/REVERSE/BOTH WAYS/MIRROR, Noon, Level, Radar, Madam, Racecar
DATA "No A, E, I, O or U", VOWEL/NO VOWEL/AEIOU/A E I O U, Sky, Myth, Crypt, Lynx, Rhythm
DATA A number hides in each, NUMBER/HIDDEN NUMBER/DIGIT/FIGURE, Money, Canine, Often, Weight, Twofold
DATA A silent K, SILENT K/SILENT/KN/K, Know, Knee, Knock, Knife, Knight
DATA A silent B, SILENT B/SILENT/MB/B, Debt, Doubt, Lamb, Comb, Thumb
DATA Words from French, FRENCH/FRANCE, Garage, Ballet, Menu, Croissant, Baguette
DATA Words from Italian, ITALIAN/ITALY, Umbrella, Balcony, Studio, Piano, Spaghetti
DATA Greek letters, GREEK/GREEK LETTER/GREECE, Delta, Pi, Omega, Beta, Alpha
DATA They sound like letters, LETTER/SOUND LIKE LETTER/ALPHABET, Sea, Tea, Eye, You, Bee
DATA There are seven of them, SEVEN/7, Seas, Wonders, Deadly sins, Dwarfs, Days of the week
DATA There are four of them, FOUR/4/QUARTET, Suits of cards, Winds, Seasons, Corners of a square, Wheels of a car
DATA There are twelve of them, TWELVE/12/DOZEN, Jurors, Edges of a cube, Zodiac signs, Hours on a dial, Months in a year
DATA There are three of them, THREE/3/TRIO/TRIPLE, Primary colors, Wise men, Musketeers, Little pigs, Triangle sides
DATA Units of measure, UNIT/MEASURE/MEASUREMENT/MEASURING/LENGTH/IMPERIAL, Foot, Cup, Yard, Pound, Mile
DATA Kinds of money, MONEY/CURRENCY/COIN/CASH, Crown, Mark, Pound, Dollar, Euro
DATA Countries, COUNTRY/NATION, Turkey, China, Jordan, Chad, France
DATA Signs of the zodiac, ZODIAC/STAR SIGN/HOROSCOPE/ASTROLOGY/CONSTELLATION, Twins, Scales, Crab, Archer, Ram
DATA From Shakespeare, SHAKESPEARE, Tempest, Caesar, Shrew, Juliet, Hamlet
DATA They can be BLIND, BLIND, Alley, Date, Spot, Love, Mole
DATA A body part hides in each, BODY/BODY PART/HIDDEN BODY, Farm, Clip, Legend, Earnest, Handsome
DATA A color hides in each, COLOR/COLOUR/HIDDEN COLOR, Scared, Titan, Marigold, Evergreen, Blueprint
DATA Other words backwards, BACKWARD/BACK/REVERSE/MIRROR/OTHER WAY, Live, Star, Part, Pots, Stressed
DATA Double letters, DOUBLE/DOUBLE LETTER/TWO LETTER/TWICE/PAIR, Apple, Coffee, Summer, Puzzle, Balloon

FUNCTION AlmostSame (typed$, wanted$)
  ' True for the same word, also with a small typing mistake: a letter too many, one that is
  ' missing or wrong, or two that changed places. Long words may have two mistakes.
  DIM cost(26, 26)
  long1 = LEN(typed$): long2 = LEN(wanted$)
  IF typed$ = wanted$ THEN AlmostSame = -1: EXIT FUNCTION
  IF long2 < 3 OR long1 = 0 OR long1 > 26 THEN EXIT FUNCTION
  allowed = 1: IF long2 > 7 THEN allowed = 2
  other = 1: IF long2 < 5 THEN other = 2      ' HAND and BAND are different things,
  gap = 1: IF long2 < 4 THEN gap = 2          ' and so are ARM and ARMY
  FOR i = 0 TO long1: cost(i, 0) = i * gap: NEXT
  FOR j = 0 TO long2: cost(0, j) = j * gap: NEXT
  FOR i = 1 TO long1
    FOR j = 1 TO long2
      a$ = MID$(typed$, i, 1): b$ = MID$(wanted$, j, 1)
      best = cost(i - 1, j - 1)
      IF a$ <> b$ THEN best = best + other
      IF cost(i - 1, j) + gap < best THEN best = cost(i - 1, j) + gap
      IF cost(i, j - 1) + gap < best THEN best = cost(i, j - 1) + gap
      IF i > 1 AND j > 1 THEN
        IF a$ = MID$(wanted$, j - 1, 1) AND b$ = MID$(typed$, i - 1, 1) THEN
          IF cost(i - 2, j - 2) + 1 < best THEN best = cost(i - 2, j - 2) + 1
        END IF
      END IF
      cost(i, j) = best
    NEXT
  NEXT
  AlmostSame = cost(long1, long2) <= allowed
END FUNCTION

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
  ' The string runs from note to note once more.
  PLAY "MB T180 L16 O3 C E G > C < G > C E G L4 > C"
  FOR pass = 1 TO 2
    FOR i = 1 TO 4
      DrawString i, 15
      Pause .08
      DrawString i, 11
    NEXT
  NEXT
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

FUNCTION Clean$ (s$)
  ' Capitals, digits and single spaces only.
  t$ = ""
  FOR i = 1 TO LEN(s$)
    c$ = UCASE$(MID$(s$, i, 1))
    IF (c$ >= "A" AND c$ <= "Z") OR (c$ >= "0" AND c$ <= "9") THEN
      t$ = t$ + c$
    ELSEIF RIGHT$(t$, 1) <> " " AND t$ <> "" AND c$ <> "'" THEN
      t$ = t$ + " "
    END IF
  NEXT
  Clean$ = RTRIM$(t$)
END FUNCTION

FUNCTION Clock$ (s)
  Clock$ = LTRIM$(STR$(s \ 60)) + ":" + RIGHT$("0" + LTRIM$(STR$(s MOD 60)), 2)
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

FUNCTION CutOff$ (s$, mark$)
  ' Takes the first part off a text, up to the mark.
  i = INSTR(s$, mark$)
  IF i = 0 THEN
    CutOff$ = s$: s$ = ""
  ELSE
    CutOff$ = LEFT$(s$, i - 1): s$ = MID$(s$, i + 1)
  END IF
END FUNCTION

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

SUB Disc (x, y, wide, high, c)
  ' A filled ellipse, line by line.
  FOR i = -high TO high
    half = wide * SQR(1 - (i / (high + .5)) ^ 2)
    LINE (x - half, y + i)-(x + half, y + i), c
  NEXT
END SUB

SUB DrawBoard
  LINE (0, 0)-(447, 453), 0, BF
  FOR i = 1 TO 5: DrawNote i: NEXT
  FOR i = 1 TO shown - 1: DrawString i, 11: NEXT
  DrawEntry
  FOR i = 1 TO 29: DrawKey i: NEXT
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
  ' The answer that is being typed, and the letters that hints have shown.
  LINE (8, 262)-(439, 304), 15, BF
  LINE (8, 302)-(439, 304), 14, BF
  s$ = entry$ + "_"
  BigText 18, 268, s$, 2, 12
  IF entry$ = "" THEN BigText 44, 276, "What do they have in common?", 1, 7
  LINE (0, 308)-(447, 326), 0, BF
  IF letters > 0 THEN
    s$ = ""
    main$ = MainWord$
    FOR i = 1 TO LEN(main$)
      c$ = MID$(main$, i, 1)
      IF i > letters AND c$ <> " " THEN c$ = "_"
      s$ = s$ + c$ + " "
    NEXT
    Center 224, 310, "Hint:  " + s$, 1, 14
  END IF
END SUB

SUB DrawKey (i)
  ' 26 letters, then a space, a key that rubs out, and one that leads to the menu.
  wide = 40: IF i > 26 THEN wide = 55
  middle = KeyX(i): x = middle - wide \ 2: y = 330 + KeyRow(i) * 41
  c = 9: ink = 15
  IF pointing AND i = keyAt THEN c = 14: ink = 12
  LINE (x, y)-STEP(wide - 1, 36), c, BF
  SELECT CASE i
    CASE 27: Center middle, y + 11, "Space", 1, ink
    CASE 28: Center middle, y + 11, "Erase", 1, ink
    CASE 29: Center middle, y + 11, "Menu", 1, ink
    CASE ELSE: Center middle + 1, y + 3, CHR$(64 + i), 2, ink
  END SELECT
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

SUB DrawNote (i)
  x = NoteX(i): y = 8 + (i - 1) * 50
  LINE (x + 4, y + 4)-STEP(351, 43), 12, BF   ' Its shadow
  IF i <= shown THEN
    LINE (x, y)-STEP(351, 43), i, BF
    Center x + 176, y + 7, word$(i), 2, 12
  ELSE
    LINE (x, y)-STEP(351, 43), 6, BF
    LINE (x + 4, y + 4)-STEP(343, 35), 9, B
    Center x + 176, y + 7, "?", 2, 9
  END IF
  IF i <= shown THEN Disc PinX(i), y + 8, 5, 5, 10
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

SUB DrawString (i, c)
  ' From the pin of one note to that of the next.
  x1 = PinX(i): y1 = 16 + (i - 1) * 50
  FOR j = 0 TO 1
    LINE (x1 + j, y1)-(PinX(i + 1) + j, y1 + 50), c
    LINE (x1, y1 + j)-(PinX(i + 1), y1 + 50 + j), c
  NEXT
  FOR j = i TO i + 1                          ' Pins and words are in front of it
    Disc PinX(j), 16 + (j - 1) * 50, 5, 5, 10
    Center NoteX(j) + 176, 15 + (j - 1) * 50, word$(j), 2, 12
  NEXT
END SUB

SUB DrawTitle
  ' Six notes with a letter each, on one string.
  CLS
  FOR i = 1 TO 6
    x = 26 + (i - 1) * 100: y = 48 + ((i * 3) MOD 4) * 16
    LINE (x + 6, y + 6)-STEP(87, 107), 12, BF
    LINE (x, y)-STEP(87, 107), (i - 1) MOD 5 + 1, BF
    Center x + 47, y + 12, MID$(GAME, i, 1), 6, 7
    Center x + 44, y + 9, MID$(GAME, i, 1), 6, 12
  NEXT
  FOR i = 1 TO 6
    x = 70 + (i - 1) * 100: y = 56 + ((i * 3) MOD 4) * 16
    x2 = x + 100: y2 = 56 + ((i * 3 + 3) MOD 4) * 16
    IF i < 6 THEN
      FOR j = 0 TO 20                         ' It hangs down a little
        sag = 20 - (j - 10) * (j - 10) \ 5
        xx = x + (x2 - x) * j \ 20: yy = y + (y2 - y) * j \ 20 + sag
        IF j > 0 THEN LINE (oldX, oldY)-(xx, yy), 11: LINE (oldX, oldY + 1)-(xx, yy + 1), 11
        oldX = xx: oldY = yy
      NEXT
    END IF
    Disc x, y, 7, 7, 10
    Disc x - 2, y - 2, 2, 2, 15
  NEXT
  Center 320, 222, "Five words come one after another.", 1, 15
  Center 320, 246, "What do they have in common? Say it as early as you can.", 1, 7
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

FUNCTION Fits (guess$)
  ' Compares the guess with every answer that is right. It fits if it has all the words of the
  ' answer. Other words in it don't matter, such as THINGS THAT ARE.
  all$ = accepted$
  DO WHILE all$ <> ""
    answer$ = CutOff$(all$, "/")
    IF AlmostSame(Together$(guess$), Together$(answer$)) THEN Fits = -1: EXIT FUNCTION
    good = -1
    DO WHILE answer$ <> ""
      wanted$ = Singular$(CutOff$(answer$, " "))
      rest$ = guess$
      here = 0
      DO WHILE rest$ <> ""
        IF AlmostSame(Singular$(CutOff$(rest$, " ")), wanted$) THEN here = -1
      LOOP
      good = good AND here
    LOOP
    IF good THEN Fits = -1: EXIT FUNCTION
  LOOP
END FUNCTION

SUB GiveHint
  ' Shows how long the answer is and its first letter, then one letter more each time.
  IF letters >= LEN(MainWord$) - 1 THEN Say "There are no more hints.", 15: EXIT SUB
  hints = hints + 1
  letters = letters + 1
  ShowHints
  DrawEntry
  SOUND 700, 1: SOUND 900, 1
END SUB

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

FUNCTION KeyRow (i)
  KeyRow = (i - 1) \ 10
  IF i > 26 THEN KeyRow = 2
END FUNCTION

FUNCTION KeyX (i)
  ' The middle of a key on the screen.
  KeyX = 28 + ((i - 1) MOD 10) * 43
  IF i > 26 THEN KeyX = 294 + (i - 27) * 59
END FUNCTION

FUNCTION Level$ (d)
  Level$ = "5 words, " + RTRIM$(MID$("easy     easy     fair     fair     tricky   hard     very hard", d * 9 - 8, 9))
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

FUNCTION MainWord$
  ' The first of the right answers. The hints show its letters.
  t$ = accepted$
  MainWord$ = CutOff$(t$, "/")
END FUNCTION

SUB MakePuzzle
  ' Every week has the next group for each of its days, in a mixed order. So each of them comes
  ' back after 24 weeks, which is 168 days.
  week = (puzzle - 1) \ 7
  number = (week * 7 + weekday * 5) MOD PERDAY + 1 + (weekday - 1) * PERDAY
  RESTORE GroupData
  FOR i = 1 TO number
    READ theme$, accepted$
    FOR j = 1 TO 5: READ word$(j): NEXT
  NEXT
  Center 320, 40, "Five words for day" + STR$(puzzle), 2, 14
  FOR i = 1 TO 5
    LINE (32 + i * 96, 200)-STEP(88, 60), 12, BF
    LINE (28 + i * 96, 196)-STEP(88, 60), i, BF
    Center 72 + i * 96, 210, "?", 2, 12
    Disc 72 + i * 96, 202, 5, 5, 10
    SOUND 300 + 80 * i, 1
    Pause .13
  NEXT
  shown = 1: tries = 0: letters = 0
  entry$ = "": keyAt = 1: pointing = 0
END SUB

SUB MenuAction (i)
  SELECT CASE i
    CASE 1: GiveHint
    CASE 2: NextWord
    CASE 3: entry$ = "": DrawEntry
    CASE 4: ending = GAVEUP: ShowAnswer
  END SELECT
END SUB

SUB NextWord
  IF shown = 5 THEN Say "Those were all five. Now you must say it.", 15: EXIT SUB
  shown = shown + 1
  DrawNote shown
  DrawString shown - 1, 11
  SOUND 400, .5: SOUND 600, .5
END SUB

FUNCTION NoteX (i)
  ' The notes hang a little to the left and to the right.
  NoteX = 40 + ((i * 2) MOD 5 - 2) * 14
END FUNCTION

FUNCTION Num$ (amount)
  ' A number as text without the space in front.
  Num$ = LTRIM$(STR$(amount))
END FUNCTION

SUB Pause (s!)
  t# = TIMER
  DO: LOOP WHILE TIMER < t# + s! AND TIMER >= t#
END SUB

FUNCTION PinX (i)
  IF i MOD 2 THEN PinX = NoteX(i) + 30 ELSE PinX = NoteX(i) + 322
END FUNCTION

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
  menu$(1) = "Hint": menu$(2) = "Next word": menu$(3) = "Erase it all": menu$(4) = "Show the answer"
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

SUB PressKey
  ' The key on the screen that is chosen.
  SELECT CASE keyAt
    CASE 27: TypeLetter " "
    CASE 28: RubOut
    CASE 29: menuOpen = -1: menuAt = 1: DrawMenu: SOUND 600, .3
    CASE ELSE: TypeLetter CHR$(64 + keyAt)
  END SELECT
END SUB

FUNCTION Remark$
  Remark$ = "After" + STR$(extraOf(FindDay(puzzle))) + " of 5 words"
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

SUB RubOut
  IF entry$ <> "" THEN entry$ = LEFT$(entry$, LEN(entry$) - 1): DrawEntry: SOUND 250, .2
END SUB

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

SUB SayAnswer
  ' Enter: a guess, or the next word if there is none.
  guess$ = Clean$(entry$)
  IF guess$ = "" THEN
    NextWord
  ELSEIF Fits(guess$) THEN
    ending = SOLVED
    extra = shown
    ShowAnswer
  ELSE
    SOUND 150, 2: SOUND 110, 3
    entry$ = ""
    DrawEntry
    IF shown < 5 THEN
      NextWord
      Say "No, not " + guess$ + ". Here is another word.", 13
    ELSE
      tries = tries + 1
      s$ = "No, not " + guess$ + ". "
      IF tries = LASTTRIES THEN
        ending = GAVEUP: ShowAnswer
      ELSEIF tries = LASTTRIES - 1 THEN
        Say s$ + "One more try!", 13
      ELSE
        Say s$ + "You have" + STR$(LASTTRIES - tries) + " more tries.", 13
      END IF
    END IF
  END IF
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

SUB ShowAnswer
  ' Opens all words, and writes below what they have in common.
  shown = 5
  LINE (0, 0)-(447, 453), 0, BF
  FOR i = 1 TO 5: DrawNote i: NEXT
  FOR i = 1 TO 4: DrawString i, 11: NEXT
  LINE (8, 290)-(439, 360), 12, BF
  LINE (4, 286)-(435, 356), 15, BF
  LINE (4, 353)-(435, 356), 14, BF
  Center 220, 296, "In common:", 1, 7
  Center 220, 316, theme$, 2, 12
END SUB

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

FUNCTION Singular$ (w$)
  ' A word without the ending of the plural.
  s$ = w$
  IF LEN(s$) > 3 AND RIGHT$(s$, 1) = "S" AND RIGHT$(s$, 2) <> "SS" THEN
    s$ = LEFT$(s$, LEN(s$) - 1)
    IF RIGHT$(s$, 2) = "IE" THEN s$ = LEFT$(s$, LEN(s$) - 2) + "Y"
    IF RIGHT$(s$, 3) = "SHE" OR RIGHT$(s$, 3) = "CHE" OR RIGHT$(s$, 2) = "XE" THEN s$ = LEFT$(s$, LEN(s$) - 1)
  END IF
  Singular$ = s$
END FUNCTION

SUB TapBoard
  ' A tap opens the next word, says the answer, or presses the nearest key.
  IF tapX > 447 THEN EXIT SUB
  SELECT CASE tapY
    CASE IS < 255: IF (tapY - 5) \ 50 >= shown THEN NextWord
    CASE IS < 307: IF entry$ <> "" THEN SayAnswer
    CASE 318 TO 460
      IF pointing THEN pointing = 0: DrawKey keyAt
      row = (tapY - 328) \ 41: IF row > 2 THEN row = 2
      nearest = 999
      FOR i = 1 TO 29
        IF KeyRow(i) = row AND ABS(KeyX(i) - tapX) < nearest THEN nearest = ABS(KeyX(i) - tapX): keyAt = i
      NEXT
      PressKey
  END SELECT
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

FUNCTION Together$ (s$)
  ' A text without its spaces, so that FAIRYTALE is as good as FAIRY TALE.
  t$ = "": rest$ = s$
  DO WHILE rest$ <> "": t$ = t$ + CutOff$(rest$, " "): LOOP
  Together$ = Singular$(t$)
END FUNCTION

SUB TypeLetter (c$)
  IF LEN(entry$) = 24 THEN SOUND 110, 1: EXIT SUB
  IF c$ = " " AND (entry$ = "" OR RIGHT$(entry$, 1) = " ") THEN EXIT SUB
  entry$ = entry$ + UCASE$(c$)
  SOUND 500, .2
  DrawEntry
END SUB

SUB UseBoard (k$)
  IF said THEN Say "", 0
  IF k$ = "tap" THEN TapBoard: EXIT SUB
  was = keyAt
  SELECT CASE k$
    CASE "left": keyAt = keyAt - 1: IF keyAt < 1 THEN keyAt = 29
    CASE "right": keyAt = keyAt MOD 29 + 1
    CASE "up", "down"                         ' The nearest key in the other row
      row = KeyRow(was) + 1: IF k$ = "up" THEN row = row + 1
      nearest = 999
      FOR i = 1 TO 29
        IF KeyRow(i) = row MOD 3 AND ABS(KeyX(i) - KeyX(was)) < nearest THEN
          nearest = ABS(KeyX(i) - KeyX(was)): keyAt = i
        END IF
      NEXT
    CASE "space"
      IF pointing THEN PressKey ELSE TypeLetter " "
      EXIT SUB
    CASE "enter": SayAnswer: EXIT SUB
    CASE "back": RubOut: EXIT SUB
    CASE "esc": ending = AWAY: EXIT SUB
    CASE ELSE
      IF LEN(k$) = 1 THEN
        IF (k$ >= "a" AND k$ <= "z") OR (k$ >= "0" AND k$ <= "9") THEN
          pointing = 0                        ' The space bar makes a space again
          DrawKey keyAt
          TypeLetter k$
        END IF
      END IF
      EXIT SUB
  END SELECT
  IF pointing = 0 THEN keyAt = was: pointing = -1       ' The first arrow only shows the key
  DrawKey was
  DrawKey keyAt
  SOUND 600, .2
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

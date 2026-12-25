' Title: Fire
' Kind: Graphics
' About: Flames that lick up the screen, and a word that never burns out.
' Keys: Space next fire. Enter color. Up, Down height. Left, Right wind. Esc ends.
' Touch: Tap for the next fire, at the top right for other colors. Slide to play with the flames. Buttons: arrows
'
' How it works: every spot takes the average heat of two spots below it and
' loses a little. That is all. Do it for the whole screen, again and again,
' and it looks like fire.
DEFINT A-Z

' Things to try:
CONST BURN$ = "FIRE"          ' The word that burns. Try your own name.
CONST WHITEHOT = 63           ' The hottest colour. The palette has 64 of them.
CONST KINDS = 4               ' Word, wall, campfire, fireballs

' The picture, as PUT wants it: two numbers for its size and then its pixels,
' two to a number. A number is one spot: 257 * colour is that colour twice.
' There are 100 rows of 160 spots, and each row is there two times.
DIM SHARED pic(32001)
DIM SHARED cool(32639)        ' From the heat of two spots to that above them
DIM SHARED spot(3000), spots  ' Where the letters of the word are
DIM SHARED kind, tint, height, wind
DIM SHARED top                ' The first row that isn't cold
DIM SHARED notice#            ' When the words at the top go away

RANDOMIZE TIMER
SCREEN 13
PEN ON
kind = 1: tint = 1: height = 5: wind = 0
FindLetters
SetColors
SetHeight
Tell "Space: next fire    Enter: next color"
notice# = TIMER + 8

DO
  Burn
  Feed
  Show
  k$ = INKEY$
  ' A finger that slides or stays brings fire. If it only taps, the next one comes.
  IF PEN(0) THEN held = 1: began# = TIMER
  IF held AND PEN(3) THEN
    Flame PEN(4) \ 2, PEN(5) \ 2
  ELSEIF held THEN
    held = 0
    IF TIMER < began# + .35 AND ABS(PEN(4) - PEN(1)) + ABS(PEN(5) - PEN(2)) < 16 THEN
      k$ = " "
      IF PEN(1) >= 160 AND PEN(2) < 30 THEN k$ = CHR$(13)
    END IF
  END IF
  SELECT CASE k$
    CASE " "
      kind = kind MOD KINDS + 1
      SetHeight
      Tell MID$("The word      Wall of fire  Campfire      Fireballs", kind * 14 - 13, 14)
    CASE CHR$(13)
      tint = tint MOD 5 + 1
      SetColors
      Tell MID$("Wood  Gas   CopperGhost Rose  ", tint * 6 - 5, 6)
    CASE CHR$(0) + "H"
      IF height < 9 THEN height = height + 1
      SetHeight
      Tell "Height" + STR$(height)
    CASE CHR$(0) + "P"
      IF height > 1 THEN height = height - 1
      SetHeight
      Tell "Height" + STR$(height)
    CASE CHR$(0) + "K"
      IF wind > -3 THEN wind = wind - 1
      Tell "Wind " + WindText$
    CASE CHR$(0) + "M"
      IF wind < 3 THEN wind = wind + 1
      Tell "Wind " + WindText$
  END SELECT
LOOP UNTIL k$ = CHR$(27)

SCREEN 0: WIDTH 80
PRINT "The fire is out."

' Works out the next picture from the last one, from the top down.
SUB Burn STATIC
  ' Above the flames is nothing to do, so find out where they end
  warm = 0
  FOR i = 2 + top * 320 TO 161 + top * 320
    IF pic(i) THEN warm = 1
  NEXT
  IF warm = 0 AND top < 60 THEN top = top + 1
  IF warm = 1 THEN top = top - 2
  IF top < 0 THEN top = 0

  sway! = sway! + .15
  FOR y = top TO 97
    ' Look one row down and two rows down, and a bit to the side: it sways.
    lean! = SIN(sway! + y * .13) * .5 + SIN(sway! * 1.7 - y * .05) * .4 - wind * .45
    side = INT(lean! + RND)
    one = 320 + side
    IF y AND 1 THEN two = 641 + side ELSE two = 639 + side
    a = RND * 250: b = RND * 250: c = RND * 250: d = RND * 250
    ' Four spots a turn, because going round a loop takes time as well
    one1 = one + 1: one2 = one + 2: one3 = one + 3
    two1 = two + 1: two2 = two + 2: two3 = two + 3
    FOR i = 2 + y * 320 TO 158 + y * 320 STEP 4
      v = cool(pic(i + one) + pic(i + two) + a): pic(i) = v: pic(i + 160) = v
      v = cool(pic(i + one1) + pic(i + two1) + b): pic(i + 1) = v: pic(i + 161) = v
      v = cool(pic(i + one2) + pic(i + two2) + c): pic(i + 2) = v: pic(i + 162) = v
      v = cool(pic(i + one3) + pic(i + two3) + d): pic(i + 3) = v: pic(i + 163) = v
    NEXT
  NEXT
  ' Cold air blows through it, which makes tongues out of the flames
  IF kind < 4 THEN
    FOR n = 1 TO 5
      x = RND * 145: y = 30 + RND * 54
      FOR i = 0 TO 14
        FOR j = 0 TO 8
          far = (i - 7) * (i - 7) + (j - 4) * (j - 4) * 3
          IF far < 48 THEN
            h = pic(2 + (y + j) * 320 + x + i) AND 255
            Heat x + i, y + j, h * (.55 + far * .009)
          END IF
        NEXT
      NEXT
    NEXT
  END IF
END SUB

' Lights the spots that the fire starts from.
SUB Feed STATIC
  SELECT CASE kind
    CASE 1
      Embers 0, 159, 0
      FOR i = 1 TO spots
        pic(spot(i)) = WHITEHOT * 257
        pic(spot(i) + 160) = WHITEHOT * 257
      NEXT
    CASE 2
      Embers 0, 159, 14
    CASE 3
      Embers 42, 117, 7
      WoodLog 42, 97, 1
      WoodLog 117, 97, -1
    CASE 4
      Embers 0, 159, 0
      angle! = angle! + .07
      FOR ball = 0 TO 2
        x = 80 + 58 * COS(angle! + ball * 2.1)
        y = 60 + 28 * SIN(angle! * 1.7 + ball * 2.1)
        Flame x, y
      NEXT
  END SELECT
END SUB

' A ball of fire around a spot. Not all of it has to be in the picture.
SUB Flame (x, y)
  FOR i = -4 TO 4
    FOR j = -4 TO 4
      IF i * i + j * j < 18 AND x + i >= 0 AND x + i < 160 AND y + j >= 0 AND y + j < 98 THEN Heat x + i, y + j, 45 + RND * 18
    NEXT
  NEXT
END SUB

' A log that lies on another one: dark, with cracks that glow.
SUB WoodLog (x, y, direction)
  FOR i = 0 TO 61
    FOR j = 0 TO 6
      h = 3 + j
      IF (i * 7 + j * 11) MOD 17 < 2 THEN h = 20 + RND * 25
      IF j = 6 THEN h = 40 + RND * 23
      Heat x + i * direction, y - i \ 5 - j, h
    NEXT
  NEXT
END SUB

' The bed of the fire, from one spot to another. Every picture changes a few
' places in it, some to hot and some to cold. No changes puts it out.
SUB Embers (from, last, changes) STATIC
  DIM bed(-1 TO 160)
  FOR n = 1 TO changes
    x = from + RND * (last - from - 8)
    IF RND < .6 THEN h = WHITEHOT ELSE h = 12
    FOR i = x TO x + 3 + RND * 5
      bed(i) = h
    NEXT
  NEXT
  FOR i = 0 TO 159
    IF changes = 0 OR i < from OR i > last THEN bed(i) = 0
    h = (bed(i - 1) + bed(i) * 2 + bed(i + 1)) \ 4
    Heat i, 98, h
    Heat i, 99, h
  NEXT
END SUB

' Gives a spot some heat.
SUB Heat (x, y, h)
  i = 2 + y * 320 + x
  pic(i) = h * 257
  pic(i + 160) = h * 257
  IF y < top THEN top = y
END SUB

' Prints the word where nobody sees it and keeps where its dots are.
SUB FindLetters
  IF BURN$ = "" THEN EXIT SUB
  FOR i = 0 TO 255: PALETTE i, 0: NEXT
  LOCATE 1, 1: PRINT BURN$;
  size = 152 \ (LEN(BURN$) * 8)
  IF size > 5 THEN size = 5
  IF size < 1 THEN size = 1
  left = 80 - LEN(BURN$) * 4 * size
  FOR y = 0 TO 7
    FOR x = 0 TO LEN(BURN$) * 8 - 1
      IF POINT(x, y) > 0 THEN
        FOR i = 0 TO size * size - 1
          atx = left + x * size + i MOD size
          aty = 88 - (8 - y) * size + i \ size
          IF spots < 3000 AND atx >= 0 AND atx < 160 THEN
            spots = spots + 1
            spot(spots) = 2 + atx + aty * 320
          END IF
        NEXT
      END IF
    NEXT
  NEXT
  CLS
END SUB

' From two heats to the next one, for each pair and with 257 kinds of luck.
SUB SetHeight
  most = WHITEHOT
  SELECT CASE kind
    CASE 1: loss! = 6 / height: most = 44     ' Darker than the word itself
    CASE 3: loss! = 3 / height
    CASE ELSE: loss! = 2.6 / height
  END SELECT
  FOR both = 0 TO 126
    FOR luck = 0 TO 256
      h = both / 2 - loss! * RND * 2
      IF h < 0 THEN h = 0
      IF h > most THEN h = most
      cool(both * 257 + luck) = h * 257
    NEXT
  NEXT
END SUB

' Black, through two colours of the flame, to white.
SUB SetColors
  SELECT CASE tint
    CASE 1: r = 63: g = 12: b = 0: r2 = 63: g2 = 50: b2 = 8
    CASE 2: r = 4: g = 14: b = 60: r2 = 20: g2 = 48: b2 = 63
    CASE 3: r = 0: g = 36: b = 14: r2 = 40: g2 = 63: b2 = 20
    CASE 4: r = 22: g = 22: b = 30: r2 = 46: g2 = 48: b2 = 54
    CASE 5: r = 48: g = 0: b = 34: r2 = 63: g2 = 34: b2 = 40
  END SELECT
  FOR i = 0 TO WHITEHOT
    SELECT CASE i
      CASE IS < 26: Mix i, 0, 0, 0, r, g, b, i / 26
      CASE IS < 50: Mix i, r, g, b, r2, g2, b2, (i - 26) / 24
      CASE ELSE: Mix i, r2, g2, b2, 63, 63, 58, (i - 50) / 13
    END SELECT
  NEXT
  PALETTE 100, 65536 * 40 + 256& * 46 + 50
END SUB

' Sets a colour somewhere between two others.
SUB Mix (n, r1, g1, b1, r2, g2, b2, part!)
  r& = r1 + (r2 - r1) * part!
  g& = g1 + (g2 - g1) * part!
  b& = b1 + (b2 - b1) * part!
  PALETTE n, b& * 65536 + g& * 256 + r&
END SUB

' Puts the picture on the screen, below the words if there are any.
SUB Show
  IF notice# > 0 AND TIMER < notice# THEN
    ' The size goes right in front of row 16, and PUT starts from there.
    pic(2560) = 2560: pic(2561) = 184
    PUT (0, 16), pic(2560), PSET
    pic(2560) = 0: pic(2561) = 0
  ELSE
    pic(0) = 2560: pic(1) = 200      ' 320 pixels of 8 bits, 200 lines
    PUT (0, 0), pic, PSET
    notice# = 0
  END IF
END SUB

' Shows a line at the top for three seconds.
SUB Tell (text$)
  LINE (0, 0)-(319, 15), 0, BF
  COLOR 100
  t$ = RTRIM$(text$)
  LOCATE 1, 21 - LEN(t$) \ 2
  PRINT t$;
  notice# = TIMER + 3
END SUB

' The wind as arrows
FUNCTION WindText$
  IF wind < 0 THEN WindText$ = STRING$(-wind, "<")
  IF wind = 0 THEN WindText$ = "none"
  IF wind > 0 THEN WindText$ = STRING$(wind, ">")
END FUNCTION

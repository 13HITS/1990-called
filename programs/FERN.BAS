' Title: Fractal plants
' Kind: Graphics
' About: A book of plants that grow from a handful of numbers.
' Keys: Space next plant. Enter another of the same. Up, Down day or night. Esc ends.
' Touch: Tap for the next plant. Tap the words at the top to do what they say.
'
' How it works: there are two ways to grow a plant here.
' The chaos game jumps from dot to dot. For each jump it picks one of four
' rules by chance, and yet the dots always end up as the same fern.
' Branching lets every twig do what the trunk did, only smaller.
DEFINT A-Z

' Things to try:
CONST DOTS = 90000            ' Dots in a plant of the chaos game
CONST KINDS = 7
CONST PAGETIME = 20           ' Seconds before the page turns by itself
CONST MOSTTIPS = 1800

CONST GROUND = 418            ' The line that trees stand on

DIM SHARED tx!(MOSTTIPS), ty!(MOSTTIPS)    ' Where each twig is now,
DIM SHARED ta!(MOSTTIPS), tw!(MOSTTIPS)    ' its direction and its width,
DIM SHARED togo!(MOSTTIPS), level(MOSTTIPS)         ' how long it still grows
DIM SHARED tips
DIM SHARED kind, night, k$, page

RANDOMIZE TIMER
SCREEN 12
PEN ON
kind = 1: page = 1
DO
  k$ = ""
  NewPage
  VIEW SCREEN (13, 13)-(626, 466)          ' Nothing grows out of the frame
  SELECT CASE kind
    CASE 1, 3, 5: ChaosGame
    CASE ELSE: Branching
  END SELECT
  IF k$ = "" OR k$ = CHR$(0) + "H" OR k$ = CHR$(0) + "P" THEN Wind
  IF k$ = "" OR k$ = " " THEN kind = kind MOD KINDS + 1
  VIEW
  page = page + 1
LOOP UNTIL k$ = CHR$(27)
SCREEN 0: WIDTH 80
PRINT "The book is closed."

' Grows a tree or an herb: all twigs grow a little, then all again.
SUB Branching
  LINE (90, GROUND)-(549, GROUND), 11
  LINE (150, GROUND + 3)-(489, GROUND + 3), 11, , &HF3F0
  tips = 1
  tx!(1) = 320: ty!(1) = GROUND: ta!(1) = (RND - .5) * .12: level(1) = 0
  SELECT CASE kind
    CASE 2: tw!(1) = 21: togo!(1) = 82
    CASE 4: tw!(1) = 27: togo!(1) = 70
    CASE 6: tw!(1) = 15: togo!(1) = 34
    CASE 7: tw!(1) = 5: togo!(1) = 100
  END SELECT
  DO WHILE tips > 0
    t# = TIMER
    FOR i = tips TO 1 STEP -1
      GrowTip i
    NEXT
    GetKey
    IF k$ <> "" THEN EXIT SUB
    DO: LOOP WHILE TIMER < t# + .016
  LOOP
END SUB

' Lets one twig grow by a bit. At its end it makes new ones, or a blossom.
SUB GrowTip (i)
  far! = 2.5
  IF far! > togo!(i) THEN far! = togo!(i)
  x! = tx!(i): y! = ty!(i): w! = tw!(i): a! = ta!(i)
  SELECT CASE kind
    CASE 2: a! = a! + (RND - .5) * .13 - a! * .006
    CASE 4
      a! = a! + (RND - .5) * .3
      IF ABS(a!) > 1.3 THEN a! = a! - SGN(a!) * .06    ' Not down to the ground
    CASE 6
      IF level(i) < 50 THEN a! = a! * .9 ELSE a! = a! + SGN(a!) * .006
    CASE 7: a! = a! * .985
  END SELECT
  ta!(i) = a!
  x2! = x! + far! * SIN(a!): y2! = y! - far! * COS(a!)
  light = 9: middle = 10: dark = 11
  IF kind = 7 THEN light = 3: middle = 5: dark = 7
  IF w! < 1.6 THEN
    LINE (x!, y!)-(x2!, y2!), middle
  ELSE
    ' Light on the left, dark on the right
    a! = COS(ta!(i)) * w! / 2: b! = SIN(ta!(i)) * w! / 2
    FOR n = 0 TO 3
      px! = x! + (x2! - x!) * n / 3: py! = y! + (y2! - y!) * n / 3
      LINE (px! - a!, py! - b!)-(px! + a!, py! + b!), middle
      LINE -(px! + a! * .1, py! + b! * .1), dark
      LINE (px! - a!, py! - b!)-(px! - a! * .5, py! - b! * .5), light
    NEXT
  END IF
  IF kind = 6 AND level(i) >= 50 THEN      ' Needles
    a! = 7 + RND * 5
    LINE (x2!, y2!)-(x2! + a! * SIN(ta!(i) - .7), y2! - a! * COS(ta!(i) - .7)), 3 + RND * 5
    LINE (x2!, y2!)-(x2! + a! * SIN(ta!(i) + .7), y2! - a! * COS(ta!(i) + .7)), 3 + RND * 5
  END IF
  tx!(i) = x2!: ty!(i) = y2!
  togo!(i) = togo!(i) - far!
  IF togo!(i) > .1 THEN EXIT SUB

  ' It is as long as it gets
  lv = level(i): a! = ta!(i)
  tips = tips - 1             ' The last one takes its place
  n = tips + 1
  tx!(i) = tx!(n): ty!(i) = ty!(n): ta!(i) = ta!(n)
  tw!(i) = tw!(n): togo!(i) = togo!(n): level(i) = level(n)
  SELECT CASE kind
    CASE 2
      IF lv < 8 THEN
        long! = 62 * .82 ^ lv
        AddTip x2!, y2!, a! - .25 - RND * .32, w! * .7, long! * (.6 + RND * .6), lv + 1
        AddTip x2!, y2!, a! + .25 + RND * .32, w! * .7, long! * (.6 + RND * .6), lv + 1
        IF RND < .22 THEN AddTip x2!, y2!, a! + (RND - .5) * .4, w! * .6, long! * .8, lv + 1
      END IF
      IF lv > 4 THEN Blossom x2!, y2!, 2 + INT(RND * 3), 8
    CASE 4
      IF lv < 8 THEN
        long! = 56 * .83 ^ lv
        AddTip x2!, y2!, a! - .3 - RND * .5, w! * .68, long! * (.5 + RND * .7), lv + 1
        AddTip x2!, y2!, a! + .3 + RND * .5, w! * .68, long! * (.5 + RND * .7), lv + 1
        IF RND < .25 THEN AddTip x2!, y2!, a! + (RND - .5) * .5, w! * .55, long! * .8, lv + 1
      END IF
      IF lv > 4 THEN Blossom x2!, y2!, 2 + INT(RND * 3), 10
    CASE 6
      IF lv < 25 THEN         ' The trunk, with a twig on each side
        AddTip x2!, y2!, a! + (RND - .5) * .1, w! * .92, 13.5, lv + 1
        long! = (26 - lv) * 6
        AddTip x2!, y2!, a! - 1.15 - RND * .2, 1.5 + w! / 12, long! * (.8 + RND * .3), 50
        AddTip x2!, y2!, a! + 1.15 + RND * .2, 1.5 + w! / 12, long! * (.8 + RND * .3), 50
      END IF
    CASE 7
      SELECT CASE lv
        CASE 0
          AddTip x2!, y2!, a!, 4, 80, 1
          AddTip x2!, y2!, a! - .7, 2.5, 95 + RND * 30, 2
          AddTip x2!, y2!, a! + .8, 2.5, 80 + RND * 30, 2
        CASE 1
          AddTip x2!, y2!, a!, 3, 70, 3
          AddTip x2!, y2!, a! - .75, 2, 60 + RND * 40, 2
          AddTip x2!, y2!, a! + .65, 2, 70 + RND * 40, 2
        CASE 2, 3             ' An umbrella of thin rays
          long! = 34: IF lv = 3 THEN long! = 62
          FOR n = -8 TO 8
            AddTip x2!, y2!, a! + n * .14, 1, long! * (1 - ABS(n) * .035) * (.9 + RND * .1), 4
          NEXT
        CASE 4                ' And each ray ends in a small one
          FOR n = -4 TO 4
            AddTip x2!, y2!, a! + n * .3, 1, 7 + RND * 3, 5
          NEXT
        CASE 5
          Blossom x2!, y2!, 1, 3
      END SELECT
  END SELECT
END SUB

SUB AddTip (x!, y!, a!, w!, long!, lv)
  IF tips >= MOSTTIPS THEN EXIT SUB
  tips = tips + 1
  tx!(tips) = x!: ty!(tips) = y!: ta!(tips) = a!
  tw!(tips) = w!: togo!(tips) = long!: level(tips) = lv
END SUB

' A few round spots in the three colours of blossoms or leaves
SUB Blossom (x!, y!, n, far)
  FOR i = 1 TO n
    bx = x! + (RND - .5) * far * 2
    by = y! + (RND - .5) * far * 2
    c = 12 + INT(RND * 3)
    LINE (bx - 1, by - 1)-(bx + 1, by + 1), c, BF
    IF far > 5 THEN
      LINE (bx - 2, by)-(bx + 2, by), c
      LINE (bx, by - 2)-(bx, by + 2), c
    END IF
  NEXT
END SUB

' The rules are in the DATA: each moves, turns and shrinks a point. Every dot
' that is hit once more gets a stronger colour.
SUB ChaosGame
  DIM a!(4), b!(4), c!(4), d!(4), e!(4), f!(4), chance!(4)
  SELECT CASE kind
    CASE 1: RESTORE FernRules
    CASE 3: RESTORE LeafRules
    CASE 5: RESTORE SwordRules
  END SELECT
  sum! = 0
  FOR i = 1 TO 4
    READ a!(i), b!(i), c!(i), d!(i), e!(i), f!(i), p!
    sum! = sum! + p!: chance!(i) = sum!
  NEXT
  ' No two plants are the same
  SELECT CASE kind
    CASE 1
      bow! = .015 + RND * .045
      IF RND < .5 THEN bow! = -bow!
      b!(2) = bow!: c!(2) = -bow!
      d!(2) = .835 + RND * .02
    CASE 3
      a!(1) = .1 + RND * .08: b!(2) = .46 + RND * .1: c!(3) = .42 + RND * .1
    CASE 5
      b!(2) = (RND - .5) * .03: c!(2) = -b!(2)
      b!(3) = -.16 - RND * .08: b!(4) = .16 + RND * .08
  END SELECT

  ' Play a little without drawing, to see how large it gets
  x! = 0: y! = 0
  x1! = 99: x2! = -99: y1! = 99: y2! = -99
  FOR n = 1 TO 1500
    r! = RND: i = 1
    DO WHILE r! > chance!(i) AND i < 4: i = i + 1: LOOP
    z! = a!(i) * x! + b!(i) * y! + e!(i)
    y! = c!(i) * x! + d!(i) * y! + f!(i)
    x! = z!
    IF n > 20 THEN
      IF x! < x1! THEN x1! = x!
      IF x! > x2! THEN x2! = x!
      IF y! < y1! THEN y1! = y!
      IF y! > y2! THEN y2! = y!
    END IF
  NEXT
  size! = 372 / (y2! - y1!)
  IF size! * (x2! - x1!) > 520 THEN size! = 520 / (x2! - x1!)
  midx! = 320 - size! * (x1! + x2!) / 2
  midy! = 230 + size! * (y1! + y2!) / 2

  FOR n& = 1 TO DOTS
    r! = RND: i = 2
    IF r! > chance!(2) THEN
      i = 3: IF r! > chance!(3) THEN i = 4
    ELSEIF r! < chance!(1) THEN
      i = 1
    END IF
    z! = a!(i) * x! + b!(i) * y! + e!(i)
    y! = c!(i) * x! + d!(i) * y! + f!(i)
    x! = z!
    px = midx! + x! * size!: py = midy! - y! * size!
    c = POINT(px, py)
    IF c < 8 THEN PSET (px, py), c + 1
    IF n& MOD 500 = 0 THEN
      GetKey
      IF k$ <> "" THEN EXIT SUB
    END IF
  NEXT
END SUB

FernRules:
DATA 0, 0, 0, .16, 0, 0, .01
DATA .85, .04, -.04, .85, 0, 1.6, .85
DATA .2, -.26, .23, .22, 0, 1.6, .07
DATA -.15, .28, .26, .24, 0, .44, .07
LeafRules:
DATA .14, .01, 0, .51, -.08, -1.31, .1
DATA .43, .52, -.45, .5, 1.49, -.75, .35
DATA .45, -.49, .47, .47, -1.62, -.74, .35
DATA .49, 0, 0, .51, .02, 1.62, .2
SwordRules:
DATA 0, 0, 0, .25, 0, -.4, .02
DATA .95, .005, -.005, .93, -.002, .5, .84
DATA .035, -.2, .16, .04, -.09, .02, .07
DATA -.04, .2, .16, .04, .083, .12, .07

' Looks for a key. Day and night change at once, and nothing else has to stop.
SUB GetKey
  k$ = INKEY$
  IF PEN(0) THEN              ' A tap: on the words at the top, or for the next plant
    k$ = " "
    IF PEN(1) < 200 AND PEN(2) >= 30 AND PEN(2) < 72 THEN k$ = CHR$(13)
    IF PEN(1) > 440 AND PEN(2) < 60 THEN k$ = CHR$(0) + "H"
  END IF
  IF k$ = CHR$(0) + "H" OR k$ = CHR$(0) + "P" THEN
    night = 1 - night
    SetColors
    k$ = ""
  END IF
  IF k$ <> "" AND k$ <> " " AND k$ <> CHR$(13) AND k$ <> CHR$(27) THEN k$ = ""
END SUB

' An empty page with a frame, and what is on it
SUB NewPage
  CLS
  SetColors
  LINE (8, 8)-(631, 471), 15, B
  LINE (12, 12)-(627, 467), 15, B
  RESTORE Names
  FOR i = 1 TO kind: READ name1$, how$: NEXT
  COLOR 15
  Center 28, "Plate" + STR$(page) + ".  " + name1$
  COLOR 10
  Center 29, how$
  IF page > 2 THEN EXIT SUB   ' By now you know the keys
  LOCATE 2, 4: PRINT "Space: next plant";
  LOCATE 3, 4: PRINT "Enter: another one";
  LOCATE 2, 59: PRINT "Up: day or night";
  LOCATE 3, 59: PRINT "Esc: close";
END SUB

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

Names:
DATA "FERN", "The chaos game with 4 rules"
DATA "CHERRY TREE", "Each branch splits in two or three, 8 times"
DATA "MAPLE LEAF", "The chaos game with 4 rules"
DATA "OAK IN AUTUMN", "Crooked branches, 8 times over"
DATA "SWORD FERN", "The chaos game with 4 rules"
DATA "FIR", "One trunk, and a twig to each side"
DATA "DILL", "An umbrella of umbrellas"

' 0 is the paper, 1 to 8 the leaves from thin to thick, 9 to 11 the wood,
' 12 to 14 the blossoms and 15 the ink.
SUB SetColors
  IF night THEN
    Dye 0, 2, 4, 12: Dye 15, 52, 54, 60
    Dye 9, 46, 38, 34: Dye 10, 30, 25, 28: Dye 11, 18, 16, 24
  ELSE
    Dye 0, 60, 58, 50: Dye 15, 22, 14, 10
    Dye 9, 42, 30, 20: Dye 10, 30, 20, 13: Dye 11, 20, 13, 9
  END IF
  FOR i = 1 TO 8
    p! = i / 8
    SELECT CASE kind
      CASE 3                  ' Red and gold
        IF night THEN
          Dye i, 20 + 43 * p!, 6 + 44 * p! * p!, 6
        ELSE
          Dye i, 60 - 14 * p!, 46 - 40 * p!, 22 - 16 * p!
        END IF
      CASE ELSE
        IF night THEN
          Dye i, 4 + 44 * p! * p!, 18 + 45 * p!, 14 + 18 * p!
        ELSE
          Dye i, 46 - 42 * p!, 54 - 34 * p!, 30 - 22 * p!
        END IF
    END SELECT
  NEXT
  SELECT CASE kind
    CASE 2: Dye 12, 63, 44, 50: Dye 13, 60, 32, 42: Dye 14, 63, 54, 57
    CASE 4: Dye 12, 58, 32, 6: Dye 13, 50, 14, 6: Dye 14, 62, 48, 12
    CASE 7: Dye 12, 58, 50, 6: Dye 13, 48, 46, 8: Dye 14, 62, 56, 20
  END SELECT
END SUB

SUB Dye (n, r, g, b)
  PALETTE n, 65536 * b + 256& * g + r
END SUB

' Waits for a key. Meanwhile petals or leaves fall from a tree.
SUB Wind
  DIM fx!(24), fy!(24), under(24, 5), falls(24)
  start# = TIMER
  DO
    t# = TIMER
    IF kind = 2 OR kind = 4 THEN
      FOR i = 24 TO 1 STEP -1
        IF falls(i) THEN
          FOR j = 0 TO 5: PSET (fx!(i) + j MOD 3, fy!(i) + j \ 3), under(i, j): NEXT
        END IF
      NEXT
      FOR i = 1 TO 24
        IF falls(i) THEN
          fy!(i) = fy!(i) + 1.1 + (i MOD 4) * .25
          fx!(i) = fx!(i) + SIN(t# * 2 + i) * 1.2
          IF fy!(i) > GROUND + 4 + i MOD 5 * 3 THEN
            FOR j = 0 TO 5: PSET (fx!(i) + j MOD 3, fy!(i) + j \ 3), falls(i): NEXT
            falls(i) = 0
          END IF
        ELSEIF RND < .01 THEN             ' It has to start from a blossom
          fx!(i) = 120 + RND * 400: fy!(i) = 60 + RND * 280
          c = POINT(fx!(i), fy!(i))
          IF c >= 12 AND c <= 14 THEN falls(i) = c
        END IF
      NEXT
      FOR i = 1 TO 24
        IF falls(i) THEN
          FOR j = 0 TO 5
            under(i, j) = POINT(fx!(i) + j MOD 3, fy!(i) + j \ 3)
          NEXT
          FOR j = 0 TO 5: PSET (fx!(i) + j MOD 3, fy!(i) + j \ 3), falls(i): NEXT
        END IF
      NEXT
    END IF
    GetKey
    DO: LOOP WHILE TIMER < t# + .033
  LOOP WHILE k$ = "" AND TIMER < start# + PAGETIME
END SUB

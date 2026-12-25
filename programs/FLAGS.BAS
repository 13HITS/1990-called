' Title: Flags of the World
' Kind: Learning
' About: Whose flag is this? Sixty flags to look at and to guess.
' Keys: Arrows and Enter choose, or 1 to 4. Esc goes back.
' Touch: Tap the name or the flag that is right. In the album, tap at the right or the left to turn the page.
DEFINT A-Z
CONST QUESTIONS = 12          ' At most 12, so that the last page has room for all of them
CONST PASS = 8                ' So many right ones win
CONST MOST = 80               ' Room for so many flags
CONST HIDDEN = 1              ' A colour that looks like the background
CONST INKS$ = "..KSRDGWVBU.O.YL"      ' The flags' colours by their letters: K is colour 2, and so on

DIM SHARED land$(MOST), level(MOST), wide!(MOST), high!(MOST), first(MOST + 1)
DIM SHARED shape$(400), tint$(400), p!(400, 7)   ' The shapes, their colours and their numbers
DIM SHARED flags              ' How many there are
DIM SHARED minX, maxX, minY, maxY               ' The flag that is being drawn, so that no shape sticks out
DIM SHARED was(QUESTIONS), pick(QUESTIONS)

ReadFlags
RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
DO
  choice = Menu(choice)
  SELECT CASE choice
    CASE 1
      done = Quiz(good)
      IF done > 0 THEN Result done, good
    CASE 2: Album
  END SELECT
LOOP UNTIL choice = 0
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 26: PRINT "Goodbye from all the countries!"
END

' A flag: name, level (1 = well known, 3 = hard), width, height, and then its shapes, which end with a point.
'   ROWS,RWB     equal stripes from the top, here red, white and blue      COLS,RWB     the same from the left
'   BOX,R,x1,y1,x2,y2      DISC,R,x,y,radius      TRI,R, three corners      STAR,R,x,y,radius,turn in degrees
'   GRID,R,x,y,radius, step across, step down, columns, rows: many stars
' Colours: K black, W white, R red, D dark red, B dark blue, S blue, L light blue, G green, V bright green, Y yellow, O orange.
' Put your own country here, or invent one.
DATA France,1,3,2, COLS,BWR, .
DATA Italy,1,3,2, COLS,VWR, .
DATA Germany,1,5,3, ROWS,KRY, .
DATA Japan,1,30,20, ROWS,W, DISC,R,15,10,6, .
DATA the United Kingdom,1,60,30, ROWS,B, TRI,W,0,3.35,0,-3.35,60,26.65, TRI,W,0,3.35,60,33.35,60,26.65
DATA TRI,W,0,33.35,0,26.65,60,-3.35, TRI,W,0,33.35,60,3.35,60,-3.35
DATA TRI,R,0,0,0,2.24,30,17.24, TRI,R,0,0,30,15,30,17.24, TRI,R,60,30,60,27.76,30,12.76, TRI,R,60,30,30,15,30,12.76
DATA TRI,R,0,30,0,32.24,30,17.24, TRI,R,0,30,30,15,30,17.24, TRI,R,60,0,60,-2.24,30,12.76, TRI,R,60,0,30,15,30,12.76
DATA BOX,W,25,0,35,30, BOX,W,0,10,60,20, BOX,R,27,0,33,30, BOX,R,0,12,60,18, .
DATA the United States,1,247,130, ROWS,RWRWRWRWRWRWR, BOX,B,0,0,98.8,70
DATA GRID,W,8.2,7,4,16.4,14,6,5, GRID,W,16.4,14,4,16.4,14,5,4, .
DATA China,1,30,20, ROWS,R, STAR,Y,5,5,3,0, STAR,Y,10,2,1,23, STAR,Y,12,4,1,46, STAR,Y,12,7,1,70, STAR,Y,10,9,1,21, .
DATA Sweden,1,16,10, ROWS,S, BOX,Y,5,0,7,10, BOX,Y,0,4,16,6, .
DATA Switzerland,1,32,32, ROWS,R, BOX,W,13,6,19,26, BOX,W,6,13,26,19, .
DATA Greece,1,27,18, ROWS,SWSWSWSWS, BOX,S,0,0,10,10, BOX,W,4,0,6,10, BOX,W,0,4,10,6, .
DATA Denmark,1,37,28, ROWS,R, BOX,W,12,0,16,28, BOX,W,0,12,37,16, .
DATA the Netherlands,1,3,2, ROWS,RWB, .
DATA Russia,1,3,2, ROWS,WBR, .
DATA Ukraine,1,3,2, ROWS,SY, .
DATA Turkey,1,90,60, ROWS,R, DISC,W,30,30,15, DISC,R,33.75,30,12, STAR,W,49.25,30,7.5,54, .
DATA Belgium,2,15,13, COLS,KYR, .
DATA Ireland,2,6,3, COLS,VWO, .
DATA Austria,2,3,2, ROWS,RWR, .
DATA Poland,2,8,5, ROWS,WR, .
DATA Finland,2,18,11, ROWS,W, BOX,B,5,0,8,11, BOX,B,0,4,18,7, .
DATA Norway,2,22,16, ROWS,R, BOX,W,6,0,10,16, BOX,W,0,6,22,10, BOX,B,7,0,9,16, BOX,B,0,7,22,9, .
DATA the Czech Republic,2,6,4, ROWS,WR, TRI,B,0,0,0,4,3,2, .
DATA Iceland,2,25,18, ROWS,S, BOX,W,7,0,11,18, BOX,W,0,7,25,11, BOX,R,8,0,10,18, BOX,R,0,8,25,10, .
DATA Vietnam,2,30,20, ROWS,R, STAR,Y,15,10,6,0, .
DATA Indonesia,2,3,2, ROWS,RW, .
DATA Thailand,2,9,6, ROWS,RWBBWR, .
DATA Bangladesh,2,20,12, ROWS,G, DISC,R,9,6,4, .
DATA Nigeria,2,6,3, COLS,GWG, .
DATA Cuba,2,30,15, ROWS,BWBWB, TRI,R,0,0,0,15,13,7.5, STAR,W,4.33,7.5,2.5,0, .
DATA Chile,2,6,4, ROWS,WR, BOX,B,0,0,2,2, STAR,W,1,1,.5,0, .
DATA Peru,2,3,2, COLS,RWR, .
DATA Colombia,2,3,2, ROWS,YYBR, .
DATA Hungary,2,6,3, ROWS,RWG, .
DATA Romania,2,3,2, COLS,BYR, .
DATA Ghana,2,9,6, ROWS,RYG, STAR,K,4.5,3.1,1.1,0, .
DATA Panama,3,6,4, ROWS,W, BOX,R,3,0,6,2, BOX,B,0,2,3,4, STAR,B,1.5,1,.5,0, STAR,R,4.5,3,.5,0, .
DATA Costa Rica,3,10,6, ROWS,BWRRWB, .
DATA Suriname,3,15,10, ROWS,GGWRRRRWGG, STAR,Y,7.5,5,2,0, .
DATA Bulgaria,3,5,3, ROWS,WVR, .
DATA Estonia,3,11,7, ROWS,SKW, .
DATA Latvia,3,10,5, ROWS,DDWDD, .
DATA Lithuania,3,5,3, ROWS,YGR, .
DATA Armenia,3,6,3, ROWS,RBO, .
DATA Laos,3,30,20, ROWS,RBBR, DISC,W,15,10,4, .
DATA Kuwait,3,12,6, ROWS,GWR, TRI,K,0,0,3,2,0,2, BOX,K,0,2,3,4, TRI,K,0,4,3,4,0,6, .
DATA the United Arab Emirates,3,12,6, ROWS,GWK, BOX,R,0,0,3,6, .
DATA Mali,3,3,2, COLS,VYR, .
DATA Guinea,3,3,2, COLS,RYV, .
DATA Ivory Coast,3,3,2, COLS,OWV, .
DATA Gabon,3,4,3, ROWS,VYS, .
DATA Sierra Leone,3,3,2, ROWS,VWS, .
DATA Mauritius,3,3,2, ROWS,RBYV, .
DATA Botswana,3,36,24, ROWS,LLLLLLLLLWKKKKWLLLLLLLLL, .
DATA Cameroon,3,9,6, COLS,GRY, STAR,Y,4.5,3,1,0, .
DATA Senegal,3,9,6, COLS,VYR, STAR,V,4.5,3,1,0, .
DATA Somalia,3,27,18, ROWS,L, STAR,W,13.5,9,5,0, .
DATA Burkina Faso,3,9,6, ROWS,RV, STAR,Y,4.5,3,1.1,0, .
DATA Madagascar,3,3,2, ROWS,RG, BOX,W,0,0,1,2, .
DATA Benin,3,15,10, ROWS,YR, BOX,G,0,0,6,10, .
DATA Sudan,3,6,3, ROWS,RWK, TRI,G,0,0,0,3,2,1.5, .
DATA .

SUB Album
  ' All the flags, twelve on a page.
  pages = (flags + 11) \ 12
  page = 1
  DO
    CLS
    TextAt 16, 6, "Page" + STR$(page) + " of" + STR$(pages), 1, 14
    Middle 456, "Left and Right turn the pages, Esc goes back", 1, 13
    k$ = ""
    FOR i = 0 TO 11
      f = (page - 1) * 12 + i + 1
      IF f <= flags AND k$ = "" THEN
        Small i, f, 7
        k$ = TurnKey$                        ' A key turns the page at once
      END IF
    NEXT
    DO WHILE k$ = "": k$ = TurnKey$: LOOP
    SELECT CASE k$
      CASE CHR$(0) + "K", CHR$(0) + "H": page = (page + pages - 2) MOD pages + 1
      CASE CHR$(0) + "M", CHR$(0) + "P", " ", CHR$(13): page = page MOD pages + 1
    END SELECT
  LOOP UNTIL k$ = CHR$(27)
END SUB

SUB Colours
  Ink 0, 9, 11, 16: Ink HIDDEN, 9, 11, 16    ' The background
  Ink 2, 0, 0, 0: Ink 3, 0, 24, 43           ' Black, blue
  Ink 4, 52, 4, 10: Ink 5, 40, 5, 13         ' Red, dark red
  Ink 6, 0, 28, 17: Ink 8, 3, 40, 18         ' Green, bright green
  Ink 9, 0, 9, 36: Ink 12, 62, 34, 4         ' Dark blue, orange
  Ink 14, 63, 52, 5: Ink 15, 22, 42, 55      ' Yellow, light blue
  Ink 7, 63, 63, 63: Ink 11, 40, 44, 50      ' White, grey
  Ink 10, 20, 24, 32: Ink 13, 30, 56, 60     ' Dark grey, and the colour of hints
END SUB

SUB Disc (x!, y!, r!, c)
  FOR yy = CINT(y! - r!) TO CINT(y! + r!)
    d! = r! * r! - (yy + .5 - y!) ^ 2
    IF d! > 0 THEN Stripe x! - SQR(d!), x! + SQR(d!), yy, c
  NEXT
END SUB

SUB DrawFlag (f, cx, cy, mostX, mostY)
  ' Draws flag f as big as it fits around the middle cx, cy.
  s! = mostX / wide!(f)
  IF mostY / high!(f) < s! THEN s! = mostY / high!(f)
  x! = cx - wide!(f) * s! / 2: y! = cy - high!(f) * s! / 2
  minX = CINT(x!): maxX = CINT(x! + wide!(f) * s!) - 1
  minY = CINT(y!): maxY = CINT(y! + high!(f) * s!) - 1
  FOR i = first(f) TO first(f + 1) - 1
    c = INSTR(INKS$, LEFT$(tint$(i), 1)) - 1
    SELECT CASE shape$(i)
      CASE "ROWS", "COLS"
        n = LEN(tint$(i))
        FOR j = 1 TO n
          c = INSTR(INKS$, MID$(tint$(i), j, 1)) - 1
          IF shape$(i) = "ROWS" THEN
            LINE (minX, CINT(y! + high!(f) * s! * (j - 1) / n))-(maxX, CINT(y! + high!(f) * s! * j / n) - 1), c, BF
          ELSE
            LINE (CINT(x! + wide!(f) * s! * (j - 1) / n), minY)-(CINT(x! + wide!(f) * s! * j / n) - 1, maxY), c, BF
          END IF
        NEXT
      CASE "BOX"
        LINE (CINT(x! + p!(i, 0) * s!), CINT(y! + p!(i, 1) * s!))-(CINT(x! + p!(i, 2) * s!) - 1, CINT(y! + p!(i, 3) * s!) - 1), c, BF
      CASE "DISC"
        Disc x! + p!(i, 0) * s!, y! + p!(i, 1) * s!, p!(i, 2) * s!, c
      CASE "TRI"
        Tri x! + p!(i, 0) * s!, y! + p!(i, 1) * s!, x! + p!(i, 2) * s!, y! + p!(i, 3) * s!, x! + p!(i, 4) * s!, y! + p!(i, 5) * s!, c
      CASE "STAR"
        Star x! + p!(i, 0) * s!, y! + p!(i, 1) * s!, p!(i, 2) * s!, p!(i, 3), c
      CASE "GRID"
        FOR j = 0 TO p!(i, 5) - 1
          FOR k = 0 TO p!(i, 6) - 1
            Star x! + (p!(i, 0) + j * p!(i, 3)) * s!, y! + (p!(i, 1) + k * p!(i, 4)) * s!, p!(i, 2) * s!, 0, c
          NEXT
        NEXT
    END SELECT
  NEXT
END SUB

FUNCTION Drawn (n)
  ' A flag that hasn't been asked yet, of the right level if there is one left.
  SHARED hard
  FOR try = 1 TO 1000
    f = 1 + INT(RND * flags)
    fresh = (level(f) = hard OR try > 400)
    FOR i = 1 TO n - 1: IF was(i) = f THEN fresh = 0
    NEXT
    IF fresh THEN EXIT FOR
  NEXT
  Drawn = f
END FUNCTION

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

FUNCTION Menu (choice)
  now = choice
  IF now = 0 THEN now = 1
  CLS
  f = INT(RND * flags)
  FOR i = 0 TO 11                            ' Twelve flags from all over the list
    DrawFlag 1 + (f + i * 17) MOD flags, 54 + (i MOD 6) * 106, 70 + (i \ 6) * 320, 90, 60
  NEXT
  Middle 132, "FLAGS OF THE WORLD", 4, 14
  Middle 206, "How many do you know?", 1, 11
  Middle 456, "Up, Down and Enter choose, Esc ends", 1, 13
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO
    FOR i = 1 TO 2
      y = 196 + i * 48
      LINE (180, y - 5)-(459, y + 36), 0, BF
      IF i = now THEN LINE (180, y - 5)-(459, y + 36), 14, B
      Middle y, RTRIM$(MID$("Whose flag?   Look at flags ", i * 14 - 13, 14)), 2, 11 + 4 * (i = now)
    NEXT
    DO
      k$ = INKEY$
      IF PEN(0) THEN                         ' A tap on a line chooses it, and one on a flag shows them all
        now = 2: k$ = CHR$(13)
        IF PEN(2) > 120 AND PEN(2) < 284 THEN now = 1
      END IF
    LOOP WHILE k$ = ""
    SELECT CASE k$
      CASE CHR$(0) + "H", CHR$(0) + "P": now = 3 - now
      CASE CHR$(27): now = 0
    END SELECT
  LOOP UNTIL now = 0 OR k$ = CHR$(13) OR k$ = " "
  Menu = now
END FUNCTION

SUB Middle (y, t$, size, c)
  TextAt 320 - LEN(t$) * 4 * size, y, t$, size, c
END SUB

FUNCTION Plain$ (f)
  ' The name without "the", for a list.
  IF LEFT$(land$(f), 4) = "the " THEN Plain$ = MID$(land$(f), 5) ELSE Plain$ = land$(f)
END FUNCTION

FUNCTION Quiz (good)
  ' Gives how many questions were answered, and in good how many were right.
  SHARED hard
  DIM choice(4)
  good = 0: row = 0
  hard = 1                                   ' The level goes up after two right answers
  FOR n = 1 TO QUESTIONS
    f = Drawn(n)
    was(n) = f
    choice(1) = f
    FOR i = 2 TO 4
      DO
        c = 1 + INT(RND * flags)
        twice = (level(c) > hard)            ' No harder names than the level has
        FOR j = 1 TO i - 1: IF choice(j) = c THEN twice = -1
        NEXT
      LOOP WHILE twice
      choice(i) = c
    NEXT
    FOR i = 4 TO 2 STEP -1: SWAP choice(i), choice(1 + INT(RND * i)): NEXT

    CLS
    TextAt 16, 6, "Flag" + STR$(n) + " of" + STR$(QUESTIONS), 1, 14
    TextAt 264, 6, "Level" + STR$(hard), 1, 11
    TextAt 544, 6, STR$(good) + " right", 1, 14
    byName = (n MOD 3 = 0)                   ' Every third question shows four flags
    IF byName THEN
      Middle 60, "Which is the flag of", 1, 11
      Middle 90, land$(f) + "?", 3, 7
      FOR i = 1 TO 4: DrawFlag choice(i), i * 156 - 70, 230, 136, 100: NEXT
    ELSE
      DrawFlag f, 320, 132, 330, 200
      LINE (minX - 6, 30)-(minX - 3, 238), 11, BF         ' The pole
      LINE (minX - 7, 26)-(minX - 2, 31), 14, BF
    END IF
    Middle 456, "Arrows and Enter, or 1 to 4. Esc ends.", 1, 13
    DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
    now = 1
    DO
      FOR i = 1 TO 4
        IF i = now THEN c = 14 ELSE c = 10
        ShowChoice byName, i, choice(i), c
      NEXT
      DO
        k$ = INKEY$
        IF PEN(0) THEN                       ' A tap on an answer is like its number
          IF byName THEN i = (PEN(1) - 8) \ 156 + 1 ELSE i = (PEN(2) - 204) \ 43
          IF PEN(2) > 150 AND i >= 1 AND i <= 4 THEN k$ = CHR$(48 + i)
        END IF
      LOOP WHILE k$ = ""
      SELECT CASE k$
        CASE CHR$(0) + "H", CHR$(0) + "K": now = (now + 2) MOD 4 + 1
        CASE CHR$(0) + "P", CHR$(0) + "M": now = now MOD 4 + 1
        CASE "1", "2", "3", "4": now = VAL(k$): k$ = CHR$(13)
        CASE CHR$(27): Quiz = n - 1: EXIT FUNCTION
      END SELECT
    LOOP UNTIL k$ = CHR$(13) OR k$ = " "

    pick(n) = choice(now)
    FOR i = 1 TO 4
      IF choice(i) = f THEN
        ShowChoice byName, i, choice(i), 8
      ELSEIF i = now THEN
        ShowChoice byName, i, choice(i), 4
      ELSE
        ShowChoice byName, i, choice(i), 10
      END IF
    NEXT
    IF byName THEN                           ' Now the names of all four
      LINE (0, 296)-(639, 312), 0, BF
      FOR i = 1 TO 4: TextAt i * 156 - 70 - LEN(Plain$(choice(i))) * 4, 296, Plain$(choice(i)), 1, 7: NEXT
    END IF
    LINE (0, 456)-(639, 472), 0, BF
    IF pick(n) = f THEN
      good = good + 1: row = row + 1
      IF row MOD 2 = 0 AND hard < 3 THEN hard = hard + 1
      SOUND 660, 1: SOUND 880, 2
      Middle 430, "Right, the flag of " + land$(f) + ".", 1, 13
    ELSE
      row = 0
      IF hard > 1 THEN hard = hard - 1
      SOUND 150, 4
      IF byName THEN t$ = "You chose the flag of " + land$(pick(n)) + "." ELSE t$ = "No, this is the flag of " + land$(f) + "."
      Middle 430, t$, 1, 12
      IF NOT byName THEN                     ' And this is what the other one looks like
        LINE (520, 250)-(639, 350), 0, BF
        DrawFlag pick(n), 580, 286, 100, 60
        t$ = Plain$(pick(n))
        IF LEN(t$) <= 14 THEN TextAt 580 - LEN(t$) * 4, 324, t$, 1, 11
      END IF
    END IF
    Middle 456, "Press Enter", 1, 14
    IF WaitEnter THEN Quiz = n: EXIT FUNCTION
  NEXT
  Quiz = QUESTIONS
END FUNCTION

SUB ReadFlags
  s = 1
  DO
    READ t$
    IF t$ = "." THEN EXIT DO
    flags = flags + 1
    land$(flags) = t$
    READ level(flags), wide!(flags), high!(flags)
    first(flags) = s
    DO
      READ t$
      IF t$ = "." THEN EXIT DO
      shape$(s) = t$
      READ tint$(s)
      SELECT CASE t$
        CASE "BOX", "STAR": n = 4
        CASE "DISC": n = 3
        CASE "TRI": n = 6
        CASE "GRID": n = 7
        CASE ELSE: n = 0
      END SELECT
      FOR i = 0 TO n - 1: READ p!(s, i): NEXT
      s = s + 1
    LOOP
  LOOP
  first(flags + 1) = s
END SUB

SUB Result (done, good)
  CLS
  IF good = QUESTIONS THEN
    t$ = "EVERY FLAG RIGHT!"
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSEIF good >= PASS THEN
    t$ = "YOU KNOW YOUR FLAGS!"
    PLAY "MB T180 O3 L8 G > C E L4 G"
  ELSEIF done = QUESTIONS THEN
    t$ = "TRY AGAIN SOON"
    PLAY "MB T140 O3 L8 G E L4 C"
  ELSE
    t$ = "UNTIL NEXT TIME"
  END IF
  TextAt 16, 4, t$ + " " + STR$(good) + " of" + STR$(done), 2, 14
  FOR i = 1 TO done
    IF pick(i) = was(i) THEN Small i - 1, was(i), 7 ELSE Small i - 1, was(i), 12
  NEXT
  Middle 456, "White names were right, orange ones are for next time. Press Enter.", 1, 13
  x = WaitEnter
END SUB

SUB ShowChoice (byName, i, f, c)
  ' One of the four answers, with a frame in colour c: a name, or a frame around a flag.
  IF byName THEN
    LINE (i * 156 - 144, 172)-(i * 156 + 4, 288), c, B
    LINE (i * 156 - 143, 173)-(i * 156 + 3, 287), c, B
    TextAt i * 156 - 74, 296, CHR$(48 + i), 1, 11
  ELSE
    y = 206 + i * 43
    LINE (130, y)-(509, y + 38), 0, BF
    LINE (130, y)-(509, y + 38), c, B
    IF c = 8 OR c = 4 THEN LINE (131, y + 1)-(508, y + 37), c, B
    IF c = 10 THEN t = 11 ELSE t = 7
    TextAt 142, y + 4, CHR$(48 + i) + " " + Plain$(f), 2, t
  END IF
END SUB

SUB Small (place, f, c)
  ' A flag on a page of twelve, with its name.
  x = 82 + (place MOD 4) * 158
  y = 44 + (place \ 4) * 140
  DrawFlag f, x, y + 48, 136, 92
  t$ = Plain$(f)
  TextAt x - LEN(t$) * 4, y + 100, t$, 1, c
END SUB

SUB Star (x!, y!, r!, turn!, c)
  ' Ten thin triangles from the middle make a star with five points.
  a! = (turn! - 90) * .0174533
  ax! = x! + r! * COS(a!): ay! = y! + r! * SIN(a!)
  FOR j = 1 TO 10
    a! = a! + .628318
    IF j MOD 2 = 1 THEN q! = r! * .382 ELSE q! = r!
    bx! = x! + q! * COS(a!): by! = y! + q! * SIN(a!)
    Tri x!, y!, ax!, ay!, bx!, by!, c
    ax! = bx!: ay! = by!
  NEXT
END SUB

SUB Stripe (x1!, x2!, y, c)
  ' One line of a shape, cut off at the edge of the flag.
  a = CINT(x1!): b = CINT(x2!) - 1
  IF a < minX THEN a = minX
  IF b > maxX THEN b = maxX
  IF a <= b AND y >= minY AND y <= maxY THEN LINE (a, y)-(b, y), c
END SUB

SUB TextAt (x, y, t$, size, c)
  ' Writes at any place in any size: each letter is printed in the hidden colour in the corner, and its dots are copied.
  FOR i = 1 TO LEN(t$)
    COLOR HIDDEN: LOCATE 30, 1: PRINT MID$(t$, i, 1);
    xs = x + (i - 1) * 8 * size
    FOR dy = 0 TO 15
      from = -1
      FOR dx = 0 TO 8
        IF dx < 8 THEN dot = (POINT(dx, 464 + dy) = HIDDEN) ELSE dot = 0
        IF dot THEN
          IF from < 0 THEN from = dx
        ELSEIF from >= 0 THEN
          LINE (xs + from * size, y + dy * size)-(xs + dx * size - 1, y + dy * size + size - 1), c, BF
          from = -1
        END IF
      NEXT
    NEXT
  NEXT
END SUB

SUB Tri (x1!, y1!, x2!, y2!, x3!, y3!, c)
  ' Fills a triangle line by line: at each height it looks where the three sides are.
  top! = y1!: low! = y1!
  IF y2! < top! THEN top! = y2!
  IF y3! < top! THEN top! = y3!
  IF y2! > low! THEN low! = y2!
  IF y3! > low! THEN low! = y3!
  FOR yy = INT(top!) TO INT(low!)
    h! = yy + .5
    a! = 9999: b! = -9999
    IF (y1! <= h!) <> (y2! <= h!) THEN Widen a!, b!, x1! + (h! - y1!) * (x2! - x1!) / (y2! - y1!)
    IF (y2! <= h!) <> (y3! <= h!) THEN Widen a!, b!, x2! + (h! - y2!) * (x3! - x2!) / (y3! - y2!)
    IF (y3! <= h!) <> (y1! <= h!) THEN Widen a!, b!, x3! + (h! - y3!) * (x1! - x3!) / (y1! - y3!)
    IF a! < b! THEN Stripe a!, b!, yy, c
  NEXT
END SUB

FUNCTION TurnKey$
  ' A key, or a tap: at the left it turns a page back, and elsewhere it turns one on.
  k$ = INKEY$
  IF PEN(0) THEN k$ = CHR$(0) + MID$("KM", 1 - (PEN(1) > 213), 1)
  TurnKey$ = k$
END FUNCTION

FUNCTION WaitEnter
  ' True if Esc was pressed in place of Enter.
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  WaitEnter = (k$ = CHR$(27))
END FUNCTION

SUB Widen (a!, b!, x!)
  IF x! < a! THEN a! = x!
  IF x! > b! THEN b! = x!
END SUB

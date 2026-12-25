' Title: Capital Cities
' Kind: Learning
' About: Fly round the world and name its capitals.
' Keys: Up, Down and Enter choose, or 1 to 4. Left and Right change the kind of question. Esc goes back.
' Touch: Tap where to go, and then your answers. A tap on the line below the places changes the question.
DEFINT A-Z
CONST QUESTIONS = 10          ' How many in one journey. Try 20.
CONST PASS = 7                ' So many right ones make you a real traveller
CONST MOST = 160              ' Room for so many countries
CONST PLACES = 7              ' Six parts of the world, and all of them
CONST HIDDEN = 1              ' A colour that looks like the background

DIM SHARED country$(MOST), city$(MOST), level(MOST)
DIM SHARED place$(PLACES), first(PLACES), last(PLACES)
DIM SHARED was(QUESTIONS), pick(QUESTIONS)      ' What was asked, and what you chose
DIM SHARED spin!              ' How far the globe has turned

ReadCountries
RANDOMIZE TIMER
SCREEN 12
PEN ON                        ' A tap or a click arrives as the touch of a light pen
Colours
place = PLACES
DO
  Choose place, kind
  IF place = 0 THEN EXIT DO
  done = Journey(place, kind, good)
  IF done > 0 THEN Result place, done, good
LOOP
SCREEN 0: WIDTH 80: CLS
LOCATE 12, 32: PRINT "Have a good trip!"
END

' A part of the world, then its countries: name, capital and level (1 = well known, 3 = hard).
' Countries with more than one capital, such as South Africa, aren't here. Add your own as you like.
DATA Europe
DATA France,Paris,1, Germany,Berlin,1, Italy,Rome,1, Spain,Madrid,1, the United Kingdom,London,1, Greece,Athens,1
DATA Russia,Moscow,1, Ireland,Dublin,1, Portugal,Lisbon,1, Austria,Vienna,1, Belgium,Brussels,2
DATA the Netherlands,Amsterdam,1, Sweden,Stockholm,2, Norway,Oslo,2, Denmark,Copenhagen,2, Finland,Helsinki,2
DATA Poland,Warsaw,2, Hungary,Budapest,2, the Czech Republic,Prague,2, Switzerland,Bern,2, Ukraine,Kyiv,2
DATA Iceland,Reykjavik,2, Croatia,Zagreb,3, Serbia,Belgrade,3, Bulgaria,Sofia,3, Romania,Bucharest,3
DATA Slovakia,Bratislava,3, Slovenia,Ljubljana,3, Estonia,Tallinn,3, Latvia,Riga,3, Lithuania,Vilnius,3
DATA Albania,Tirana,3, Malta,Valletta,3, Belarus,Minsk,3, Moldova,Chisinau,3, North Macedonia,Skopje,3
DATA Bosnia and Herzegovina,Sarajevo,3, .
DATA Asia
DATA China,Beijing,1, Japan,Tokyo,1, India,New Delhi,1, Thailand,Bangkok,1, South Korea,Seoul,1, Turkey,Ankara,1
DATA Vietnam,Hanoi,1, Iran,Tehran,1, the Philippines,Manila,2, Iraq,Baghdad,2, Saudi Arabia,Riyadh,2
DATA Pakistan,Islamabad,2, Malaysia,Kuala Lumpur,2, Nepal,Kathmandu,2, North Korea,Pyongyang,2
DATA Afghanistan,Kabul,2, Syria,Damascus,2, Lebanon,Beirut,2, Bangladesh,Dhaka,3, Mongolia,Ulaanbaatar,3
DATA Cambodia,Phnom Penh,3, Laos,Vientiane,3, Myanmar,Naypyidaw,3, Kazakhstan,Astana,3, Uzbekistan,Tashkent,3
DATA Jordan,Amman,3, Oman,Muscat,3, Qatar,Doha,3, Georgia,Tbilisi,3, Armenia,Yerevan,3, Azerbaijan,Baku,3
DATA Bhutan,Thimphu,3, Kyrgyzstan,Bishkek,3, Tajikistan,Dushanbe,3, Turkmenistan,Ashgabat,3
DATA the United Arab Emirates,Abu Dhabi,3, .
DATA Africa
DATA Egypt,Cairo,1, Kenya,Nairobi,1, Morocco,Rabat,1, Ethiopia,Addis Ababa,1, Nigeria,Abuja,1, Ghana,Accra,1
DATA Algeria,Algiers,1, Tunisia,Tunis,1, Senegal,Dakar,2, Uganda,Kampala,2, Zimbabwe,Harare,2, Zambia,Lusaka,2
DATA Libya,Tripoli,2, Sudan,Khartoum,2, Somalia,Mogadishu,2, Madagascar,Antananarivo,2, Angola,Luanda,2
DATA Rwanda,Kigali,2, Namibia,Windhoek,2, Botswana,Gaborone,3, Mozambique,Maputo,3, Tanzania,Dodoma,3
DATA Mali,Bamako,3, Cameroon,Yaounde,3, Niger,Niamey,3, Chad,"N'Djamena",3, Burkina Faso,Ouagadougou,3
DATA Togo,Lome,3, Sierra Leone,Freetown,3, Liberia,Monrovia,3, Guinea,Conakry,3, Gabon,Libreville,3
DATA Malawi,Lilongwe,3, Eritrea,Asmara,3, Mauritania,Nouakchott,3, .
DATA North America
DATA Canada,Ottawa,1, the United States,Washington,1, Mexico,Mexico City,1, Cuba,Havana,1, Jamaica,Kingston,1
DATA Costa Rica,San Jose,2, Haiti,Port-au-Prince,2, the Dominican Republic,Santo Domingo,2, the Bahamas,Nassau,2
DATA Nicaragua,Managua,2, Honduras,Tegucigalpa,3, Belize,Belmopan,3, Barbados,Bridgetown,3
DATA Trinidad and Tobago,Port of Spain,3, Saint Lucia,Castries,3, Dominica,Roseau,3, .
DATA South America
DATA Brazil,Brasilia,1, Argentina,Buenos Aires,1, Peru,Lima,1, Chile,Santiago,1, Colombia,Bogota,1
DATA Venezuela,Caracas,2, Ecuador,Quito,2, Uruguay,Montevideo,2, Paraguay,Asuncion,2, Guyana,Georgetown,3
DATA Suriname,Paramaribo,3, .
DATA Oceania
DATA Australia,Canberra,1, New Zealand,Wellington,1, Fiji,Suva,1, Papua New Guinea,Port Moresby,1, Samoa,Apia,2
DATA Tonga,"Nuku'alofa",2, Vanuatu,Port Vila,2, the Solomon Islands,Honiara,2, Tuvalu,Funafuti,3
DATA Micronesia,Palikir,3, the Marshall Islands,Majuro,3, .

SUB Box (y, t$, edge, c)
  ' One of the four answers.
  LINE (100, y)-(539, y + 38), 5, BF
  LINE (100, y)-(539, y + 38), edge, B
  TextAt 108, y + 4, t$, 2, c
END SUB

SUB Choose (place, kind)
  ' The first page: where to go, and which way round to ask.
  CLS
  Middle 24, "CAPITAL CITIES", 5, 14
  Middle 440, "Up, Down and Enter choose. Left and Right change the question. Esc ends.", 1, 11
  Disc 170, 250, 122, 3
  IF place = 0 THEN place = PLACES
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  k$ = "?"
  DO
    IF k$ <> "" THEN
      FOR i = 1 TO PLACES
        y = 98 + i * 32
        LINE (310, y)-(630, y + 31), 0, BF
        IF i = place THEN c = 14: TextAt 312, y, CHR$(16), 2, 14 ELSE c = 7
        TextAt 336, y, place$(i), 2, c
        n$ = STR$(last(i) - first(i) + 1)
        TextAt 622 - LEN(n$) * 8, y + 10, n$, 1, 8
      NEXT
      LINE (0, 392)-(639, 416), 0, BF
      SELECT CASE kind
        CASE 0: t$ = "You see the country and name its capital"
        CASE 1: t$ = "You see the capital and name its country"
        CASE 2: t$ = "Both kinds of question"
      END SELECT
      Middle 396, CHR$(17) + "  " + t$ + "  " + CHR$(16), 1, 15
    END IF
    TurnGlobe 170, 250, 120
    start# = TIMER: DO: k$ = INKEY$: LOOP UNTIL k$ <> "" OR TIMER > start# + .06 OR TIMER < start#
    IF PEN(0) THEN
      IF PEN(2) > 388 AND PEN(2) < 430 THEN
        k$ = CHR$(0) + MID$("KM", 1 - (PEN(1) > 319), 1)       ' The kind of question, back or on
      ELSEIF PEN(1) > 300 AND PEN(2) >= 130 AND PEN(2) <= 388 THEN
        place = (PEN(2) - 98) \ 32: k$ = CHR$(13)
        IF place > PLACES THEN place = PLACES
      END IF
    END IF
    SELECT CASE k$
      CASE CHR$(0) + "H": place = (place + PLACES - 2) MOD PLACES + 1
      CASE CHR$(0) + "P": place = place MOD PLACES + 1
      CASE CHR$(0) + "K": kind = (kind + 2) MOD 3
      CASE CHR$(0) + "M": kind = (kind + 1) MOD 3
      CASE CHR$(27): place = 0
    END SELECT
  LOOP UNTIL place = 0 OR k$ = CHR$(13) OR k$ = " "
END SUB

SUB Colours
  Ink 0, 2, 7, 18: Ink HIDDEN, 2, 7, 18      ' The night sky
  Ink 3, 6, 24, 46: Ink 9, 20, 40, 60        ' The sea, and the lines on the globe
  Ink 5, 5, 14, 32: Ink 8, 24, 32, 48        ' Boxes, and quiet texts
  Ink 7, 44, 50, 58: Ink 2, 6, 34, 18
  Ink 4, 44, 14, 14
END SUB

SUB Disc (x, y, r, c)
  FOR i = -r TO r
    w = SQR(CLNG(r) * r - CLNG(i) * i)
    LINE (x - w, y + i)-(x + w, y + i), c
  NEXT
END SUB

SUB Ink (n, r, g, b)
  ' Makes colour n of red, green and blue, each from 0 to 63.
  PALETTE n, 65536 * b + 256& * g + r
END SUB

FUNCTION Journey (place, kind, good)
  ' Asks the questions. Gives how many were answered, and in good how many were right.
  DIM choice(4)
  good = 0: row = 0
  hard = 1                                   ' The level goes up after two right answers
  CLS
  TextAt 16, 8, place$(place), 1, 14
  Middle 456, "Up, Down and Enter, or 1 to 4. Esc ends the journey.", 1, 11
  FOR i = 0 TO QUESTIONS
    x = 60 + i * 520 \ QUESTIONS
    IF i < QUESTIONS THEN LINE (x, 60)-(x + 520 \ QUESTIONS, 60), 8, , &HF0F
    IF i > 0 THEN CIRCLE (x, 60), 5, 8
  NEXT
  FOR n = 1 TO QUESTIONS
    LINE (440, 8)-(639, 24), 0, BF
    TextAt 552, 8, "Level" + STR$(hard), 1, 7
    now = NextCountry(place, hard, n)
    was(n) = now
    choice(1) = now
    FOR i = 2 TO 4
      DO                                     ' Wrong answers from the same part of the world
        c = SamePart(now)
        twice = 0
        FOR j = 1 TO i - 1: IF choice(j) = c THEN twice = 1
        NEXT
      LOOP WHILE twice
      choice(i) = c
    NEXT
    FOR i = 4 TO 2 STEP -1: SWAP choice(i), choice(1 + INT(RND * i)): NEXT

    byCity = kind
    IF kind = 2 THEN byCity = INT(RND * 2)
    LINE (0, 84)-(639, 454), 0, BF
    IF byCity THEN
      Middle 104, "Which country has this capital?", 1, 7
      Middle 130, city$(now), 3, 15
    ELSE
      Middle 104, "What is the capital of", 1, 7
      Middle 130, country$(now) + "?", 3, 15
    END IF
    Plane 60 + (n - 1) * 520 \ QUESTIONS, 14
    now2 = 1
    k$ = "?"
    DO
      FOR i = 1 TO 4
        IF byCity THEN t$ = Plain$(choice(i)) ELSE t$ = city$(choice(i))
        IF i = now2 THEN Box 164 + i * 44, STR$(i) + "  " + t$, 14, 15 ELSE Box 164 + i * 44, STR$(i) + "  " + t$, 8, 7
      NEXT
      DO
        k$ = INKEY$
        IF PEN(0) THEN                       ' A tap on an answer is like its number
          i = (PEN(2) - 161) \ 44
          IF i >= 1 AND i <= 4 THEN k$ = CHR$(48 + i)
        END IF
      LOOP WHILE k$ = ""
      SELECT CASE k$
        CASE CHR$(0) + "H": now2 = (now2 + 2) MOD 4 + 1
        CASE CHR$(0) + "P": now2 = now2 MOD 4 + 1
        CASE "1", "2", "3", "4": now2 = VAL(k$): k$ = CHR$(13)
        CASE CHR$(27): Journey = n - 1: EXIT FUNCTION
      END SELECT
    LOOP UNTIL k$ = CHR$(13) OR k$ = " "

    pick(n) = choice(now2)
    FOR i = 1 TO 4
      IF byCity THEN t$ = Plain$(choice(i)) ELSE t$ = city$(choice(i))
      c = 8
      IF i = now2 THEN c = 12
      IF choice(i) = now THEN c = 10
      Box 164 + i * 44, STR$(i) + "  " + t$, c, c
    NEXT
    x = 60 + (n - 1) * 520 \ QUESTIONS
    FOR i = 0 TO 520 \ QUESTIONS STEP 2      ' The plane flies on
      Plane x + i, 14
      start# = TIMER: DO: LOOP UNTIL TIMER > start# + .012 OR TIMER < start#
    NEXT
    IF pick(n) = now THEN
      good = good + 1: row = row + 1
      Disc x + 520 \ QUESTIONS, 60, 5, 10
      SOUND 660, 1: SOUND 880, 2
      Middle 392, "Right! " + city$(now) + " is the capital of " + country$(now) + ".", 1, 10
      IF row MOD 2 = 0 AND hard < 3 THEN hard = hard + 1
    ELSE
      row = 0
      IF hard > 1 THEN hard = hard - 1
      Disc x + 520 \ QUESTIONS, 60, 5, 12
      SOUND 150, 4
      Middle 392, "The capital of " + country$(now) + " is " + city$(now) + ".", 1, 12
      Middle 412, city$(pick(n)) + " is the capital of " + country$(pick(n)) + ".", 1, 7
    END IF
    IF WaitEnter THEN Journey = n: EXIT FUNCTION
  NEXT
  Journey = QUESTIONS
END FUNCTION

SUB Middle (y, t$, size, c)
  TextAt 320 - LEN(t$) * 4 * size, y, t$, size, c
END SUB

FUNCTION NextCountry (place, hard, n)
  ' A country that hasn't been asked yet, of the right level if there is one left.
  FOR try = 1 TO 1000
    c = first(place) + INT(RND * (last(place) - first(place) + 1))
    IF level(c) = hard OR try > 300 THEN
      new = 1
      FOR i = 1 TO n - 1: IF was(i) = c THEN new = 0
      NEXT
      IF new OR try > 900 THEN EXIT FOR
    END IF
  NEXT
  NextCountry = c
END FUNCTION

FUNCTION Plain$ (n)
  ' The country's name with a capital letter, for a list.
  t$ = country$(n)
  IF LEFT$(t$, 4) = "the " THEN t$ = MID$(t$, 5)
  Plain$ = t$
END FUNCTION

SUB Plane (x, c)
  ' The plane over its way at x. It wipes out what it left behind.
  STATIC old
  LINE (old - 14, 34)-(old + 14, 53), 0, BF
  LINE (x - 12, 44)-(x + 10, 47), c, BF
  PSET (x + 11, 45), c: PSET (x + 11, 46), c
  LINE (x - 12, 44)-(x - 13, 37), c: LINE -(x - 10, 37), c: LINE -(x - 7, 44), c
  FOR i = 0 TO 4
    LINE (x - 2 + i, 46)-(x - 8 + i, 53), c
    LINE (x - 2 + i, 45)-(x - 6 + i, 39), c
  NEXT
  old = x
END SUB

SUB ReadCountries
  n = 0
  FOR i = 1 TO PLACES - 1
    READ place$(i)
    first(i) = n + 1
    DO
      READ t$
      IF t$ = "." THEN EXIT DO
      n = n + 1
      country$(n) = t$
      READ city$(n), level(n)
    LOOP
    last(i) = n
  NEXT
  place$(PLACES) = "The whole world"
  first(PLACES) = 1: last(PLACES) = n
END SUB

SUB Result (place, done, good)
  CLS
  IF done < QUESTIONS THEN
    head$ = "BACK HOME EARLY"
  ELSEIF good = QUESTIONS THEN
    head$ = "PERFECT JOURNEY!"
    PLAY "MB T180 O3 L8 G > C E G L4 E L2 > C"
  ELSEIF good >= PASS THEN
    head$ = "A REAL TRAVELER!"
    PLAY "MB T180 O3 L8 G > C E L4 G"
  ELSE
    head$ = "YOU LOST YOUR WAY"
    PLAY "MB T140 O3 L8 G E L4 C"
  END IF
  Middle 24, head$, 3, 14
  Middle 86, place$(place) + ":" + STR$(good) + " of" + STR$(done) + " right", 2, 15
  IF good < done THEN
    Middle 136, "Remember these for the next time:", 1, 11
    y = 164
    FOR i = 1 TO done
      IF pick(i) <> was(i) AND y < 420 THEN
        t$ = Plain$(was(i))
        TextAt 312 - LEN(t$) * 8, y, t$, 1, 15
        TextAt 328, y, city$(was(i)), 1, 10
        y = y + 24
      END IF
    NEXT
  ELSE
    Disc 320, 250, 82, 3
    TurnGlobe 320, 250, 80
    Middle 360, "Not one mistake. Try another part of the world.", 1, 11
  END IF
  x = WaitEnter
END SUB

FUNCTION SamePart (n)
  ' Another country from the same part of the world.
  part = 1
  DO WHILE n > last(part): part = part + 1: LOOP
  SamePart = first(part) + INT(RND * (last(part) - first(part) + 1))
END FUNCTION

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

SUB TurnGlobe (x, y, r)
  ' Draws the lines of the globe, a little further round than last time.
  STATIC oldSpin!
  FOR again = 0 TO 1
    IF again = 0 THEN s! = oldSpin!: c = 3 ELSE spin! = spin! + .012: s! = spin!: oldSpin! = s!: c = 9
    IF s! > .524 THEN s! = s! - .524: spin! = s!: oldSpin! = s!
    FOR i = -3 TO 3
      turn! = i * .524 + s!                  ' Half a turn is 3.14, and there are six lines in it
      IF ABS(turn!) < 1.57 THEN
        FOR j = -6 TO 6
          a! = j * .2618
          px = x + r * COS(a!) * SIN(turn!): py = y + r * SIN(a!)
          IF j = -6 THEN PSET (px, py), c ELSE LINE -(px, py), c
        NEXT
      END IF
    NEXT
  NEXT
  FOR j = -2 TO 2
    a! = j * .5236
    w = r * COS(a!)
    LINE (x - w, y + r * SIN(a!))-(x + w, y + r * SIN(a!)), 9
  NEXT
  CIRCLE (x, y), r + 1, 11
END SUB

FUNCTION WaitEnter
  ' True if Esc was pressed in place of Enter.
  Middle 436, "Press Enter", 1, 14
  DO: LOOP UNTIL INKEY$ = "": early = PEN(0)
  DO: k$ = INKEY$: LOOP UNTIL k$ = CHR$(13) OR k$ = " " OR k$ = CHR$(27) OR PEN(0)
  WaitEnter = (k$ = CHR$(27))
END FUNCTION

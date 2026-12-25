' Title: Paddles
' Kind: Arcade
' About: Table tennis against the computer, or for two at one keyboard.
' Keys: Up and Down move your paddle, Space stops it. A second player uses W and S. Esc leaves.
' Touch: Tap a game, then slide your finger up and down. Two players take a side each.
DEFINT A-Z

' Things to try: a longer game, a faster ball, a bigger paddle, or a cleverer computer (see MoveComputer).
CONST POINTSTOWIN = 7
CONST STARTSPEED = 6.5              ' How far the ball goes in 1/40 of a second
CONST FASTER = 1.05                 ' Each hit makes the ball this much faster
CONST TOPSPEED = 15
CONST PADDLEHALF = 27               ' Half the length of a paddle

CONST TABLELEFT = 40, TABLERIGHT = 599, TABLETOP = 56, TABLEEND = 321
CONST TWOPLAYERS = 4                ' The fourth line of the menu
CONST UPKEY = 1072, DOWNKEY = 1080, ENTER = 13, ESC = 27, SPACEBAR = 32, TAP = 2000

DIM SHARED paddleX(2), paddleY!(2), going(2), quick!(2), score(2), mistake(2)        ' 1 is left, 2 is right
DIM SHARED ballX!, ballY!, ballDX!, ballDY!, speed!, trailX(6), trailY(6), hits
DIM SHARED fingerY(2)               ' Where a finger wants the paddle, or 0
DIM SHARED digits$(9), choice$(4)

RANDOMIZE TIMER
PLAY "MB"                           ' Let sounds play while the game goes on
FOR i = 0 TO 9: READ digits$(i): NEXT
FOR i = 1 TO 4: READ choice$(i): NEXT
paddleX(1) = TABLELEFT + 14: paddleX(2) = TABLERIGHT - 14
SCREEN 9, , 1, 0                    ' Draw on page 1. PCOPY shows it when it's ready
PEN ON
PALETTE 2, 17                       ' The table: a dark blue green
PALETTE 12, 38                      ' The ball: orange
PALETTE 4, 36                       ' One paddle: red
choice = 1
DO
  Menu choice, answer
  IF answer = ESC THEN EXIT DO
  DO
    PlayMatch choice, answer
  LOOP UNTIL answer = ESC
LOOP
SCREEN 0: WIDTH 80
PRINT "Thanks for playing Paddles."

' Which of the seven bars each digit has: top, top left, top right, middle, bottom left, bottom right, bottom
DATA 1110111, 0010010, 1011101, 1011011, 0111010, 1101011, 1101111, 1010010, 1111111, 1111011
DATA "Easy computer", "Fair computer", "Hard computer", "Two players"

' Writes in big letters, made of the small ones: it prints them and looks which dots are lit.
SUB BigText (text$, x, y)
  LOCATE 1, 1: COLOR 15: PRINT text$;
  FOR row = 0 TO 13
    FOR column = 0 TO LEN(text$) * 8 - 1
      IF POINT(column, row) = 15 THEN LINE (x + column * 5, y + row * 3)-STEP(4, 2), 12, BF
    NEXT
  NEXT
  LINE (0, 0)-(LEN(text$) * 8, 13), 0, BF
END SUB

SUB Center (row, text$)
  LOCATE row, 41 - LEN(text$) \ 2
  PRINT text$;
END SUB

' A digit like on a clock.
SUB DrawDigit (n, x, y, colour)
  FOR i = 1 TO 7
    IF MID$(digits$(n), i, 1) = "1" THEN
      SELECT CASE i
        CASE 1, 4, 7: LINE (x, y + (i \ 3) * 16)-STEP(24, 3), colour, BF
        CASE 2, 3: LINE (x + (i - 2) * 20, y)-STEP(4, 19), colour, BF
        CASE 5, 6: LINE (x + (i - 5) * 20, y + 16)-STEP(4, 19), colour, BF
      END SELECT
    END IF
  NEXT
END SUB

' Draws the table with everything on it. Only page 1 changes: PCOPY shows it later.
SUB DrawTable
  LINE (0, TABLETOP - 6)-(639, TABLEEND + 6), 0, BF
  LINE (TABLELEFT, TABLETOP)-(TABLERIGHT, TABLEEND), 2, BF
  LINE (TABLELEFT, TABLETOP)-(TABLERIGHT, TABLEEND), 15, B
  LINE (TABLELEFT + 1, TABLETOP + 1)-(TABLERIGHT - 1, TABLEEND - 1), 15, B
  LINE (TABLELEFT, 188)-(TABLERIGHT, 189), 3, BF
  LINE (318, TABLETOP - 5)-(321, TABLEEND + 5), 7, BF
  LINE (322, TABLETOP + 2)-(323, TABLEEND - 2), 0, BF

  FOR i = 6 TO 2 STEP -1            ' A tail of fading dots behind the ball
    trailX(i) = trailX(i - 1): trailY(i) = trailY(i - 1)
    size = 4 - i \ 2
    LINE (trailX(i) - size, trailY(i) - size + 1)-(trailX(i) + size, trailY(i) + size - 1), 3, BF
  NEXT
  trailX(1) = ballX!: trailY(1) = ballY!
  CIRCLE (ballX! + 4, ballY! + 4), 6, 0
  PAINT (ballX! + 4, ballY! + 4), 0
  CIRCLE (ballX!, ballY!), 6, 12
  PAINT (ballX!, ballY!), 12
  PSET (ballX! - 2, ballY! - 2), 15

  FOR side = 1 TO 2
    x = paddleX(side): y = paddleY!(side)
    LINE (x - 3, y - PADDLEHALF + 4)-(x + 7, y + PADDLEHALF + 4), 0, BF
    LINE (x - 5, y - PADDLEHALF)-(x + 4, y + PADDLEHALF), 6, BF
    colour = 4: IF side = 2 THEN colour = 10
    LINE (x - 2 + (side = 2) * 3, y - PADDLEHALF)-(x + 4 + (side = 2) * 3, y + PADDLEHALF), colour, BF
  NEXT
END SUB

' Shows who won, and waits for Enter or Esc.
SUB GameOver (choice, answer)
  winner = 1: IF score(2) > score(1) THEN winner = 2
  IF choice = TWOPLAYERS THEN
    text$ = "THE LEFT PLAYER WINS": IF winner = 2 THEN text$ = "THE RIGHT PLAYER WINS"
  ELSE
    text$ = "THE COMPUTER WINS": IF winner = 2 THEN text$ = "YOU WIN!"
  END IF
  IF winner = 2 OR choice = TWOPLAYERS THEN
    PLAY "MB T180 O3 L8 C E G > C < G > L4 C"
  ELSE
    PLAY "MB T120 O2 L8 E D C < L4 G"
  END IF
  LINE (190, 126)-(449, 251), 0, BF
  LINE (190, 126)-(449, 251), 15, B
  LINE (193, 128)-(446, 249), 12, B
  COLOR 14: Center 11, text$
  COLOR 15: Center 13, LTRIM$(STR$(score(1))) + " :" + STR$(score(2))
  COLOR 11: Center 16, "Enter  again     Esc  menu"
  PCOPY 1, 0
  FOR i = 1 TO 12: Pace .05: NEXT
  DO WHILE ReadKey: LOOP            ' Forget the keys from before
  DO: answer = ReadKey: LOOP UNTIL answer = ENTER OR answer = ESC OR answer = TAP
  IF answer = TAP AND ABS(PEN(6) - 16) < 2 AND PEN(7) > 42 THEN answer = ESC           ' On "Esc  menu"
END SUB

' The first screen. Behind the menu the computer plays against itself.
SUB Menu (choice, answer)
  CLS
  BigText "PADDLES", 180, 4
  COLOR 7: Center 25, "Up and Down move your paddle, Space stops it.  Esc leaves."
  NewBall 1
  paddleY!(1) = 188: paddleY!(2) = 188
  DO WHILE ReadKey: LOOP
  DO
    MoveComputer 1, 3
    MoveComputer 2, 3
    MoveBall lostBy
    IF lostBy THEN NewBall lostBy
    DrawTable
    LINE (210, 112)-(429, 265), 0, BF
    LINE (210, 112)-(429, 265), 15, B
    FOR i = 1 TO 4
      text$ = " " + choice$(i) + " "
      IF i = choice THEN COLOR 14: text$ = CHR$(16) + text$ + CHR$(17) ELSE COLOR 7
      Center 8 + i * 2, text$
    NEXT
    COLOR 11: Center 18, "Enter starts"
    PCOPY 1, 0
    Pace .025
    answer = ReadKey
    IF answer = UPKEY THEN choice = choice - 1: SOUND 500, .5
    IF answer = DOWNKEY THEN choice = choice + 1: SOUND 500, .5
    IF choice < 1 THEN choice = 4
    IF choice > 4 THEN choice = 1
    IF answer = TAP AND PEN(2) > 112 AND PEN(2) < 265 THEN      ' A tap on a line starts that game
      IF PEN(2) < 231 THEN choice = (PEN(2) - 119) \ 28 + 1
      answer = ENTER
    END IF
  LOOP UNTIL answer = ENTER OR answer = SPACEBAR OR answer = ESC
END SUB

' Moves the ball. lostBy tells which side has missed it, if any.
SUB MoveBall (lostBy)
  lostBy = 0
  oldX! = ballX!
  ballX! = ballX! + ballDX!
  ballY! = ballY! + ballDY!
  IF ballY! < TABLETOP + 6 THEN ballY! = 2 * (TABLETOP + 6) - ballY!: ballDY! = -ballDY!: SOUND 250, .4
  IF ballY! > TABLEEND - 6 THEN ballY! = 2 * (TABLEEND - 6) - ballY!: ballDY! = -ballDY!: SOUND 250, .4
  FOR side = 1 TO 2
    toward = side * 2 - 3           ' -1 for left and 1 for right
    edge = paddleX(side) - toward * 11
    IF ballDX! * toward > 0 AND (oldX! - edge) * toward <= 0 AND (ballX! - edge) * toward >= 0 THEN
      aside! = (ballY! - paddleY!(side)) / (PADDLEHALF + 5)
      IF ABS(aside!) <= 1 THEN
        ' The place where the ball hits the paddle decides where it goes
        hits = hits + 1
        IF speed! < TOPSPEED THEN speed! = speed! * FASTER
        ballDX! = -toward * speed! * COS(aside!)
        ballDY! = speed! * SIN(aside!) * .73 + (RND - .5) * .6
        ballX! = edge
        mistake(3 - side) = INT(RND * 200) - 100
        SOUND 400 + 60 * side, .6
      END IF
    END IF
  NEXT
  IF ballX! < 12 THEN lostBy = 1
  IF ballX! > 627 THEN lostBy = 2
END SUB

' The computer works out where the ball will arrive, but it's a little wrong, more so when
' the ball is fast. It gets better from strength 1 to 3.
SUB MoveComputer (side, strength)
  toward = side * 2 - 3
  target! = paddleY!(side)
  IF ballDX! * toward <= 0 THEN
    target! = (TABLETOP + TABLEEND) / 2                     ' Back to the middle
  ELSEIF ABS(ballX! - paddleX(side)) < 180 + strength * 110 THEN
    target! = ballY! + ballDY! * (paddleX(side) - ballX!) / ballDX!
    DO                              ' It may bounce on the way
      again = 0
      IF target! < TABLETOP + 6 THEN target! = 2 * (TABLETOP + 6) - target!: again = -1
      IF target! > TABLEEND - 6 THEN target! = 2 * (TABLEEND - 6) - target!: again = -1
    LOOP WHILE again
    target! = target! + mistake(side) * (.52 - strength * .08) * (.75 + speed! / 26)
  END IF
  limit! = 2.2 + strength * 1.5
  change! = target! - paddleY!(side)
  IF change! > limit! THEN change! = limit!
  IF change! < -limit! THEN change! = -limit!
  paddleY!(side) = paddleY!(side) + change!
  StayOnTable side
END SUB

' A person's paddle starts slowly, which helps to aim. But it keeps up with a finger.
SUB MovePlayer (side)
  IF going(side) THEN fingerY(side) = 0
  IF fingerY(side) THEN
    change! = fingerY(side) - paddleY!(side)
    IF ABS(change!) > 25 THEN change! = 25 * SGN(change!)
    paddleY!(side) = paddleY!(side) + change!
  END IF
  IF going(side) = 0 THEN quick!(side) = 0 ELSE quick!(side) = quick!(side) + 1.2
  IF quick!(side) > 7.5 THEN quick!(side) = 7.5
  paddleY!(side) = paddleY!(side) + going(side) * quick!(side)
  StayOnTable side
END SUB

' Puts the ball in the middle. It flies to this side.
SUB NewBall (side)
  speed! = STARTSPEED
  hits = 0
  ballX! = 320: ballY! = 130 + RND * 116
  way! = RND * .9 - .45
  ballDX! = speed! * COS(way!) * (side * 2 - 3)
  ballDY! = speed! * SIN(way!) * .73
  FOR i = 1 TO 6: trailX(i) = 320: trailY(i) = ballY!: NEXT
  mistake(1) = INT(RND * 200) - 100: mistake(2) = INT(RND * 200) - 100
END SUB

' Waits until this many seconds have gone by since the last time it was called.
SUB Pace (seconds!)
  STATIC last#
  DO: LOOP WHILE TIMER >= last# AND TIMER < last# + seconds!
  last# = TIMER
END SUB

SUB PlayMatch (choice, answer)
  CLS
  score(1) = 0: score(2) = 0
  paddleY!(1) = 188: paddleY!(2) = 188
  going(1) = 0: going(2) = 0
  fingerY(1) = 0: fingerY(2) = 0
  COLOR 7
  IF choice = TWOPLAYERS THEN
    Center 25, "Left player: W and S     Right player: " + CHR$(24) + " and " + CHR$(25) + "     P pauses     Esc leaves"
    LOCATE 2, 7: PRINT "Left player": LOCATE 2, 63: PRINT "Right player"
  ELSE
    Center 25, CHR$(24) + " and " + CHR$(25) + " move your paddle     Space stops it     P pauses     Esc leaves"
    LOCATE 2, 7: PRINT "The computer": LOCATE 2, 71: PRINT "You"
  END IF
  ShowScore
  NewBall INT(RND * 2) + 1
  pauseTicks = 50
  DO
    ReadKeys pressed
    IF pressed = ESC THEN answer = ESC: EXIT SUB
    IF pressed = 80 OR pressed = 112 THEN           ' The letter P
      COLOR 15: Center 14, " Paused. Any key goes on. ": PCOPY 1, 0
      DO: LOOP UNTIL ReadKey
      going(1) = 0: going(2) = 0
    END IF
    IF pressed = TAP THEN touching = -1
    IF touching THEN                ' For two players, each half of the table has its own finger
      side = 2: IF choice = TWOPLAYERS AND PEN(4) < 320 THEN side = 1
      fingerY(side) = PEN(5) + 1: going(side) = 0
      touching = PEN(3)
    END IF
    IF choice = TWOPLAYERS THEN MovePlayer 1 ELSE MoveComputer 1, choice
    MovePlayer 2
    lostBy = 0
    IF pauseTicks THEN pauseTicks = pauseTicks - 1 ELSE MoveBall lostBy
    DrawTable
    PCOPY 1, 0
    Pace .025
    IF lostBy THEN
      score(3 - lostBy) = score(3 - lostBy) + 1
      IF lostBy = 1 THEN PLAY "MB T255 O4 L32 C E G" ELSE PLAY "MB T200 O2 L16 E C"
      ShowScore
      NewBall lostBy
      pauseTicks = 45
    END IF
  LOOP UNTIL score(1) = POINTSTOWIN OR score(2) = POINTSTOWIN
  GameOver choice, answer
END SUB

' The number of the key that was pressed: 0 for none, and 1000 more for arrows and the like. A finger or the
' mouse arrives as the touch of a light pen, and gives TAP.
FUNCTION ReadKey
  k$ = INKEY$
  IF LEN(k$) = 1 THEN ReadKey = ASC(k$)
  IF LEN(k$) = 2 THEN ReadKey = 1000 + ASC(RIGHT$(k$, 1))
  IF LEN(k$) = 0 THEN IF PEN(0) THEN ReadKey = TAP
END FUNCTION

' Finds out where the paddles should go. A key moves a paddle for as long as it's down: port 96 of the
' keyboard gives a key's number plus 128 when it comes up. W is 17, S 31, Up 72 and Down 80.
SUB ReadKeys (pressed)
  SELECT CASE INP(96) - 128
    CASE 17: IF going(1) = -1 THEN going(1) = 0
    CASE 31: IF going(1) = 1 THEN going(1) = 0
    CASE 72: IF going(2) = -1 THEN going(2) = 0
    CASE 80: IF going(2) = 1 THEN going(2) = 0
  END SELECT
  pressed = 0
  DO
    k = ReadKey
    SELECT CASE k
      CASE UPKEY: going(2) = -1
      CASE DOWNKEY: going(2) = 1
      CASE 87, 119: going(1) = -1   ' W and w
      CASE 83, 115: going(1) = 1    ' S and s
      CASE SPACEBAR: going(2) = 0
      CASE IS > 0: pressed = k
    END SELECT
  LOOP WHILE k
END SUB

SUB ShowScore
  LINE (200, 0)-(440, 48), 0, BF
  FOR side = 1 TO 2
    x = 262: colour = 12
    IF side = 2 THEN x = 354: colour = 10
    IF score(side) > 9 THEN DrawDigit score(side) \ 10, x - 34, 6, colour
    DrawDigit score(side) MOD 10, x, 6, colour
  NEXT
  LINE (317, 14)-STEP(5, 4), 15, BF
  LINE (317, 30)-STEP(5, 4), 15, BF
END SUB

SUB StayOnTable (side)
  IF paddleY!(side) < TABLETOP + PADDLEHALF + 2 THEN paddleY!(side) = TABLETOP + PADDLEHALF + 2
  IF paddleY!(side) > TABLEEND - PADDLEHALF - 5 THEN paddleY!(side) = TABLEEND - PADDLEHALF - 5
END SUB

' Title: Guess the Number
' Kind: Puzzles
' About: The computer thinks of a number, and you find it.
' Keys: Type a number and press Enter.
' Touch: Tap the screen to type a number, then press Enter. Buttons: keyboard, enter
RANDOMIZE TIMER
COLOR 15, 1: CLS
PRINT "I'm thinking of a number from 1 to 100."
PRINT
DO
  secret = INT(RND * 100) + 1
  tries = 0
  DO
    INPUT "Your guess"; guess
    tries = tries + 1
    SELECT CASE guess
      CASE IS < secret: COLOR 11: PRINT "Too low."
      CASE IS > secret: COLOR 13: PRINT "Too high."
    END SELECT
    COLOR 15
  LOOP UNTIL guess = secret
  PLAY "MB T200 L16 O4 C E G L8 > C"
  PRINT USING "That's it, after ## guesses."; tries
  PRINT
  INPUT "Play again (Y or N)"; answer$
  PRINT
LOOP WHILE UCASE$(LEFT$(answer$, 1)) = "Y"
PRINT "Bye."

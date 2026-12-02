#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=postgres -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Find user
USER_ID=$($PSQL "select user_id from users where username = '$USERNAME'")

if [[ -z $USER_ID ]]
then
  USER_ID=$($PSQL "insert into users(username) values('$USERNAME') returning user_id")

  MESSAGE="\nWelcome, $USERNAME! It looks like this is your first time here."
else
  TOTAL_PLAYED=$($PSQL "select count(*) from games where user_id = $USER_ID")

  BEST_GAME=$($PSQL "select coalesce(min(guess_count), 0) from games")

  MESSAGE="\nWelcome back, $USERNAME! You have played $TOTAL_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo -e $MESSAGE
echo -e "\nGuess the secret number between 1 and 1000:"

# Prompt to guess
# Re-prompt untill they guess it correctly

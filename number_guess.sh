#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=postgres -t --no-align -q -c"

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

  BEST_GAME=$($PSQL "select coalesce(min(guess_count), 0) from games where user_id = $USER_ID")

  MESSAGE="Welcome back, $USERNAME! You have played $TOTAL_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo -e $MESSAGE

# Prompt to guess
RANDOM_NUMBER=$(( $RANDOM % 1000 + 1 ))
echo -e "\nGuess the secret number between 1 and 1000:"
GUESS_COUNT=1
read NUMBER_INPUT

echo this is real value $RANDOM_NUMBER

until [[ $NUMBER_INPUT -eq $RANDOM_NUMBER ]]; do
  if ! [[ $NUMBER_INPUT =~ ^[0-9]+$ ]]
  then
    echo -e "\nThat is not an integer, guess again:"
  else 
    if [[ $NUMBER_INPUT -gt $RANDOM_NUMBER ]]
    then
      echo -e "\nIt's lower than that, guess again:"
    elif [[ $NUMBER_INPUT -lt $RANDOM_NUMBER ]]
    then
      echo -e "\nIt's higher than that, guess again:"
    fi
  fi

  (( GUESS_COUNT++ ))
  read NUMBER_INPUT
done

echo -e "\nYou guessed it in $GUESS_COUNT tries. The secret number was $RANDOM_NUMBER. Nice job!"

$PSQL "insert into games(user_id, guess_count) values($USER_ID, $GUESS_COUNT)"
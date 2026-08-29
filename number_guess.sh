#!/bin/bash

echo "Enter your username:"
read username

USER_INFO=$(psql --username=freecodecamp --dbname=number_guess -t -c "SELECT games_played, best_game FROM users WHERE username='$username';")

if [[ -z $USER_INFO ]]
then
    echo "Welcome, $username! It looks like this is your first time here."
else
    GAMES_PLAYED=$(echo "$USER_INFO" | awk '{print $1}')
    BEST_GAME=$(echo "$USER_INFO" | awk '{print $3}')
    echo "Welcome back, $username! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Guess the secret number between 1 and 1000:"
read GUESS

while [[ $GUESS -ne $SECRET_NUMBER ]]
do
    if [[ $GUESS -gt $SECRET_NUMBER ]]
    then
        echo "It's lower than that, guess again:"
    else
        echo "It's higher than that, guess again:"
    fi

    read GUESS
done

echo "You guessed it! The secret number was $SECRET_NUMBER."
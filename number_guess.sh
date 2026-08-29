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
GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read GUESS

while true
do
    if ! [[ $GUESS =~ ^[0-9]+$ ]]
    then
        echo "That is not an integer, guess again:"
        read GUESS
        continue
    fi

    ((GUESSES++))

    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
        break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
        echo "It's lower than that, guess again:"
    else
        echo "It's higher than that, guess again:"
    fi

    read GUESS
done

echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

if [[ -z $USER_INFO ]]
then
    INSERT_RESULT=$(psql --username=freecodecamp --dbname=number_guess -c "INSERT INTO users(username, games_played, best_game) VALUES ('$username', 1, $GUESSES);")
else
    GAMES_PLAYED=$(echo "$USER_INFO" | awk '{print $1}')
    BEST_GAME=$(echo "$USER_INFO" | awk '{print $3}')

    NEW_GAMES_PLAYED=$((GAMES_PLAYED + 1))

    if [[ -z $BEST_GAME || $GUESSES -lt $BEST_GAME ]]
    then
        NEW_BEST_GAME=$GUESSES
    else
        NEW_BEST_GAME=$BEST_GAME
    fi

    UPDATE_RESULT=$(psql --username=freecodecamp --dbname=number_guess -c "UPDATE users SET games_played=$NEW_GAMES_PLAYED, best_game=$NEW_BEST_GAME WHERE username='$username';")
fi
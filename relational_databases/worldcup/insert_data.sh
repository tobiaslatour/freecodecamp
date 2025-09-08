#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo "$($PSQL "TRUNCATE teams, games")"

GET_OR_UPLOAD_GET_TEAM_ID() {
  TEAM=$*
  GET_TEAM_ID_RESULT=$($PSQL "select team_id from teams where name='$TEAM'")
  #check if team_id is empty
  if [ -z $GET_TEAM_ID_RESULT ]
  then
    INSERT_TEAM=$($PSQL "INSERT INTO teams(name) VALUES('$TEAM')")
    GET_TEAM_ID_RESULT=$($PSQL "select team_id from teams where name='$TEAM'")
  fi
  echo $GET_TEAM_ID_RESULT
}

cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
# check for header line
if [[ $YEAR != 'year' ]]
  then
  # get winner team_id
  WINNER_TEAM_ID=$(GET_OR_UPLOAD_GET_TEAM_ID $WINNER)
  OPPONENT_TEAM_ID=$(GET_OR_UPLOAD_GET_TEAM_ID $OPPONENT)
  echo $OPPONENT

  # insert game
  INSERT_GAME=$($PSQL "INSERT INTO games(year,round,winner_id,opponent_id,winner_goals,opponent_goals) 
      VALUES($YEAR, '$ROUND', $WINNER_TEAM_ID, $OPPONENT_TEAM_ID, $WINNER_GOALS, $OPPONENT_GOALS)" )
fi
done
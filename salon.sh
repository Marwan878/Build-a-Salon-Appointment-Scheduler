#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -c"


echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN() {
  if [[ $1 ]]
  then
    echo $1
  fi

  SERVICES=$($PSQL "SELECT service_id, name FROM services")
  echo "$SERVICES" | while read SERVICE_ID PIPE SERVICE_NAME
  do
    if [[ ! $SERVICE_ID =~ ^[0-9]+$ ]]
    then 
      continue
    fi

    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  read SERVICE_ID_SELECTED
  echo ""

  if [[ ! $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    MAIN "I could not find that service. What would you like today?"
    return
  fi

  SELECTED_SERVICE=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED" | sed -n '3p')

  if [[ $SELECTED_SERVICE == "(0 rows)" ]]
  then
    MAIN "I could not find that service. What would you like today?"
  else
    echo "What's your phone number?"
    read CUSTOMER_PHONE
    echo ""

    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'" | sed -n '3p')

    if [[ $CUSTOMER_NAME == "(0 rows)" ]]
    then
      echo "I don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      echo ""

      INSERT_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    fi

    echo "What time would you like your cut, $(echo $CUSTOMER_NAME | sed 's/^ +//')?"
    read SERVICE_TIME
    echo ""

    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'" | sed -n '3p')

    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")


    echo "I have put you down for a $(echo $SELECTED_SERVICE | sed 's/^ +//') at $SERVICE_TIME, $(echo $CUSTOMER_NAME | sed 's/^ +//')."
    echo -e "\n"

  fi
}

MAIN
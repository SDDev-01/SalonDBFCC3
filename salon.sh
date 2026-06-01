#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon --csv -tc"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU(){
  if [[ -n $1 ]]
  then
    echo -e "\n$1"
  fi  
  # get service info
  SERVICES=$($PSQL "SELECT * FROM services") 
  # show info
  echo "$SERVICES"| while IFS="," read SERVICE_ID SERVICE_NAME
  do
    echo -e "$SERVICE_ID) $SERVICE_NAME"
  done 
  # read input
  read SERVICE_ID_SELECTED
  # id info
  SERV_ID=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  # id name
  SERV_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  # check if it exists
  if [[ -z $SERV_ID ]] 
  then
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # Read phone number
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE
    # Get customer id
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    # check if Customer id exists
    if [[ -z $CUSTOMER_ID ]]
    then
      # Get customer name 
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME
      # Insert customer
      INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
      # Get customer id
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    fi
    # get customer name
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
    # ask for time
    echo -e "\nWhat time would you like your $SERV_NAME, $CUSTOMER_NAME?"
    read SERVICE_TIME
    # insert appointment
    INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERV_ID, '$SERVICE_TIME')")
    echo -e "\nI have put you down for a $SERV_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
  fi
}

MAIN_MENU
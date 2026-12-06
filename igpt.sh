#!/usr/bin/env bash
#
# Copyright (c) 2023 jhonesto
# Licensed under the MIT License (2023). See LICENSE for details or
# See <https://opensource.org/licenses/MIT> for details.
#

# DEFAULT VALUES
API_KEY=${API_KEY:-${OPENAI_API_KEY:-""}}
MODEL=${MODEL:-"gpt-3.5-turbo-instruct"}
MAX_TOKENS=${MAX_TOKENS:-"1000"}
TEMPERATURE=${TEMPERATURE:-"1.0"}

#COLORS 
RED="\033[31m"
YELLOW="\033[33m"
GREEN="\033[36m"
COLOR_OFF="\033[0m"

INPUT_COLOR=${INPUT_COLOR:-$GREEN}
OUTPUT_COLOR=${OUTPUT_COLOR:-$YELLOW}
INFO_COLOR=${INFO_COLOR:-$YELLOW}
ERROR_COLOR=${ERROR_COLOR:-$RED}
FORECOLOR=${FORECOLOR:-$COLOR_OFF}

#MESSAGES
OPT_INTERACT="Interact to ChatGPT"
OPT_SET_API_KEY="Set API Key"
OPT_CHANGE_MODEL="Change Model"
OPT_CHANGE_TEMPERATURE="Change Temperature"
OPT_CHANGE_MAX_TOKENS="Change Max Tokens"
OPT_QUIT="Quit"

MAIN_MENU_QUESTION="What would you like to do?"
MODEL_MENU_QUESTION="Which model do you prefer to use?"
ENTER_YOUR_API_KEY="Please enter your API key: "
YOUR_API_KEY_IS="Your API key is"

YOUR_MODEL_IS="Your new model is"
YOUR_CURRENT_MODEL_IS="Your current model is"
INSERT_TEMPERATURE="Please enter a temperature: "
YOUR_TEMPERATURE_IS="Your new temperature is:"
YOUR_CURRENT_TEMPERATURE_IS="Your current temperature is:"
TEMPERATURE_MUST_BE_BETWEEN_X_AND_Y="Temperature must be between 0 and 2."
INSERT_MAX_TOKENS="Please enter your max tokens:"
YOUR_MAXIMUM_TOKENS="Your max. tokens:"
MAX_TOKENS_INVALID="Max token must be an integer!"
MAX_TOKENS_ZERO="Max token must be greater than zero!"
MAXIMUM_TOKENS_FOR_THIS_MODEL="Max tokens for"
MAXIMUM_TOKENS_FOR_THIS_MODEL_INVALID="Invalid number. Max tokens for"

YOUR_API_KEY_IS_EMPTY_OR_NULL="Your API key is empty or null."
ROLLING_BACK="Rolling back"
YOUR_MAX_TOKENS_IS_EMPTY_OR_NULL="Your Max Tokens is empty or null."
YOUR_TEMPERATURE_IS_EMPTY_OR_NULL="Your Temperature is empty or null."
EXITING_APPLICATION="Exiting the application."
INVALID_OPTION="Invalid option. Please try again."
INVALID_MODEL="Invalid option. Return to main? (y|n)"
CHOOSE_VALID_MODEL_INFO="Choose a valid model."
RETURN_TO_MAIN_MENU="Returning to the main menu."
MODEL_HEADER="Model"
MAX_TOKENS_HEADER="Max Tokens"

MENU_INFO="[type exit to quit, ? to menu]"
INSERT_YOUR_PROMPT="Insert your prompt:"

COMMAND_EXIT="exit"
COMMAND_MENU="?"

LABEL_ERROR="ERROR"
ERROR_000="Verify your Internet connection."

declare -i TRUE=0
declare -i FALSE=1
declare -i EXIT_SUCESS=0
declare -i EXIT_ERROR=1
declare -i ZERO=0
EMPTY=""

OPT1=$OPT_INTERACT
OPT2=$OPT_SET_API_KEY
OPT3=$OPT_CHANGE_MODEL
OPT4=$OPT_CHANGE_TEMPERATURE
OPT5=$OPT_CHANGE_MAX_TOKENS
OPT6=$OPT_QUIT

options=("$OPT1" "$OPT2" "$OPT3" "$OPT4" "$OPT5" "$OPT6" )

MOD1="babbage-002"
MOD2="davinci-002"
MOD3="gpt-3.5-turbo-instruct"
MOD4="text-davinci-003"

models=( "$MOD1" "$MOD2" "$MOD3" "$MOD4" )
declare -A arr_models=(
	["$MOD1"]=16384
	["$MOD2"]=16384
	["$MOD3"]=4096
	["$MOD4"]=4096
 )

PS3_MAIN_MENU="
$MAIN_MENU_QUESTION [1-${#options[@]}] "
PS3_MODEL_MENU="
$MODEL_MENU_QUESTION [1-${#arr_models[@]}] "

#FUNCTIONS

print_input () {
	printf "$INPUT_COLOR\n$1$FORECOLOR"
}

print_output () {
	echo -e "$OUTPUT_COLOR\n$1$FORECOLOR"
}

print_error () {
    echo -e "$ERROR_COLOR\n$1\n$FORECOLOR"
}

print_info () {
	printf "$INFO_COLOR\n$1\n$FORECOLOR"
}

print_model () {
	printf "$INFO_COLOR%-25s  %s\n$FORECOLOR" "$1" "$2"
}

is_empty_or_null () {
	if [  -z "$1" ] || [ -z "${1// }" ]; then
		return $TRUE
	fi
	
	return $FALSE
}

is_not_empty_or_null () {
	if ! is_empty_or_null $1; then
		return $TRUE
	fi
	return $FALSE
}

is_valid_number () {
	if [[ $1 =~ ^[0-9]+$ ]]; then
		 return $TRUE
	fi
	return $FALSE
}

exit_app () {
	print_info "$EXITING_APPLICATION\n"
	exit $1
}

mask_api_key () {
	local key="$1"
	local len=${#key}
	local visible=$(( len / 4 ))
	local max_visible=6
	local max_mask=12

	if (( visible > max_visible )); then
		visible=$max_visible
	fi

	local mask_len=$(( len - visible ))
	if (( mask_len > max_mask )); then
		mask_len=$max_mask
	fi

	local mask=""
	local i
	for (( i = 0; i < mask_len; i++ )); do
		mask+="*"
	done

	printf "%s%s" "${key:0:visible}" "$mask"
}

set_api_key () {

	local OLD_API_KEY=${API_KEY:-$EMPTY}
	
	print_input "$ENTER_YOUR_API_KEY" 
	if ! read -rs API_KEY; then
		echo ""
		exit_app $EXIT_SUCESS
	fi
	echo ""
	
	if is_not_empty_or_null "$API_KEY"; then
		print_info "$YOUR_API_KEY_IS $(mask_api_key "$API_KEY")"
	elif is_empty_or_null "$API_KEY" && is_not_empty_or_null "$OLD_API_KEY"; then
		print_info "$YOUR_API_KEY_IS_EMPTY_OR_NULL"
		print_info "$ROLLING_BACK to $(mask_api_key "$OLD_API_KEY")"
		API_KEY=$OLD_API_KEY
	fi
	
}

change_model () {

	MODEL="$1"

	print_info "$YOUR_MODEL_IS $MODEL"

	if [[ ${arr_models[$MODEL]} -lt $MAX_TOKENS ]]; then
		MAX_TOKENS=${arr_models[$MODEL]}
		print_info "$YOUR_MAXIMUM_TOKENS $MAX_TOKENS"	

	fi
	
}

change_temperature () {

	local NEW_TEMP

	print_info	"$YOUR_CURRENT_TEMPERATURE_IS $TEMPERATURE"

	print_input "$INSERT_TEMPERATURE"
	
	read -r NEW_TEMP || exit_app $EXIT_SUCESS

	if [[ $NEW_TEMP =~ ^([0-2]|[0-1]\.[0-9])$ ]]; then
		TEMPERATURE=$( printf "%.1f" $NEW_TEMP)
		print_info "$YOUR_TEMPERATURE_IS $TEMPERATURE"
		
	else
		print_info "$TEMPERATURE_MUST_BE_BETWEEN_X_AND_Y"
		
	fi
}

insert_max_tokens () {

	print_info "$MAXIMUM_TOKENS_FOR_THIS_MODEL $MODEL: ${arr_models[$MODEL]}"
	print_info "$YOUR_MAXIMUM_TOKENS $MAX_TOKENS"

    local NEW_MAX_TOKENS

    print_input "$INSERT_MAX_TOKENS "

	read -r NEW_MAX_TOKENS || exit_app $EXIT_SUCESS

	if is_valid_number $NEW_MAX_TOKENS; then
		if [[ $(echo "$NEW_MAX_TOKENS" | sed s/^0*// ) -gt $ZERO ]]; then
			if [[ ${arr_models[$MODEL]} -ge $NEW_MAX_TOKENS ]]; then
				MAX_TOKENS=$(echo "$NEW_MAX_TOKENS" | sed s/^0*// )
				print_info "$YOUR_MAXIMUM_TOKENS $MAX_TOKENS"
			else
				print_info "$MAXIMUM_TOKENS_FOR_THIS_MODEL_INVALID $MODEL: ${arr_models[$MODEL]}"
			fi
		else
			print_info "$MAX_TOKENS_ZERO"
		fi
	else
		print_info "$MAX_TOKENS_INVALID"
	fi
	
}

check_api_key () {
	while is_empty_or_null "$API_KEY" ; do
		print_info "$YOUR_API_KEY_IS_EMPTY_OR_NULL"
		set_api_key
    done	
}

check_max_tokens () {
	while is_empty_or_null $MAX_TOKENS; do
		print_info "$YOUR_MAX_TOKENS_IS_EMPTY_OR_NULL"
		insert_max_tokens
	done
}

check_temperature () {
	while is_empty_or_null $TEMPERATURE; do
		print_info "$YOUR_TEMPERATURE_IS_EMPTY_OR_NULL"
		change_temperature
	done
}

check_parameters () {
	check_api_key
	check_max_tokens
	check_temperature
}

show_models_menu () {

select opt in "${models[@]}"
do
	case $opt in
    "$MOD1")
    	change_model "$MOD1"
    	break
    	;;
    "$MOD2")
    	change_model "$MOD2"
    	break
    	;;
    "$MOD3")
    	change_model "$MOD3"
    	break
    	;;
    "$MOD4")
    	change_model "$MOD4"
    	break
    	;;
    *)
    	print_info "$INVALID_MODEL"
    	read -re choice
    	case $choice in
    		[Yy]*)
    			break
    			;;
    		[Nn]*)
    			print_info "$CHOOSE_VALID_MODEL_INFO"
    			;;
    		*)
    			break
    			;;
    	esac
    	;;
    esac
done
	
}

show_models () {

	print_model "$MODEL_HEADER" "$MAX_TOKENS_HEADER"
	
	local key
	for key in "${!arr_models[@]}"; do
		print_model "$key" "${arr_models[$key]}"
	done
	
}

show_current_model () {

	print_info "$YOUR_CURRENT_MODEL_IS $MODEL"
	print_info
}

model_maintenance () {

	show_models
	show_current_model
	set_ps3 "$PS3_MODEL_MENU"
	show_models_menu
	print_info "$RETURN_TO_MAIN_MENU"
	set_ps3 "$PS3_MAIN_MENU"
	
}

show_menu () {

select opt in "${options[@]}"
do
	case $opt in
	    "$OPT1")
	    	break
	    	;;
	    "$OPT2")
	    	set_api_key
	    	;;
	    "$OPT3")
	    	model_maintenance
	    	;;
	    "$OPT4")
	    	change_temperature
	    	;;
	    "$OPT5")
	    	insert_max_tokens
	    	;;
	    "$OPT6")
	    	exit_app  $EXIT_SUCESS
	    	;;
	    *)
	    	print_info "$INVALID_OPTION"
	    	;;
    esac
done

}

show_figlet () {
echo "                                
+-+-+-+-+-+-+-+-+-+-+-+
  _   __    ___  _____ 
 | | / /\`_ | |_)  | |  
 |_| \_\_/ |_|    |_|  

+-+-+ +-+-+-+ +-+-+-+-+
|b y| |j h o n e s t o|
+-+-+ +-+-+-+ +-+-+-+-+
"
}

set_ps3 () {
	PS3=$1
}

# STARTING THE APPLICATION

trap 'echo ""; exit_app $EXIT_SUCESS' INT TERM

set_ps3 "$PS3_MAIN_MENU"

show_figlet

check_parameters

print_info "$MENU_INFO"

while true
do
	print_input "$INSERT_YOUR_PROMPT\n\n"
	
	read -re message || exit_app $EXIT_SUCESS
	
	if [ "$message" == "$COMMAND_EXIT" ]; then
		
		exit_app $EXIT_SUCESS
		
	elif [ "$message" == "$COMMAND_MENU" ]; then
		print_info
		show_menu
		
	elif is_not_empty_or_null $message; then
	
		check_parameters
		
		prompt=$(echo "$message" | sed 's/\"/\\u0022/g; s/\\/\\\\/g')
		
		OUTPUT=$(curl -sw "%{http_code}" https://api.openai.com/v1/completions \
			-H "Content-Type: application/json" -H "Authorization: Bearer $API_KEY" \
			-d "{\"model\": \"$MODEL\", \"prompt\": \"${prompt}\", \"temperature\": $TEMPERATURE, \"max_tokens\": $MAX_TOKENS}" \
		)
		
		HTTP_STATUS=${OUTPUT: -3}
		
		OUTPUT=${OUTPUT::-3}
		
		TEXT=$EMPTY
		ERROR=$EMPTY
		
		if [ "$HTTP_STATUS" = "200" ]; then
		
			TEXT=$( echo "$OUTPUT" | python3 -c "import sys, json; print(json.load(sys.stdin)['choices'][0]['text'].strip())" 2>/dev/null)
			print_output "$TEXT"
			
		elif [ "$HTTP_STATUS" = "000" ]; then
		
			OUTPUT="$ERROR_000"
			print_error "$LABEL_ERROR: $HTTP_STATUS - $OUTPUT"
			
		else
		
			ERROR=$( echo "$OUTPUT" | python3 -c "import sys, json; print(json.load(sys.stdin)['error']['message'])" 2>/dev/null )
			
			if is_not_empty_or_null $ERROR; then
				print_info "$ERROR"
				
			else
				print_error "$LABEL_ERROR: $HTTP_STATUS - $OUTPUT"
				exit_app $EXIT_ERROR
			fi
		
		fi
	
	else
		print_info "\n$MENU_INFO"
	fi
	
done

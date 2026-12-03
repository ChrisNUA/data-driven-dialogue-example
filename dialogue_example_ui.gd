extends Control

#stores our CSV file to a const variable
const Dialogue_path := "res://CSVFiles/DialogueGodot.csv"

#declares our dictionaries to store information. For example dialogue data will contain all our text
var dialogue_data: Dictionary = {}
var world_flags: Dictionary = {}
var current_row: Dictionary = {}

#Nodes from the scene, we'll use these to generate some dialogue.
@onready var character_label: Label = $PanelContainer/VBoxContainer/CharacterLabel
@onready var dialogue: RichTextLabel = $PanelContainer/VBoxContainer/Dialogue
@onready var option_a_button: Button = $PanelContainer/VBoxContainer/Choices/OptionAButton
@onready var option_b_button: Button = $PanelContainer/VBoxContainer/Choices/OptionBButton

func _ready() -> void:
	load_dialogue_csv(Dialogue_path)
	# 2. Wire both Buttons to one shared handler, passing which column to follow.
	option_a_button.pressed.connect(_on_choice_pressed.bind("choice_a_next"))
	option_b_button.pressed.connect(_on_choice_pressed.bind("choice_b_next"))
	# 3. Display the starting dialogue row. This one specifically looking for id intro
	show_line("intro")
	

func load_dialogue_csv(path: String) -> void:
	#fileAccess is a built in godot function, inside that function is a method called open. Ctrl click to see more
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open dialogue file: " + path)
		return
	#first row contains, the column headers (id, character etc..)
	#get_csv_line, another method thats built into Godots FileAccess function
	var headers: PackedStringArray = file.get_csv_line()#
	#repeat the code while we haven't reached the end of the file.
	while not file.eof_reached():
		var values: PackedStringArray = file.get_csv_line()
		#skip incomplete rows, safety measures here
		if values.size() < headers.size() or values[0].strip_edges() == "":
			continue #continues the loop
		var row: Dictionary = {}
		#repeat our for loop for every header coloumn we have(in our case its 9)
		for i in range(headers.size()):
			row[headers[i].strip_edges()] = values[i].strip_edges()
		dialogue_data[row["id"]] = row
		
		
func show_line(id: String) -> void:
	#if this dialogue ID doesn't exist, another safety measure.
	if not dialogue_data.has(id):
		push_warning("Dialogue ID not found: " + id)
		return # stops the function
		
	current_row = dialogue_data[id] #Saves our current dialogue into the current_row dict
	# saves us from pulling data from dialogue_data every time we want it
	
	if current_row["set_flag"] != "": #if the set_flag column is not empty
		world_flags[current_row["set_flag"]] = true
		print(world_flags)
	character_label.text = current_row["character"]
	dialogue.text = current_row["text"]
#setting up our buttons with all of the data we processed above. Check below for func
	_setup_button(option_a_button, current_row["choice_a_text"], current_row["choice_a_next"])
	var has_choice_b: bool = current_row["choice_b_text"] != "" #seeing if choice b is empty
	option_b_button.visible = has_choice_b #depending on if its empty, sets visible/invisible on button
	
	if has_choice_b: #if there is text in choice B, show it
		_setup_button(option_b_button, current_row["choice_b_text"], current_row["choice_b_next"])


func _setup_button(btn: Button, label: String, next_id: String) -> void:
	#chaining method calls. Firstly we get next_id, which is identified above, if there is
	#something there then check immediately if req_flag exists if not, return empty.
	var req_flag: String = dialogue_data.get(next_id, {}).get("req_flag", "")
	#both conditions below must be true to return true. If req_flag empty, we get false
	var is_locked: bool = req_flag != "" and not world_flags.get(req_flag, false)
	btn.disabled = is_locked
	#conditional expression, if is_locked is true, add " [locked] ", otehrwise add nothing
	btn.text = label + (" [Locked]" if is_locked else "")
	
	
func _on_choice_pressed(next_key: String) -> void:
	# Follow either choice_a_next or choice_b_next to the next dialogue row.
	var next_id: String = current_row.get(next_key, "")
	#Depending on which button is pressed, shows the next bit of text
	if next_id != "":
		show_line(next_id)

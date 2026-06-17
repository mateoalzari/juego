extends Control

# Referencias a los nodos
@onready var turn_label: Label = $VBoxContainer/Label
@onready var grid: GridContainer = $VBoxContainer/GridContainer

# Lógica del juego
var current_sequence: Array[String] = []
var expected_step: int = 0
var is_player_1_turn: bool = true
var adding_new_word: bool = true 

func _ready() -> void:
	# Configuración de seguridad para que los clics no se pierdan
	turn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$VBoxContainer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# Conectar todos los botones de la grilla automáticamente
	for button in grid.get_children():
		if button is Button:
			# Forzamos tamaño para que se vean grandes sin pelear con el editor
			button.custom_minimum_size = Vector2(250, 100)
			button.mouse_filter = Control.MOUSE_FILTER_STOP
			# Conectamos la señal
			button.pressed.connect(_on_button_pressed.bind(button.text))
			
	_update_ui()

func _on_button_pressed(clicked_word: String) -> void:
	print("Botón presionado: " + clicked_word) # Verificá esto en la consola (Output)
	
	if adding_new_word:
		current_sequence.append(clicked_word)
		_switch_turns()
	else:
		if clicked_word == current_sequence[expected_step]:
			expected_step += 1
			if expected_step == current_sequence.size():
				adding_new_word = true
				_update_ui()
		else:
			_game_over()

func _switch_turns() -> void:
	is_player_1_turn = !is_player_1_turn
	expected_step = 0
	
	if current_sequence.size() > 0:
		adding_new_word = false
	else:
		adding_new_word = true
		
	_update_ui()

func _update_ui() -> void:
	if is_player_1_turn:
		turn_label.text = "TURNO JUGADOR 1"
	else:
		turn_label.text = "TURNO JUGADOR 2"
		
	if adding_new_word:
		turn_label.text += " (¡Agrega una nueva!)"
	else:
		turn_label.text += " (Repite la secuencia: Paso " + str(expected_step + 1) + ")"

func _game_over() -> void:
	var loser = "JUGADOR 1" if is_player_1_turn else "JUGADOR 2"
	var winner = "JUGADOR 2" if is_player_1_turn else "JUGADOR 1"
	
	for button in grid.get_children():
		if button is Button:
			button.disabled = true
			
	turn_label.text = "¡ERROR! " + loser + " PIERDE.\nGANADOR: " + winner

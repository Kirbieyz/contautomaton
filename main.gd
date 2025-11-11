extends Node2D

# Constants
const GRID_SIZE := 128
const CELL_SIZE := 4
const T := 10.0 # Update frequency
const DT := 1.0 / T # Discrete time
const R = 5 # Kernel radius

# Convolution kernel
var KERNEL = []

# Variables
var grid = []
var next_grid = []

func _ready() -> void:
	create_kernel()
	normalize_kernel()
	randomize_grid()

func _process(_delta) -> void:
	apply_convolution()
	update_grid()
	queue_redraw()

func randomize_grid() -> void:
	for x in range(GRID_SIZE):
		var row = []
		for y in range(GRID_SIZE):
			row.append(randf())
		grid.append(row)
		next_grid.append(row.duplicate())

func create_kernel() -> void:
	KERNEL = []
	for i in range(2 * R + 1):
		var row = []
		for j in range(2 * R + 1):
			if i == R and j == R:
				row.append(0.0)
			else:
				row.append(1.0)
		KERNEL.append(row)

func normalize_kernel() -> void:
	var kernel_sum := 0.0
	for i in range(3):
		for j in range(3):
			kernel_sum += KERNEL[i][j]
	for i in range(3):
		for j in range(3):
			KERNEL[i][j] /= kernel_sum

func apply_convolution() -> void:
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			var neighbors := 0.0
			for i in range(-1, 2):
				for j in range(-1, 2):
					var ni = (x + i + GRID_SIZE) % GRID_SIZE
					var nj = (y + j + GRID_SIZE) % GRID_SIZE
					neighbors += float(grid[ni][nj]) * KERNEL[i + 1][j + 1]
			# Apply growth
			next_grid[x][y] = clamp(grid[x][y] + DT * growth(neighbors), 0, 1.0)

func growth(U : float) -> float:
	return float((U >= 0.20) and (U <= 0.25)) - int((U <= 0.18) or (U >= 0.33))

func update_grid() -> void:
	var temp = grid
	grid = next_grid
	next_grid = temp

func _draw() -> void:
	for x in range(GRID_SIZE):
		for y in range(GRID_SIZE):
			var color_value = float(grid[x][y]) / next_grid[x][y]
			var color = Color(color_value, color_value, color_value)
			draw_rect(Rect2(x * CELL_SIZE, y * CELL_SIZE, CELL_SIZE, CELL_SIZE), color)

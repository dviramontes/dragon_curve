package dragoncurve

import "core:fmt"
import rl "vendor:raylib"

HEIGHT :: 512
WIDTH :: 512

Point :: struct {
	x, y: i32,
}

Turn :: enum {
	Left,
	Right,
}

update_and_draw :: proc() {
	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	scale := i32(8)
	iterations := i32(10)
	turns := generate_turns(iterations)
	points := generate_points(turns)
	min_x, min_y, max_x, max_y := calc_bounds(&points)
	curve_width := max_x - min_x * scale
	curve_height := max_y - min_y * scale

	offset_x := (WIDTH - curve_width) / 2 - min_x * scale
	offset_y := (HEIGHT - curve_height) / 2 - min_y * scale

	for i in 0 ..< len(points) - 1 {
		p1 := to_screen_point(points[i], scale, offset_x, offset_y)
		p2 := to_screen_point(points[i + 1], scale, offset_x, offset_y)
		rl.DrawLine(p1.x, p1.y, p2.x, p2.y, rl.WHITE)
	}
}

calc_bounds :: proc(points: ^[]Point) -> (min_x, min_y, max_x, max_y: i32) {
	min_x = points[0].x
	min_y = points[0].y
	max_x = points[0].x
	max_y = points[0].y

	for p in points[1:] {
		if p.x < min_x do min_x = p.x
		if p.y < min_y do min_y = p.y
		if p.x > max_x do max_x = p.x
		if p.y > max_y do max_y = p.y
	}
	return min_x, min_y, max_x, max_y
}

generate_turns :: proc(interations: i32) -> []Turn {
	turns := make([dynamic]Turn, 0)

	for i in 0 ..< interations {
		prev_len := len(turns)
		append(&turns, .Right)
		for j in 0 ..< prev_len {
			turns[prev_len + j] = turns[j]
		}

	}

	return turns
}

generate_points :: proc(turns: []Turn) -> []Point {
	points := make([]Point, 0)
	return points
}

to_screen_point :: proc(p: Point, scale, offset_x, offset_y: i32) -> Point {
	return Point{offset_x + p.x * scale, offset_y + p.y * scale}
}

main :: proc() {
	rl.InitWindow(WIDTH, HEIGHT, "raylib: dragoncurve")
	rl.SetTargetFPS(60)

	defer rl.CloseWindow()

	/*
	procedures are side-effect free, they don't modify
	the state of the program outside of the brackets
	*/

	for !rl.WindowShouldClose() {
		update_and_draw()
	}
}

package dragoncurve

import "core:fmt"
import rl "vendor:raylib"

HEIGHT :: 512
WIDTH :: 512

Point :: struct {
	x, y: i32,
}

update_and_draw :: proc() {
	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	p1 := Point{30, 30}
	p2 := Point{WIDTH - 30, HEIGHT - 30}
	draw_line(&p1, &p2, rl.WHITE)
}

draw_line :: proc(p1, p2: ^Point, color: rl.Color) {
	rl.DrawLine(p1.x, p1.y, p2.x, p2.y, color)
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

# Dragon Curve Drawing Algorithm Plan

## Goal

Implement an Odin algorithm for generating and drawing the Heighway dragon curve fractal with Raylib.

## Core Idea

Represent the dragon curve as a sequence of 90-degree turns.

- `Right` means turn clockwise.
- `Left` means turn counterclockwise.

Each iteration expands the turn sequence using:

```text
new_turns = old_turns + [Right] + reverse(invert(old_turns))
```

Where:

```text
invert(Right) = Left
invert(Left) = Right
```

## Step 1: Generate Turns

Start with an empty turn list.

Example sequences:

```text
iteration 0: []
iteration 1: [R]
iteration 2: [R, R, L]
iteration 3: [R, R, L, R, R, L, L]
```

Number of turns:

```text
2^iterations - 1
```

Number of line segments:

```text
2^iterations
```

## Step 2: Represent Position

Use integer grid coordinates first.

```odin
Point :: struct {
    x: i32,
    y: i32,
}
```

Track direction as an integer:

```text
0 = east
1 = south
2 = west
3 = north
```

This works well for screen coordinates where `y` increases downward.

## Step 3: Walk the Curve

Algorithm:

```text
points = [(0, 0)]

move forward once
append point

for each turn:
    rotate direction
    move forward once
    append point
```

Right turn:

```text
dir = (dir + 1) % 4
```

Left turn:

```text
dir = (dir + 3) % 4
```

## Step 4: Generate Points

Create a function:

```odin
generate_points :: proc(turns: []Turn) -> []Point
```

It should:

1. Start at `(0, 0)`.
2. Face east.
3. Move forward once.
4. Apply each turn.
5. Move forward after each turn.
6. Return all generated points.

## Step 5: Convert Grid Points To Raylib Points

The generated dragon curve points are logical grid coordinates. Raylib needs screen-space pixel coordinates.

Use a scale and offset:

```odin
screen_x := offset_x + point.x * scale
screen_y := offset_y + point.y * scale
```

For the current project, `Point` already uses `i32`, which matches `rl.DrawLine` well:

```odin
Point :: struct {
    x, y: i32,
}
```

Create a helper like:

```odin
to_screen_point :: proc(p: Point, scale, offset_x, offset_y: i32) -> Point {
    return Point {
        offset_x + p.x * scale,
        offset_y + p.y * scale,
    }
}
```

## Step 6: Center The Curve

Before drawing, calculate bounds from the generated grid points:

```text
min_x, max_x
min_y, max_y
```

Then use those bounds to center the curve in the Raylib window:

```text
curve_width = (max_x - min_x) * scale
curve_height = (max_y - min_y) * scale

offset_x = (WIDTH - curve_width) / 2 - min_x * scale
offset_y = (HEIGHT - curve_height) / 2 - min_y * scale
```

This is better than hardcoding an offset because the dragon curve extends in different directions as iterations increase.

## Step 7: Draw Lines With Raylib

Draw one line between each neighboring pair of points:

```text
for i in 0 .. len(points) - 2:
    draw_line(points[i], points[i + 1])
```

In this repo, the existing wrapper is:

```odin
draw_line :: proc(p1, p2: ^Point, color: rl.Color) {
    rl.DrawLine(p1.x, p1.y, p2.x, p2.y, color)
}
```

So the Raylib drawing loop should convert logical points to screen points first:

```odin
for i in 0..<len(points)-1 {
    p1 := to_screen_point(points[i], scale, offset_x, offset_y)
    p2 := to_screen_point(points[i + 1], scale, offset_x, offset_y)
    draw_line(&p1, &p2, rl.WHITE)
}
```

This belongs inside `update_and_draw`, between `rl.ClearBackground` and `rl.EndDrawing`.

## Step 8: Raylib Program Flow

The current app already has the right shape:

```odin
main :: proc() {
    rl.InitWindow(WIDTH, HEIGHT, "raylib: dragoncurve")
    rl.SetTargetFPS(60)
    defer rl.CloseWindow()

    for !rl.WindowShouldClose() {
        update_and_draw()
    }
}
```

Recommended flow:

1. Generate the dragon curve points once before the window loop.
2. Pass the points into `update_and_draw`, or store them in a package-level variable while the project is small.
3. Inside `update_and_draw`, clear the background and draw every line segment.

Generating the points every frame is unnecessary unless the iteration count changes interactively.

## Step 9: Raylib Input Controls

Once the static drawing works, add keyboard controls:

```odin
if rl.IsKeyPressed(.UP) {
    iterations += 1
    regenerate_curve = true
}

if rl.IsKeyPressed(.DOWN) && iterations > 1 {
    iterations -= 1
    regenerate_curve = true
}
```

When `regenerate_curve` is true, rebuild turns, rebuild points, and recalculate bounds.

Useful controls:

1. `UP`: increase iterations.
2. `DOWN`: decrease iterations.
3. `R`: reset scale and centering.
4. `ESC`: Raylib already closes the window by default.

## Step 10: Implementation Order

1. Keep the existing Raylib setup in `main.odin`.
2. Define `Turn` enum.
3. Reuse the existing `Point` struct.
4. Implement `generate_turns`.
5. Implement `generate_points`.
6. Implement bounds calculation.
7. Implement `to_screen_point`.
8. Replace the placeholder diagonal line with the dragon curve drawing loop.
9. Start with `iterations := 10` and `scale := 8` or similar.
10. Tune scale, centering, and iteration count.

## Raylib Drawing Formula

Apply scale and offset before passing points to `rl.DrawLine`:

```text
screen_x = offset_x + point.x * scale
screen_y = offset_y + point.y * scale
```

## Odin Pseudocode

```odin
Turn :: enum {
    Left,
    Right,
}

Point :: struct {
    x: i32,
    y: i32,
}
```

```odin
generate_turns :: proc(iterations: int) -> []Turn {
    turns := make([]Turn, 0)

    for i in 0..<iterations {
        old_len := len(turns)

        append(&turns, .Right)

        for j := old_len - 1; j >= 0; j -= 1 {
            if turns[j] == .Right {
                append(&turns, .Left)
            } else {
                append(&turns, .Right)
            }
        }
    }

    return turns
}
```

```odin
move_forward :: proc(x: ^i32, y: ^i32, dir: int) {
    switch dir {
    case 0:
        x^ += 1
    case 1:
        y^ += 1
    case 2:
        x^ -= 1
    case 3:
        y^ -= 1
    }
}
```

```odin
generate_points :: proc(turns: []Turn) -> []Point {
    points := make([]Point, 0)

    x: i32 = 0
    y: i32 = 0
    dir := 0

    append(&points, Point{x, y})

    move_forward(&x, &y, dir)
    append(&points, Point{x, y})

    for turn in turns {
        switch turn {
        case .Right:
            dir = (dir + 1) % 4
        case .Left:
            dir = (dir + 3) % 4
        }

        move_forward(&x, &y, dir)
        append(&points, Point{x, y})
    }

    return points
}
```

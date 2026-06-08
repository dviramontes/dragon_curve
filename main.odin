package dragoncurve

import "core:fmt"

main :: proc() {
	CONSTANT :: 123
	/*
	procedures are side-effect free, they don't modify
	the state of the program outside of the brackets
	*/
	fmt.printf("hellope!\n %d", CONSTANT)
}

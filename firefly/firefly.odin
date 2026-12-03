// The official SDK for making Firefly Zero games.
//
// Distributed as a single file.
//
// * Copyright: Firefly Zero core team.
// * License: MIT.
// * Source: https://github.com/firefly-zero/firefly-odin
package firefly

import "core:math"
import "core:strings"

// Since Odin has no package management, the whole SDK
// is a single file, to make the distribution less painful.
//
// Also, you can see `_ :: 0` in some places.
// This serves as separator between file comments and symbol docs.
// Unlike any other programming language, Odin considers comments as a single
// docstring even is there are empty lines between the comment blocks.


// -------------- //
// -- GRAPHICS -- //
// -------------- //
_ :: 0


// The screen width in pixels.
WIDTH :: 240
// The screen height in pixels.
HEIGHT :: 240

// A point on the screen.
//
// Typically, the upper-left corner of a bounding box of a shape.
Point :: struct {
	x: int,
	y: int,
}

// Shortcut for creating a [Point].
@(require_results)
p :: proc "contextless" (x, y: int) -> Point {
	return Point{x, y}
}

// Size of a bounding box for a shape.
//
// The width and height must be positive.
Size :: struct {
	// The width of the bounding box.
	w: int,
	// The height of the bounding box.
	h: int,
}

// Shortcut for creating a [Size].
@(require_results)
s :: proc "contextless" (w, h: int) -> Size {
	return Size{w, h}
}


// An angle between two vectors.
//
// Used by [DrawArc] and [DrawSector].
// Constructed by [degrees] and [radians].
Angle :: struct {
	_a: f32,
}

// Define an angle in radians where Tau (doubled Pi) is the full circle.
@(require_results)
radians :: proc "contextless" (a: f32) -> Angle {
	return Angle{a}
}

// Define an angle in radians where 360.0 is the full circle.
@(require_results)
degrees :: proc "contextless" (a: f32) -> Angle {
	return Angle{a * math.PI / 180.0}
}

Color :: enum u8 {
	// No color (100% transparency). Default.
	None       = 0,
	// Black color: #1A1C2C.
	Black      = 1,
	// Purple color: #5D275D.
	Purple     = 2,
	// Red color: #B13E53.
	Red        = 3,
	// Orange color: #EF7D57.
	Orange     = 4,
	// Yellow color: #FFCD75.
	Yellow     = 5,
	// Light green color: #A7F070.
	LightGreen = 6,
	// Green color: #38B764.
	Green      = 7,
	// Dark green color: #257179.
	DarkGreen  = 8,
	// Dark blue color: #29366F.
	DarkBlue   = 9,
	// Blue color: #3B5DC9.
	Blue       = 10,
	// Light blue color: #41A6F6.
	LightBlue  = 11,
	// Cyan color: #73EFF7.
	Cyan       = 12,
	// White color: #F4F4F4.
	White      = 13,
	// Light gray color: #94B0C2.
	LightGray  = 14,
	// Gray color: #566C86.
	Gray       = 15,
	// Dark gray color: #333C57.
	DarkGray   = 16,
}

// The RGB value of a color in the palette.
RGB :: struct {
	// Red component
	r: u8,
	// Green component
	g: u8,
	// Blue component
	b: u8,
}

// Construct a new [RGB].
@(require_results)
rgb :: proc "contextless" (r, g, b: u8) -> RGB {
	return RGB{r, g, b}
}

// Style of a shape.
Style :: struct {
	// The color to use to fill the shape.
	fill_color:   Color,

	// The color to use for the shape stroke.
	stroke_color: Color,

	// The width of the shape stroke.
	//
	// If zero, a solid shape without a stroke will be drawn.
	stroke_width: int,
}

// Make [Style] for a solid shape (without stroke).
@(require_results)
solid :: proc "contextless" (c: Color) -> Style {
	return Style{c, Color.None, 0}
}

// Make [Style] for an outlined shape (without fill).
@(require_results)
outlined :: proc "contextless" (c: Color, w: int) -> Style {
	return Style{Color.None, c, w}
}

// The same as [Style] but without a fill color (only stroke color and width).
LineStyle :: struct {
	color: Color,
	width: int,
}

// A shortcut for creating a new [LineStyle].
l :: proc "contextless" (c: Color, w: int) -> LineStyle {
	return LineStyle{c, w}
}

Font :: struct {
	_raw: []byte,
}

Image :: struct {
	_raw: []byte,
}

SubImage :: struct {
	image: Image,
	point: Point,
	size:  Size,
}

@(require_results)
sub_image :: proc "contextless" (i: Image, p: Point, s: Size) -> SubImage {
	return SubImage{i, p, s}
}

// Create a new empty image of the given size.
//
// The given color is used as the transparency color.
// if [Color.None] is given, then the image will not have transparency
// and it will be filled with [Color.Black] by default.
//
// Use [set_canvas] (or [with_canvas]) and the drawing functions
// to fill the newly created image.
@(require_results)
empty_image :: proc(s: Size, transp: Color) -> Image {
	headerSize := 4
	bodySize := s.w * s.h / 2
	t := byte(transp) - 1
	raw := make([]byte, headerSize + bodySize)
	raw[0] = 0x22 // magic number
	raw[1] = byte(s.w) // width
	raw[2] = byte(s.w >> 8) // width
	raw[3] = t // transparency
	if t != 255 && t != 0 {
		b := t | (t << 4)
		for i := headerSize; i < len(raw); i += 1 {
			raw[i] = b
		}
	}
	return Image{raw}
}

// Fill the whole frame with the given color.
clear_screen :: proc "contextless" (c: Color) {
	b_clear_screen(cast(i32)c)
}

// Horizontally flip the image currently rendered on the screen.
//
// Most commonly used together with [set_canvas] to flip images (sprites).
flip_x :: proc "contextless" () {
	b_flip_x()
}

// Vertically flip the image currently rendered on the screen.
//
// Most commonly used together with [set_canvas] to flip images (sprites).
flip_y :: proc "contextless" () {
	b_flip_y()
}

// Set a color value in the palette.
set_color :: proc "contextless" (c: Color, v: RGB) {
	b_set_color(cast(i32)c, cast(i32)v.r, cast(i32)v.g, cast(i32)v.b)
}

// Set all colors in the color palette.
set_palette :: proc "contextless" (colors: [16]RGB) {
	for i in 1 ..= 16 {
		set_color(cast(Color)i, colors[i - 1])
	}
}

// Replace a color on the screen/canvas with another color.
//
// Only affects pixels currently present on the screen.
// Does not affect future drawing operations or the color palette.
replace_color :: proc "contextless" (c1: Color, c2: Color) {
	b_replace_color(cast(i32)c1, cast(i32)c2)
}

// Swap two colors on the screen/canvas.
//
// Only affects pixels currently present on the screen.
// Does not affect future drawing operations or the color palette.
swap_colors :: proc "contextless" (c1: Color, c2: Color) {
	b_swap_colors(cast(i32)c1, cast(i32)c2)
}

// Draw a single point (1 pixel if scaling is 1).
draw_point :: proc "contextless" (p: Point, c: Color) {
	b_draw_point(cast(i32)p.x, cast(i32)p.y, cast(i32)c)
}

// Draw a straight line from point a to point b.
draw_line :: proc "contextless" (a, b: Point, s: LineStyle) {
	b_draw_line(
		cast(i32)a.x,
		cast(i32)a.y,
		cast(i32)b.x,
		cast(i32)b.y,
		cast(i32)s.color,
		cast(i32)s.width,
	)
}


// Draw a rectangle filling the given bounding box.
draw_rect :: proc "contextless" (p: Point, b: Size, s: Style) {
	b_draw_rect(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)b.w,
		cast(i32)b.h,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}


// Draw a rectangle with rounded corners.
draw_rounded_rect :: proc "contextless" (p: Point, b, c: Size, s: Style) {
	b_draw_rounded_rect(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)b.w,
		cast(i32)b.h,
		cast(i32)c.w,
		cast(i32)c.h,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Draw a circle with the given diameter.
draw_circle :: proc "contextless" (p: Point, d: int, s: Style) {
	b_draw_circle(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)d,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Draw an ellipse (oval).
draw_ellipse :: proc "contextless" (p: Point, b: Size, s: Style) {
	b_draw_ellipse(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)b.w,
		cast(i32)b.h,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Draw a triangle.
draw_triangle :: proc "contextless" (a, b, c: Point, s: Style) {
	b_draw_triangle(
		cast(i32)a.x,
		cast(i32)a.y,
		cast(i32)b.x,
		cast(i32)b.y,
		cast(i32)c.x,
		cast(i32)c.y,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Draw an arc.
draw_arc :: proc "contextless" (p: Point, d: int, start, sweep: Angle, s: Style) {
	b_draw_arc(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)d,
		start._a,
		sweep._a,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Draw a sector.
draw_sector :: proc "contextless" (p: Point, d: int, start, sweep: Angle, s: Style) {
	b_draw_sector(
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)d,
		start._a,
		sweep._a,
		cast(i32)s.fill_color,
		cast(i32)s.stroke_color,
		cast(i32)s.stroke_width,
	)
}

// Render text using the given font.
//
// Unlike in the other drawing functions, here [Point] points not to the top-left corner
// but to the baseline start position.
draw_text :: proc "contextless" (t: string, f: Font, p: Point, c: Color) {
	text_ptr := cast(uintptr)raw_data(t)
	raw_ptr := cast(uintptr)raw_data(f._raw)
	b_draw_text(
		text_ptr,
		cast(u32)(len(t)),
		raw_ptr,
		cast(u32)(len(f._raw)),
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)c,
	)
}

// Render a QR code for the given text.
draw_qr :: proc "contextless" (t: string, p: Point, black, white: Color) {
	ptr := cast(uintptr)raw_data(t)
	b_draw_qr(ptr, cast(u32)(len(t)), cast(i32)p.x, cast(i32)p.y, cast(i32)black, cast(i32)white)
}

// Render an image at the given point.
draw_image :: proc "contextless" (i: Image, p: Point) {
	raw_ptr := cast(uintptr)raw_data(i._raw)
	b_draw_image(raw_ptr, cast(u32)(len(i._raw)), cast(i32)p.x, cast(i32)p.y)
}

// Draw a subregion of an image.
//
// Most often used to draw a sprite from a sprite atlas.
draw_sub_image :: proc "contextless" (i: SubImage, p: Point) {
	rawPtr := cast(uintptr)raw_data(i.image._raw)
	b_draw_sub_image(
		rawPtr,
		cast(u32)(len(i.image._raw)),
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)i.point.x,
		cast(i32)i.point.y,
		cast(u32)i.size.w,
		cast(u32)i.size.h,
	)
}

// Tile the given screen area with the provided sub-image.
draw_sub_tile :: proc "contextless" (i: SubImage, p: Point, s: Size) {
	rawPtr := cast(uintptr)raw_data(i.image._raw)
	b_draw_sub_tile(
		rawPtr,
		cast(u32)(len(i.image._raw)),
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)s.w,
		cast(i32)s.h,
		cast(i32)i.point.x,
		cast(i32)i.point.y,
		cast(u32)i.size.w,
		cast(u32)i.size.h,
	)
}

// Fill the given area with the given 9-slice.
//
// A 9-slice is used to tile an area with 9 sub-images: 4 corners,
// 4 edges, and 1 middle segment. It is useful for speech bubbles
// and other stylish boxes.
//
// The whole image is the 9-slice. The sub-image is the center area of the 9-slice.
//
// If the target area is bigger than the 9-slice segments,
// all the segments (except corners) are repeated ("tiled")
// without stretching or mirroring.
draw_nine_slice :: proc "contextless" (i: SubImage, p: Point, s: Size) {
	rawPtr := cast(uintptr)raw_data(i.image._raw)
	b_draw_nine_slice(
		rawPtr,
		cast(u32)(len(i.image._raw)),
		cast(i32)p.x,
		cast(i32)p.y,
		cast(i32)s.w,
		cast(i32)s.h,
		cast(i32)i.point.x,
		cast(i32)i.point.y,
		cast(u32)i.size.w,
		cast(u32)i.size.h,
	)
}

// Run the function with all drawing operations being executed on the canvas.
with_canvas :: proc "contextless" (i: Image, f: proc "contextless" ()) {
	set_canvas(i)
	f()
	unset_canvas()
}

// Set the target image for all subsequent drawing operations.
set_canvas :: proc "contextless" (i: Image) {
	rawPtr := cast(uintptr)raw_data(i._raw)
	b_set_canvas(rawPtr, cast(u32)(len(i._raw)))
}

// Make all subsequent drawing operations target the screen instead of a canvas.
//
// Cancels the effect of [set_canvas].
unset_canvas :: proc "contextless" () {
	b_unset_canvas()
}


// ----------- //
// -- INPUT -- //
// ----------- //
_ :: 0

// The lowest possible value for [Pad.x].
PAD_MIN_X :: -1000
// The lowest possible value for [Pad.y].
PAD_MIN_Y :: -1000
// The highest possible value for [Pad.x].
PAD_MAX_X :: 1000
// The highest possible value for [Pad.y].
PAD_MAX_Y :: 1000

// The minimum X or Y value when converting [Pad] into [DPad8]
// for the direction to be considered pressed.
@(private)
DPAD8_THRESHOLD :: 400

// The minimum X or Y value when converting [Pad] into [DPad4]
// for the direction to be considered pressed.
@(private)
DPAD4_THRESHOLD :: 300


// A finger position on the touch pad.
//
// Both X and Y are somewhere the range between -1000 and 1000 (both ends included).
// The 1000 X is on the right, the 1000 Y is on the top.
Pad :: struct {
	x: int,
	y: int,
}


// 4-directional DPad-like representation of the [Pad].
//
// Constructed with [Pad.DPad4]. Useful for simple games and ports.
// The middle of the pad is a "dead zone" pressing which will not activate any direction.
//
// Implements all the same methods as [DPad8].
DPad4 :: enum u8 {
	None,
	Right,
	Up,
	Left,
	Down,
}

@(require_results)
dpad4 :: proc "contextless" (p: Pad) -> DPad4 {
	x := p.x
	y := p.y
	abs_x := abs(x)
	abs_y := abs(y)
	switch {
	case y > DPAD4_THRESHOLD && y > abs_x:
		return DPad4.Up
	case y < -DPAD4_THRESHOLD && -y > abs_x:
		return DPad4.Down
	case x > DPAD4_THRESHOLD && x > abs_y:
		return DPad4.Right
	case x < -DPAD4_THRESHOLD && -x > abs_y:
		return DPad4.Left
	}
	return DPad4.None
}


// 8-directional DPad-like representation of the [Pad].
//
// Constructed with [Pad.DPad8]. Useful for simple games and ports.
// The middle of the pad is a "dead zone" pressing which will not activate any direction.
//
// Invariant: it's not possible for opposite directions (left and right, or down and up)
// to be active at the same time. However, it's possible for neighboring directions
// (like up and right) to be active at the same time if the player presses a diagonal.
//
// Implements all the same methods as [DPad4].
DPad8 :: struct {
	left:  bool,
	right: bool,
	up:    bool,
	down:  bool,
}

@(require_results)
dpad8 :: proc "contextless" (p: Pad) -> DPad8 {
	return DPad8 {
		left = p.x <= -DPAD8_THRESHOLD,
		right = p.x >= DPAD8_THRESHOLD,
		up = p.y <= -DPAD8_THRESHOLD,
		down = p.y >= DPAD8_THRESHOLD,
	}
}


// State of the buttons.
Buttons :: struct {
	// South. The bottom button, like A on the X-Box controller.
	//
	// Typically used for jump, crawl..
	s: bool,

	// East. The right button, like B on the X-Box controller.
	//
	// Typically used for attack, accept, ok, select, interact, next list item..
	e: bool,

	// West. The left button, like X on the X-Box controller.
	//
	// Typically used for cancel, back, exit, previous list item..
	w: bool,

	// North. The top button, like Y on the X-Box controller.
	//
	// Typically used for alt attack, open inventory, open map, open in-game menu..
	n: bool,
}

// Get the current touch pad state.
//
// The peer can be [COMBINED] or one of the [get_peers].
read_pad :: proc "contextless" (p: Peer) -> (Pad, bool) {
	raw := b_read_pad(cast(u32)(p._raw))
	pressed := raw != 0xffff
	if !pressed {
		return Pad{}, false
	}
	pad := Pad{int(cast(i16)(raw >> 16)), int(cast(i16)raw)}
	return pad, true
}


// Get the currently pressed buttons.
//
// The peer can be [COMBINED] or one of the [get_peers].
@(require_results)
read_buttons :: proc "contextless" (p: Peer) -> Buttons {
	raw := b_read_buttons(cast(u32)p._raw)
	return Buttons {
		s = has_bit_set(raw, 0),
		e = has_bit_set(raw, 1),
		w = has_bit_set(raw, 2),
		n = has_bit_set(raw, 3),
	}
}

// Check if the given u32 value has the given bit set.
@(private)
has_bit_set :: proc "contextless" (val: u32, bit: uint) -> bool {
	return (val >> bit) & 0b1 != 0
}


// --------- //
// -- NET -- //
// -------- //
_ :: 0


// The peer ID.
//
// Can be obtained by getting the list of [Peers] using [get_peers]
// and then iterating over it.
Peer :: struct {
	_raw: u8,
}

// A combination of all connected peers.
//
// Can be passed in functions like [read_pad] and [read_buttons]
// to get the COMBINED input of all peers.
//
// Useful for single-player games that want in multiplayer to handle
// inputs from all devices as one input.
COMBINED :: Peer{0xff}

// The peer representing the current device.
//
// Can be compared to [Peer] (using [is_me]) or used to [get_settings].
//
// **IMPORTANT:** Using this type may cause state drift between device in multiplayer.
// See [the docs] for more info.
//
// [the docs]: https://docs.fireflyzero.com/dev/net/
Me :: struct {
	_raw: u8,
}

// Check if the given [Peer] represents the current device.
@(require_results)
is_me :: proc "contextless" (me: Me, p: Peer) -> bool {
	return me._raw == p._raw
}

// The list of peers online.
//
// Can be obtained using [get_peers].
Peers :: [dynamic; 32]Peer

// Stash is a serialized binary state of the app that you want to persist
// between app runs and to be available in multiplayer.
//
// For single-player purposes, you can save data in a regular file
// using [dump_file]. File saved that way can be bigger (and you can create lots of them)
// but it cannot be accessed in multiplayer.
//
// It's your job to serialize data into a binary stash and later parse it.
// Stash can be saved using [save_stash] and later read using [load_stash].
Stash :: []byte

// Get the peer corresponding to the local device.
@(require_results)
get_me :: proc "contextless" () -> Me {
	return Me{cast(u8)(b_get_me())}
}

// Get the list of peers that are currently online.
//
// Includes the local device.
//
// It can be used to detect if multiplayer is active:
// if there is more than 1 peer, you're playing with friends.
@(require_results)
get_peers :: proc "contextless" () -> Peers {
	peers := b_get_peers()
	res: [dynamic; 32]Peer
	for peerID in 0 ..< cast(u8)32 {
		peer := Peer{peerID}
		if peers >> peer._raw & 1 != 0 {
			append(&res, peer)
		}
	}
	return res
}

// Save the given [Stash].
//
// When called, the stash for the given peer will be stored in RAM.
// Calling [load_stash] for the same peer will return that stash.
// On exit, the runtime will persist the stash in FS.
// Next time the app starts, calling [load_stash] will restore the stash
// saved earlier.
save_stash :: proc "contextless" (p: Peer, b: Stash) {
	ptr := cast(uintptr)raw_data(b)
	b_save_stash(cast(u32)(p._raw), ptr, cast(u32)(len(b)))
}

// Load [Stash] saved earlier (in this or previous run) by [save_stash].
//
// The buffer should be big enough to fit the stash.
// If it's not, the stash will be truncated.
// If there is no stash or it's empty, nil is returned.
load_stash :: proc "contextless" (p: Peer, buf: []byte) -> Stash {
	ptr := cast(uintptr)raw_data(buf)
	size := b_load_stash(cast(u32)(p._raw), ptr, cast(u32)(len(buf)))
	if size == 0 {
		return nil
	}
	return buf[:size]
}

// ----------- //
// -- STATS -- //
// ----------- //
_ :: 0


// A badge (aka achievement) ID.
Badge :: distinct u8

// A board (aka score board / leader board) ID.
Board :: distinct u8

Progress :: struct {
	// How many points the player already has.
	done: u16,
	// How many points the player needs to earn the badge.
	goal: u16,
}

// Get the progress of earning the badge.
@(require_results)
get_progress :: proc "contextless" (p: Peer, b: Badge) -> Progress {
	return add_progress(p, b, 0)
}

// Add the given value to the progress for the badge.
//
// May be negative if you want to decrease the progress.
// If zero, does not change the progress.
//
// If the Peer is [COMBINED], the progress is added to every peer
// and the returned value is the lowest progress.
add_progress :: proc "contextless" (p: Peer, b: Badge, v: i16) -> Progress {
	r := b_add_progress(cast(u32)(p._raw), cast(u32)b, cast(i32)v)
	return Progress{done = cast(u16)(r >> 16), goal = cast(u16)r}
}

// Get the personal best of the player.
@(require_results)
get_score :: proc "contextless" (p: Peer, b: Board) -> i16 {
	return add_score(p, b, 0)
}

// Add the given score to the board.
//
// May be negative if you want the lower scores
// to rank higher. Zero value is not added to the board.
//
// If the Peer is [COMBINED], the score is added for every peer
// and the returned value is the lowest of their best scores.
add_score :: proc "contextless" (p: Peer, b: Board, v: i16) -> i16 {
	s := b_add_score(cast(u32)(p._raw), cast(u32)b, cast(i32)v)
	return cast(i16)s
}


// -------- //
// -- FS -- //
// -------- //
_ :: 0


// A file loaded from the filesystem.
File :: struct {
	// Binary file content.
	//
	// File is an opaque type: you can deconstruct it into an opaque asset
	// (image, font, etc) or into raw bytes but you cannot construct it.
	// The goal is to prevent it from being used to construct fonts, images,
	// and other assets. The format of assets can be changed at any time,
	// so manual construction would be unsafe between releases.
	_raw: []byte,
}

@(require_results)
image :: proc "contextless" (f: File) -> Image {
	return Image{f._raw}
}

@(require_results)
font :: proc "contextless" (f: File) -> Font {
	return Font{f._raw}
}

// Load the file into the given buffer.
//
// Non-allocating version of [load_file_buf].
//
// It will first lookup file in the app's ROM directory and then check
// the app writable data directory.
//
// If the file does not exist, the Raw value of the returned File will be nil.
//
// The second argument is the buffer in which the file should be loaded.
// If the buffer is smaller than the file content, it gets cut.
load_file :: proc "contextless" (path: string, buf: []byte) -> File {
	pathPtr := cast(uintptr)raw_data(path)
	bufPtr := cast(uintptr)raw_data(buf)
	fileSize := b_load_file(pathPtr, cast(u32)(len(path)), bufPtr, cast(u32)(len(buf)))
	if fileSize == 0 {
		return File{nil}
	}
	return File{buf[:fileSize]}
}

// Allocate a new buffer and load the file into it.
//
// Allocating version of [load_file].
//
// It will first lookup file in the app's ROM directory and then check
// the app writable data directory.
//
// If the file does not exist, the Raw value of the returned File will be nil.
@(require_results)
load_file_buf :: proc(path: string) -> File {
	pathPtr := cast(uintptr)raw_data(path)
	fileSize := b_get_file_size(pathPtr, cast(u32)(len(path)))
	if fileSize == 0 {
		return File{nil}
	}
	buf := make([]byte, fileSize)
	bufPtr := cast(uintptr)raw_data(buf)
	b_load_file(pathPtr, cast(u32)(len(path)), bufPtr, cast(u32)(len(buf)))
	return File{buf}
}

// Check if the given file exists.
@(require_results)
file_exists :: proc "contextless" (path: string) -> bool {
	return get_file_size(path) != 0
}

// Get size (in bytes) of the given file.
@(require_results)
get_file_size :: proc "contextless" (path: string) -> int {
	pathPtr := cast(uintptr)raw_data(path)
	size := b_get_file_size(pathPtr, cast(u32)(len(path)))
	return int(size)
}

// Write a file into the app data dir.
dump_file :: proc "contextless" (path: string, raw: []byte) {
	pathPtr := cast(uintptr)raw_data(path)
	rawPtr := cast(uintptr)raw_data(raw)
	b_dump_file(pathPtr, cast(u32)(len(path)), rawPtr, cast(u32)(len(raw)))
}

// Remove a file from the app data dir.
remove_file :: proc "contextless" (path: string) {
	pathPtr := cast(uintptr)raw_data(path)
	b_remove_file(pathPtr, cast(u32)(len(path)))
}


// ---------- //
// -- MENU -- //
// ---------- //
_ :: 0

// Add a custom item on the app menu.
//
// The `i` index is the value passed into the `handle_menu` callback
// when the menu item is selected by the user.
// Its value doesn't have to be unique or continious.
add_menu_item :: proc "contextless" (idx: u32, text: string) {
	textPtr := cast(uintptr)raw_data(text)
	b_add_menu_item(idx, textPtr, cast(u32)(len(text)))
}

// Remove a custom menu item with the given index.
remove_menu_item :: proc "contextless" (idx: u32) {
	b_remove_menu_item(idx)
}

// Open the app menu.
//
// It will be opened before the next update.
// The current update and then render will proceed as planned.
open_menu :: proc "contextless" () {
	b_open_menu()
}

// ---------- //
// -- MISC -- //
// ---------- //
_ :: 0


// Language codes supported by the runtime.
//
// English goes first, Toki Pona goes last,
// everything else in between is alphabetically sorted.
Language :: enum u16 {
	English   = 0x656e, // en 🇬🇧 💂
	Dutch     = 0x6e6c, // nl 🇳🇱 🧀
	French    = 0x6672, // fr 🇫🇷 🥐
	German    = 0x6465, // de 🇩🇪 🥨
	Italian   = 0x6974, // it 🇮🇹 🍕
	Polish    = 0x706c, // pl 🇵🇱 🥟
	Romanian  = 0x726f, // ro 🇷🇴 🧛
	Russian   = 0x7275, // ru 🇷🇺 🪆
	Spanish   = 0x6573, // es 🇪🇸 🐂
	Swedish   = 0x7376, // sv 🇸🇪 ❄️
	Turkish   = 0x7472, // tr 🇹🇷 🕌
	Ukrainian = 0x756b, // uk 🇺🇦 ✊
	TokiPona  = 0x7470, // tp 🇨🇦 🙂
}

Theme :: struct {
	id:        u8,
	// The main color of text and boxes.
	primary:   Color,
	// The color of disable options, muted text, etc.
	secondary: Color,
	// The color of important elements, active options, etc.
	accent:    Color,
	// The background color, the most contrast color to primary.
	bg:        Color,
}

Settings :: struct {
	// The preferred color scheme of the player.
	theme:           Theme,

	// The configured interface language.
	language:        Language,

	// If true, the screen is rotated 180 degrees.
	//
	// In other words, the player holds the device upside-down.
	// The touchpad is now on the right and the buttons are on the left.
	rotate_screen:   bool,

	// The player has photosensitivity. The app should avoid any rapid flashes.
	reduce_flashing: bool,

	// The player wants increased contrast for colors.
	//
	// If set, the black and white colors in the default
	// palette are adjusted automatically. All other colors
	// in the default palette or all colors in a custom palette
	// should be adjusted by the app.
	contrast:        bool,

	// If true, the player wants to see easter eggs, holiday effects, and weird jokes.
	easter_eggs:     bool,
}

Duration :: struct {
	// Microseconds.
	us: i64,
}

// Log a debug message.
log_debug :: proc "contextless" (t: string) {
	ptr := cast(uintptr)raw_data(t)
	b_log_debug(ptr, cast(u32)(len(t)))
}

// Log an error message.
log_error :: proc "contextless" (t: string) {
	ptr := cast(uintptr)raw_data(t)
	b_log_error(ptr, cast(u32)(len(t)))
}

// Set the seed used to generate random values.
set_seed :: proc "contextless" (seed: u32) {
	b_set_seed(seed)
}

// Get a random value.
@(require_results)
get_random :: proc "contextless" () -> u32 {
	return b_get_random()
}

// Get the time passed since the app was started.
@(require_results)
get_time :: proc "contextless" () -> Duration {
	return Duration{us = b_get_time()}
}

// Get human-readable name of the given peer.
//
// Non-allocating version of [get_name_buf].
get_name :: proc "contextless" (p: Peer, buf: string) -> string {
	ptr := cast(uintptr)raw_data(buf)
	length := b_get_name(u32(p._raw), ptr)
	return buf[:length]
}

// Get human-readable name of the given peer.
//
// Allocating version of [get_name].
@(require_results)
get_name_buf :: proc(p: Peer) -> string {
	buf := [16]byte{}
	ptr := cast(uintptr)raw_data(&buf)
	length := b_get_name(u32(p._raw), ptr)
	return strings.string_from_ptr(&buf[0], cast(int)length)
}

AnyPeer :: union #no_nil {
	Peer,
	Me,
}

// Get the peer's system settings.
//
// IMPORTANT: This is the only function that accepts as input not only [Peer]
// but also [Me], which might lead to a state drift if used incorrectly.
// See [the docs] for more info.
//
// [the docs]: https://docs.fireflyzero.com/dev/net/
@(require_results)
get_settings :: proc "contextless" (p: AnyPeer) -> Settings {
	peer_id: u8 = 0
	switch peer in p {
	case Peer:
		peer_id = peer._raw
	case Me:
		peer_id = peer._raw
	}
	raw := b_get_settings(cast(u32)(peer_id))
	code := cast(u16)(raw >> 8) | cast(u16)raw
	language := Language(code)
	flags := raw >> 16
	themeRaw := raw >> 32
	theme := Theme {
		id        = cast(u8)themeRaw,
		primary   = parse_color(themeRaw >> 20),
		secondary = parse_color(themeRaw >> 16),
		accent    = parse_color(themeRaw >> 12),
		bg        = parse_color(themeRaw >> 8),
	}
	return Settings {
		theme = theme,
		language = language,
		rotate_screen = (flags & 0b0001) != 0,
		reduce_flashing = (flags & 0b0010) != 0,
		contrast = (flags & 0b0100) != 0,
		easter_eggs = (flags & 0b1000) != 0,
	}
}

@(private)
@(require_results)
parse_color :: proc "contextless" (c: u64) -> Color {
	return cast(Color)(c & 0xf + 1)
}

// Exit the app after the current update is finished.
quit :: proc "contextless" () {
	b_quit()
}

// Restart the app.
restart :: proc "contextless" () {
	b_restart()
}


// -------------- //
// -- BINDINGS -- //
// -------------- //


foreign import "graphics"
foreign import "input"
foreign import "net"
foreign import "stats"
foreign import "fs"
foreign import "menu"
foreign import "misc"

@(private)
@(default_calling_convention = "contextless")
foreign graphics {
	@(link_name = "clear_screen")
	b_clear_screen :: proc "contextless" (c: i32) ---
	@(link_name = "flip_x")
	b_flip_x :: proc "contextless" () ---
	@(link_name = "flip_y")
	b_flip_y :: proc "contextless" () ---
	@(link_name = "set_color")
	b_set_color :: proc "contextless" (c, r, g, b: i32) ---
	@(link_name = "replace_color")
	b_replace_color :: proc "contextless" (c1, c2: i32) ---
	@(link_name = "swap_colors")
	b_swap_colors :: proc "contextless" (c1, c2: i32) ---
	@(link_name = "draw_point")
	b_draw_point :: proc "contextless" (x, y, c: i32) ---
	@(link_name = "draw_line")
	b_draw_line :: proc "contextless" (x1, y1, x2, y2, c, sw: i32) ---
	@(link_name = "draw_rect")
	b_draw_rect :: proc "contextless" (x, y, w, h, fc, sc, sw: i32) ---
	@(link_name = "draw_rounded_rect")
	b_draw_rounded_rect :: proc "contextless" (x, y, w, h, cw, ch, fc, sc, sw: i32) ---
	@(link_name = "draw_circle")
	b_draw_circle :: proc "contextless" (x, y, d, fc, sc, sw: i32) ---
	@(link_name = "draw_ellipse")
	b_draw_ellipse :: proc "contextless" (x, y, w, h, fc, sc, sw: i32) ---
	@(link_name = "draw_triangle")
	b_draw_triangle :: proc "contextless" (x1, y1, x2, y2, x3, y3, fc, sc, sw: i32) ---
	@(link_name = "draw_arc")
	b_draw_arc :: proc "contextless" (x, y, d: i32, ast, asw: f32, fc, sc, sw: i32) ---
	@(link_name = "draw_sector")
	b_draw_sector :: proc "contextless" (x, y, d: i32, ast, asw: f32, fc, sc, sw: i32) ---
	@(link_name = "draw_text")
	b_draw_text :: proc "contextless" (textPtr: uintptr, textLen: u32, fontPtr: uintptr, fontLen: u32, x, y, color: i32) ---
	@(link_name = "draw_qr")
	b_draw_qr :: proc "contextless" (textPtr: uintptr, textLen: u32, x, y, black, white: i32) ---
	@(link_name = "draw_image")
	b_draw_image :: proc "contextless" (ptr: uintptr, size: u32, x, y: i32) ---
	@(link_name = "draw_sub_image")
	b_draw_sub_image :: proc "contextless" (ptr: uintptr, size: u32, x, y, subX, subY: i32, subWidth, subHeight: u32) ---
	@(link_name = "draw_sub_tile")
	b_draw_sub_tile :: proc "contextless" (ptr: uintptr, size: u32, x, y, w, h, subX, subY: i32, subWidth, subHeight: u32) ---
	@(link_name = "draw_nine_slice")
	b_draw_nine_slice :: proc "contextless" (ptr: uintptr, size: u32, x, y, w, h, subX, subY: i32, subWidth, subHeight: u32) ---
	@(link_name = "set_canvas")
	b_set_canvas :: proc "contextless" (ptr: uintptr, size: u32) ---
	@(link_name = "unset_canvas")
	b_unset_canvas :: proc "contextless" () ---
}

@(private)
@(default_calling_convention = "contextless")
foreign input {
	@(link_name = "read_pad")
	b_read_pad :: proc "contextless" (player: u32) -> i32 ---
	@(link_name = "read_buttons")
	b_read_buttons :: proc "contextless" (player: u32) -> u32 ---
}

@(private)
@(default_calling_convention = "contextless")
foreign fs {
	@(link_name = "get_file_size")
	b_get_file_size :: proc "contextless" (pathPtr: uintptr, pathLen: u32) -> u32 ---
	@(link_name = "load_file")
	b_load_file :: proc "contextless" (pathPtr: uintptr, pathLen: u32, bufPtr: uintptr, bufLen: u32) -> u32 ---
	@(link_name = "dump_file")
	b_dump_file :: proc "contextless" (pathPtr: uintptr, pathLen: u32, bufPtr: uintptr, bufLen: u32) -> u32 ---
	@(link_name = "remove_file")
	b_remove_file :: proc "contextless" (pathPtr: uintptr, pathLen: u32) ---
}

@(private)
@(default_calling_convention = "contextless")
foreign net {
	@(link_name = "get_me")
	b_get_me :: proc "contextless" () -> u32 ---
	@(link_name = "get_peers")
	b_get_peers :: proc "contextless" () -> u32 ---
	@(link_name = "save_stash")
	b_save_stash :: proc "contextless" (peerID: u32, bufPtr: uintptr, bufLen: u32) ---
	@(link_name = "load_stash")
	b_load_stash :: proc "contextless" (peerID: u32, bufPtr: uintptr, bufLen: u32) -> u32 ---
}

@(private)
@(default_calling_convention = "contextless")
foreign stats {
	@(link_name = "add_progress")
	b_add_progress :: proc "contextless" (peerID, badgeID: u32, val: i32) -> u32 ---
	@(link_name = "add_score")
	b_add_score :: proc "contextless" (peerID, boardID: u32, val: i32) -> i32 ---
}

@(private)
@(default_calling_convention = "contextless")
foreign menu {
	@(link_name = "add_menu_item")
	b_add_menu_item :: proc "contextless" (idx: u32, ptr: uintptr, size: u32) ---
	@(link_name = "remove_menu_item")
	b_remove_menu_item :: proc "contextless" (idx: u32) ---
	@(link_name = "open_menu")
	b_open_menu :: proc "contextless" () ---
}

@(private)
@(default_calling_convention = "contextless")
foreign misc {
	@(link_name = "log_debug")
	b_log_debug :: proc "contextless" (ptr: uintptr, size: u32) ---
	@(link_name = "log_error")
	b_log_error :: proc "contextless" (ptr: uintptr, size: u32) ---
	@(link_name = "set_seed")
	b_set_seed :: proc "contextless" (seed: u32) ---
	@(link_name = "get_random")
	b_get_random :: proc "contextless" () -> u32 ---
	@(link_name = "get_time")
	b_get_time :: proc "contextless" () -> i64 ---
	@(link_name = "get_name")
	b_get_name :: proc "contextless" (index: u32, ptr: uintptr) -> u32 ---
	@(link_name = "get_settings")
	b_get_settings :: proc "contextless" (index: u32) -> u64 ---
	@(link_name = "restart")
	b_restart :: proc "contextless" () ---
	@(link_name = "quit")
	b_quit :: proc "contextless" () ---
}

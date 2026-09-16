/// move and transition level, if there is new one at this position
/// (GridVania world layout only)

var r = 0;
r += keyboard_check(vk_right) ? 1 : 0;
r -= keyboard_check(vk_left) ? 1 : 0;
var d = 0;
d += keyboard_check(vk_down) ? 1 : 0;
d -= keyboard_check(vk_up) ? 1 : 0;

x += 5 * r;
y += 5 * d;

if (keyboard_check_pressed(vk_space)) {
	var p = instance_place(x, y, oLDtkTestDoor);
	if (p != noone) {
		p.warpPlayer();
		exit;
	}
	else {
		//show_debug_message("no door");
	}
}

var lev = LDtkLevelAtPosition(x, y);

if (lev != undefined && lev != global.__ldtk_config.level_name) {
	var translate = LDtkGetLevelTranslation(global.__ldtk_config.level_name, lev);
	x += translate.dx;
	y += translate.dy;
	
	LDtkLoadLevel(lev);
}

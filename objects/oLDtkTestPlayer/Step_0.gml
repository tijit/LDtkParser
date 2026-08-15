var r = 0;
r += keyboard_check(vk_right) ? 1 : 0;
r -= keyboard_check(vk_left) ? 1 : 0;
var d = 0;
d += keyboard_check(vk_down) ? 1 : 0;
d -= keyboard_check(vk_up) ? 1 : 0;

x += 6 * r;
y += 6 * d;

if (keyboard_check_pressed(vk_space)) {
	var p = instance_place(x, y, oLDtkTestDoor);
	if (p != noone) {
		if (!is_struct(p.destination)) {
			with (p.destination) {
				spawnPlayer();
			}
		}
		else {
			LDtkLoadLevel(p.destination);
		}
		exit;
	}
	else {
		show_debug_message("no door");
	}
}

var lev = LDtkLevelAtPosition(x, y);

if (lev != undefined && lev != global.__ldtk_config.level_name) {
	var translate = LDtkGetLevelTranslation(global.__ldtk_config.level_name, lev);
	x += translate.dx;
	y += translate.dy;
	
	LDtkLoadLevel(lev);
}

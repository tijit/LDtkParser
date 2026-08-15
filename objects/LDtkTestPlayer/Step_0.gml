var r = 0;
r += keyboard_check(vk_right) ? 1 : 0;
r -= keyboard_check(vk_left) ? 1 : 0;
var d = 0;
d += keyboard_check(vk_down) ? 1 : 0;
d -= keyboard_check(vk_up) ? 1 : 0;

x += 8 * r;
y += 8 * d;

var lev = LDtkLevelAtPosition(x, y);

if (lev != global.__ldtk_config.level_name) {
	LDtkLoadLevel(lev);
}

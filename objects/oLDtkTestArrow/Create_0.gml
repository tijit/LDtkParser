xto = x;
yto = y;

if (target != noone) {
	if (!is_struct(target)) {
		// its an instance
		xto = target.x;
		yto = target.y;
	}
	else {
		// its a temporary struct
		xto = target.x;
		yto = target.y;
	}
}

xto = x;
yto = y;

//if (!instance_exists(oLDtkTestPlayer)) {
	//instance_create_layer(x, y, "Instances", oLDtkTestPlayer);
//}

if (target != noone) {
	if (!is_struct(target)) {
		xto = target.x;
		yto = target.y;
	}
	else {
		
	}
}
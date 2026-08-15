spawnPlayer = function() {
	with (oLDtkTestPlayer) {
		x = other.x + 16;
		y = other.y + 16;
	}
};

warpPlayer = function() {
	if (!is_struct(destination)) {
		with (destination) {
			spawnPlayer();
		}
	}
	else {
		LDtkLoadLevel(destination);
	}
};

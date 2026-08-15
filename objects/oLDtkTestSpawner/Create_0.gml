spawnPlayer = function() {
	with (oLDtkTestPlayer) {
		x = other.x;
		y = other.y;
	}
};

if (!instance_exists(oLDtkTestPlayer)) {
	instance_create_layer(0, 0, "Instances", oLDtkTestPlayer);
	spawnPlayer();
}

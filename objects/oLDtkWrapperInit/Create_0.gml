LDtkMappings({
	layers: {
		Tiles: "PlaceholderTiles", // now "Tiles" layer in LDtk = "PlaceholderTiles" layer in GM
        AutoLayerTest: "tiles_a",
        IntGrid_layer_OG: "tiles_i",
        Sky: "tiles_s",
	},
	enums: {
		TestEnum: {
			//First: "First", // first is undefined, should just return the name
			Second: "This is second",
			Third: 3
		}
	},
	tilesets: {
		PlaceholderTiles: "tTiles",
        Cavernas_by_Adam_Saltsman: "tTest",
	}
});

LDtkConfig({
	file: "WrapperTests.ldtk",
	level_name: "Level_0"
})

// load once to init some data
LDtkLoad("nothingmapthatdoesnotexist");

//LDtkLoadLevel("Level_0");
LDtkLoadLevel(0);

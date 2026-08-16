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
	fname: "WrapperTests.ldtk",
	path_live: $"{filename_dir(GM_project_filename)}\\datafiles\\",
	path_build: "",
	
	level_name: "Level_0",
});

// __LDtkDeepInheritVariables does not cover functions
with (global.__ldtk_config) {
	update_file = function() {
		if (LDTK_LIVE == 1) {
			file = path_live + fname;
		}
		else {
			file = path_build + fname;
		}
		show_debug_message($"ldtk file path: {file}");
	};
}

global.__ldtk_config.update_file();

show_debug_message($"ldtk file path: {global.__ldtk_config.file}");

// load once to init some data
// there is probably a better way of doing this
LDtkLoad("__nothingmapthatdoesnotexist__");

//LDtkLoadLevel("Level_0");
LDtkLoadLevel(0);

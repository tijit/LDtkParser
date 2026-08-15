// 

LDtkBuildWorldCoordinateMatrix();

var name = global.__ldtk_config.level_name;
var lev = global.ldtk_world_info.level[$ name];

var w = lev.width;
var h = lev.height;

room_set_width(rLDtkWrapperGame, w);
room_set_height(rLDtkWrapperGame, h);

room_goto(rLDtkWrapperGame);

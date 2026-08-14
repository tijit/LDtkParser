/// @param {any} key a (string) level name, iid, or (integer) array index
function loadLevel(key) {
	var info = global.ldtk_world_info;
	
	var name = undefined;
	
	if (is_real(key)) {
		if (key >= 0 && key < array_length(info.level_name_array)) {
			name = info.level_name_array[key];
		}
	}
	else if (is_string(key)) {
		if (info.level[$ key] != undefined) {
			name = key;
		}
		else if (info.level_name_map[$ key] != undefined) {
			name = info.level_name_map[$ key];
		}
	}
	
	if (name == undefined) {
		__LDtkTrace($"level does not exist: {key}");
		return;
	}
	
	global.__ldtk_config.level_name = name;
	room_goto(rLDtkLoader);
}

/// @desc retrieve level name at (px,py) or undefined
function levelAtPositionRoomRelative(px, py) {
	var w = global.ldtk_world_info.level[$ global.__ldtk_config.level_name];
	return levelAtPosition(px - w.world.x, py - w.world.y);
}

function levelAtPosition(px, py) {
	static coords = __LDtk_world_coords();
	
	var xx = px div coords.gw - coords.xmin;
	var yy = py div coords.gh - coords.ymin;
	
	var ind = undefined;
	
	// this is super lazy but easier than checking array sizes
	try {
		ind = coords.levelPositionMatrix[xx][yy];
	}
	catch (e) {
	}
	
	if (ind != undefined) {
		return global.ldtk_world_info.level_name_array[ind];
	}
	
	return undefined;
}

function buildLevelNameMap(_forceReload = false) {
	static built = false;
	
	if (built || !_forceReload) return;
	built = true;
	
	var ldtk;
	
	var fname = global.__ldtk_config.file;
	try {
		var buffer = buffer_load(fname);
		var json = buffer_read(buffer, buffer_string);
		buffer_delete(buffer);
		
		ldtk = json_parse(json);
	}
	catch (e) {
		throw $"error loading file: {fname}";
	}
	
	global.ldtk_world_info.level_name_map = {};
	global.ldtk_world_info.level_name_array = [];
	for(var i = 0; i < array_length(ldtk.levels); ++i) {
		var _level = ldtk.levels[i]
		var _level_name = _level.identifier
		
		var _level_iid = _level.iid;
		global.ldtk_world_info.level_name_map[$ _level_iid] = _level_name;
		global.ldtk_world_info.level_name_array[i] = _level_name;
	}
}

function buildWorldCoordinateMatrix(_forceReload = false) {
	static coords = __LDtk_world_coords();
	static built = false;
	
	// set force reload true if live reloading
	if (built && !_forceReload) return;
	
	built = true;
	
	var fname = global.__ldtk_config.file;
	
	var ldtk;
	
	try {
		var buffer = buffer_load(fname);
		var json = buffer_read(buffer, buffer_string);
		buffer_delete(buffer);
		
		ldtk = json_parse(json);
	}
	catch (e) {
		throw $"error loading file: {fname}";
	}
	
	var gw = ldtk.worldGridWidth;
	var gh = ldtk.worldGridHeight;
	
	coords.gw = gw;
	coords.gh = gh;
	
	var levels = ldtk.levels;
	var nlevels = array_length(levels);
	
	var x0 =  999999;
	var y0 =  999999;
	var x1 = -999999;
	var y1 = -999999;
	
	for (var i = 0; i < nlevels; i++) {
		var lev = levels[i];
		x0 = min(lev.worldX, x0);
		y0 = min(lev.worldY, y0);
		x1 = max(lev.worldX + lev.pxWid, x1);
		y1 = max(lev.worldY + lev.pxHei, y1);
		
		global.ldtk_world_info.level[$ lev.identifier] ??= {};
		var info = global.ldtk_world_info.level[$ lev.identifier];
		info.world.x = lev.worldX;
		info.world.y = lev.worldY;
		info.world.width = x1-x0;
		info.world.height = y1-y0;
		
		
	}
	
	x0 = x0 div gw;
	x1 = x1 div gw;
	y0 = y0 div gh;
	y1 = y1 div gh;
	
	var w = (x1 - x0);
	var h = (y1 - y0);
	
	coords.xmin = x0;
	coords.xmax = x1;
	coords.width = w;
	coords.ymin = y0;
	coords.ymax = y1;
	coords.height = h;
	
	var arr = [ ];
	repeat(w) array_push(arr, array_create(h, -1));
	
	for (var i = 0; i < nlevels; i++) {
		var lev = levels[i];
		var xx = lev.worldX div gw - x0; repeat(lev.pxWid div gw) {
			var yy = lev.worldY div gh - y0; repeat(lev.pxHei div gh) {
				arr[xx][yy] = i;
			}
		}
	}
	
	coords.levelPositionMatrix = arr;
}


function __LDtk_world_coords() {
	static dat = {};
	return dat;
}

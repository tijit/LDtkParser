/// @param {any} key a (string) level name, (string) iid, (integer) array index, (struct) destination {levelIid, entityIid}
function LDtkLoadLevel(key) {
	var info = global.ldtk_world_info;
	
	var name = undefined;
	
	if (is_string(key)) {
		if (info.level[$ key] != undefined) {
			// string level name
			name = key;
		}
		else if (info.level_name_map[? key] != undefined) {
			// string iid
			name = info.level_name_map[? key];
		}
	}
	else if (is_real(key)) {
		if (key >= 0 && key < array_length(info.level_name_array)) {
			// array index
			name = info.level_name_array[key];
		}
	}
	else if (is_struct(key)) {
		// destination struct {levelIid, entityIid}
		name = info.level_name_map[? key.levelIid];
		global.ldtk_world_info.spawn_entity = key.entityIid;
	}
	
	if (name == undefined) {
		__LDtkTrace($"level does not exist: {key}");
		return;
	}
	
	global.__ldtk_config.level_name = name;
	room_goto(rLDtkWrapperGame);
}

/// (room-relative) retrieve level name at (px,py) or undefined
/// note: currently only designed to work without different level "depths"
/// and with "GridVania" layout - will crash on LinearHor/Ver or Free world layouts
function LDtkLevelAtPosition(px, py) {
	var lev_info = global.ldtk_world_info.level[$ global.__ldtk_config.level_name];
	return LDtkLevelAtPositionAbsolute(px + lev_info.x, py + lev_info.y);
}

function LDtkLevelAtPositionAbsolute(px, py) {
	static coords = __LDtk_world_coords();
	
	var xx = floor(px / coords.gw) - coords.xmin;
	var yy = floor(py / coords.gh) - coords.ymin;
	
	var ind = undefined;
	
	if (xx >= 0 && xx < array_length(coords.levelPositionMatrix)) {
		if (yy >= 0 && yy < array_length(coords.levelPositionMatrix[xx])) {
			ind = coords.levelPositionMatrix[xx][yy];
		}
	}
	
	ind ??= -1;
	
	if (ind != -1) {
		return global.ldtk_world_info.level_name_array[ind];
	}
	
	return undefined;
}

/// @desc get translation between two levels as struct {dx, dy}
/// @param {any*} lev0 string name
/// @param {any*} lev1 
/// @returns {struct}
function LDtkGetLevelTranslation(lev0, lev1) {
	var x0 = global.ldtk_world_info.level[$ lev0].x;
	var y0 = global.ldtk_world_info.level[$ lev0].y;
	
	var x1 = global.ldtk_world_info.level[$ lev1].x;
	var y1 = global.ldtk_world_info.level[$ lev1].y;
	
	return {
		dx: x0-x1,
		dy: y0-y1,
	}
}

function LDtkBuildLevelNameMap(_forceReload = false, _ldtkMapData = undefined) {
	static built = false;
	
	if (built && !_forceReload) return;
	built = true;
	
	var ldtk;
	
	// ldtk map data can be passed in as an argument or just loaded from file
	if (_ldtkMapData != undefined) {
		ldtk = _ldtkMapData;
	}
	else {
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
	}
	
	var info = global.ldtk_world_info;
	info.level_name_map ??= ds_map_create();
	ds_map_clear(info.level_name_map);
	array_resize(info.level_name_array, 0);
	for(var i = 0; i < array_length(ldtk.levels); ++i) {
		var _level = ldtk.levels[i]
		var _level_name = _level.identifier
		
		var _level_iid = _level.iid;
		info.level_name_map[? _level_iid] = _level_name;
		info.level_name_array[i] = _level_name;
	}
}

function LDtkBuildWorldCoordinateMatrix(_forceReload = false, _ldtkMapData = undefined) {
	static coords = __LDtk_world_coords();
	static built = false;
	
	// set force reload true if live reloading
	if (built && !_forceReload) return;
	
	built = true;
	
	var ldtk;
	
	// ldtk map data can be passed in as an argument or just loaded from file
	if (_ldtkMapData != undefined) {
		ldtk = _ldtkMapData;
	}
	else {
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
	}
	
	if (ldtk.worldLayout != "GridVania") {
		// there are no grid-based "coordinates" to build,
		// as the levels are either a flat list (in which case it may crash)
		// or "Free" - do not conform to a grid, in which case this is still doable
		// but requires a different method and will not be accurate
		__LDtkTrace($"world layout is {ldtk.worldLayout}! - cannot use automatic level transitions");
		// if i let this run and do nothing at least it doesnt crash
		//return;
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
		var lev_info = global.ldtk_world_info.level[$ lev.identifier];
		lev_info.x = lev.worldX;
		lev_info.y = lev.worldY;
		lev_info.width = x1-x0;
		lev_info.height = y1-y0;
	}
	
	x0 = floor(x0 / gw);
	x1 = floor(x1 / gw);
	y0 = floor(y0 / gh);
	y1 = floor(y1 / gh);
	
	var w = (x1 - x0);
	var h = (y1 - y0);
	
	coords.xmin = x0;
	coords.xmax = x1;
	coords.width = w;
	
	coords.ymin = y0;
	coords.ymax = y1;
	coords.height = h;
	
	__LDtkTrace($"level matrix dimensions: ({x0},{y0}) -> ({x1},{y1})");
	
	var arr = [ ];
	repeat(w) array_push(arr, array_create(h, -1));
	
	for (var i = 0; i < nlevels; i++) {
		var lev = levels[i];
		var xx = floor(lev.worldX / gw) - x0; repeat(lev.pxWid div gw) {
			var yy = floor(lev.worldY / gh) - y0; repeat(lev.pxHei div gh) {
				arr[xx][yy] = i;
				yy++;
			}
			xx++;
		}
	}
	
	coords.levelPositionMatrix = arr;
	var str = string(arr);
	str = string_replace_all(str, "[ [", "[");
	str = string_replace_all(str, "] ]", "]");
	str = string_replace_all(str, ",[", "\n[");
	__LDtkTrace($"level position matrix:\n{str}");
}


function __LDtk_world_coords() {
	static dat = {};
	return dat;
}


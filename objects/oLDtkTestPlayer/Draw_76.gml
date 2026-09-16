/// update camera position
var gw = __LDtk_world_coords().gw;
var gh = __LDtk_world_coords().gh;

var vx = floor(x/gw) * gw;
var vy = floor(y/gh) * gh;

vx = clamp(vx, 0, room_width-gw);
vy = clamp(vy, 0, room_height-gh);

var cam = view_get_camera(0);
camera_set_view_pos(cam, vx, vy);
camera_set_view_size(cam, gw, gh);

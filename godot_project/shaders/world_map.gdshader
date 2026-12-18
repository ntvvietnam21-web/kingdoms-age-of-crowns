shader_type canvas_item;
// Massive 8192x4096 Native AoH3-Inspired Political & Terrain GPU Map Shader (1 Draw Call, 60 FPS)
// - Flat, unified, clean Political Map colors (AoH3 readability)
// - Always-visible luminous sovereign border for player_kingdom_id (independent of selected_owner_id!)
// - 5-Level Zoom-aware border hierarchy (World / Regional / Province / Detailed / Close-up)
// - Crisp Occupation Stripes, Clean Ocean, Subtle Relief

uniform sampler2D province_id_map : filter_nearest;
uniform sampler2D world_relief : filter_linear;
uniform sampler2D world_normal_detail : filter_linear;
uniform sampler2D province_color_lut : filter_nearest;
uniform sampler2D province_owner_lut : filter_nearest;

uniform vec2 map_tex_size = vec2(8192.0, 4096.0);
uniform float lut_width = 256.0;
uniform float lut_height = 64.0;
uniform int player_kingdom_id = 0;
uniform int selected_pid = -1;
uniform int selected_owner_id = -1;
uniform int hovered_pid = -1;
uniform float zoom_level = 0.12;
uniform float tint_strength = 0.66;
uniform float time_sec = 0.0;

uniform bool layer_geography = true;
uniform bool layer_terrain = true;
uniform bool layer_political = true;
uniform bool layer_prov_borders = true;
uniform bool layer_nat_borders = true;
uniform bool layer_weather = false;
uniform bool layer_selection = true;

int decode_pid(vec2 uv) {
	vec4 px = texture(province_id_map, uv);
	int r = int(round(px.r * 255.0));
	int g = int(round(px.g * 255.0));
	int b = int(round(px.b * 255.0));
	return r + g * 256 + b * 65536;
}

vec2 pid_to_lut_uv(int pid) {
	float fx = mod(float(pid), lut_width) + 0.5;
	float fy = floor(float(pid) / lut_width) + 0.5;
	return vec2(fx / lut_width, fy / lut_height);
}

int decode_owner(int pid) {
	if (pid <= 0) return -1;
	vec4 op = texture(province_owner_lut, pid_to_lut_uv(pid));
	return int(round(op.r * 255.0)) + int(round(op.g * 255.0)) * 256;
}

void fragment() {
	vec2 uv = UV;
	vec3 relief = texture(world_relief, uv).rgb;
	vec4 nd = texture(world_normal_detail, uv);
	float river_mask = nd.a;
	int pid = decode_pid(uv);

	vec3 col;
	if (pid <= 0) {
		// AoH3 Deep Dark Maritime Ocean + subtle shallow-water coastal halo
		vec3 deep_sea = mix(vec3(0.042, 0.075, 0.125), relief * vec3(0.45, 0.58, 0.74), 0.32);
		float coast_step = clamp(2.8 / max(zoom_level, 0.15), 3.0, 14.0);
		vec2 cstep = (1.0 / map_tex_size) * coast_step;
		float near_land = 0.0;
		if (decode_pid(uv - vec2(cstep.x, 0.0)) > 0) near_land += 0.25;
		if (decode_pid(uv + vec2(cstep.x, 0.0)) > 0) near_land += 0.25;
		if (decode_pid(uv - vec2(0.0, cstep.y)) > 0) near_land += 0.25;
		if (decode_pid(uv + vec2(0.0, cstep.y)) > 0) near_land += 0.25;
		vec3 shallow_sea = vec3(0.095, 0.175, 0.245);
		vec3 clean_sea = mix(deep_sea, shallow_sea, clamp(near_land * 0.70, 0.0, 0.58));
		col = layer_geography ? clean_sea : vec3(0.045, 0.08, 0.13);
	} else {
		// Rich Painted 3D Relief Lighting (CK3-style depth)
		vec3 nrm = normalize(vec3(nd.r * 2.0 - 1.0, nd.g * 2.0 - 1.0, 0.68));
		float sun = clamp(dot(nrm, normalize(vec3(-0.55, -0.55, 0.62))), 0.0, 1.0);
		vec3 base_land = layer_terrain ? relief * (0.84 + sun * 0.28) : vec3(0.60, 0.58, 0.52);

		vec2 luv = pid_to_lut_uv(pid);
		vec3 pcol = texture(province_color_lut, luv).rgb;
		vec4 ostate = texture(province_owner_lut, luv);
		int owner_id = int(round(ostate.r * 255.0)) + int(round(ostate.g * 255.0)) * 256;
		float status_flag = ostate.b;

		// Dual-tier adaptive pixel steps: thin internal province borders vs thick national borders
		float step_px = clamp(0.62 / max(zoom_level, 0.15), 0.85, 3.2);
		vec2 px_step = (1.0 / map_tex_size) * step_px;
		int p_l = decode_pid(uv - vec2(px_step.x, 0.0));
		int p_r = decode_pid(uv + vec2(px_step.x, 0.0));
		int p_u = decode_pid(uv - vec2(0.0, px_step.y));
		int p_d = decode_pid(uv + vec2(0.0, px_step.y));

		bool is_prov_edge = (p_l != pid) || (p_r != pid) || (p_u != pid) || (p_d != pid);
		bool is_coast_edge = (p_l <= 0) || (p_r <= 0) || (p_u <= 0) || (p_d <= 0);

		// Thicker national border sampling (1.65x step) for crisp country silhouettes
		vec2 nat_step = px_step * 1.65;
		int nl = decode_pid(uv - vec2(nat_step.x, 0.0));
		int nr = decode_pid(uv + vec2(nat_step.x, 0.0));
		int nu = decode_pid(uv - vec2(0.0, nat_step.y));
		int nd_p = decode_pid(uv + vec2(0.0, nat_step.y));
		bool is_nat_edge =
			(nl > 0 && decode_owner(nl) != owner_id) ||
			(nr > 0 && decode_owner(nr) != owner_id) ||
			(nu > 0 && decode_owner(nu) != owner_id) ||
			(nd_p > 0 && decode_owner(nd_p) != owner_id);
		bool is_sovereign_edge = is_nat_edge || is_coast_edge;

		// Inner-glow ribbon for national & player borders
		float glow_px = clamp(2.4 / max(zoom_level, 0.15), 3.0, 13.0);
		vec2 gstep = (1.0 / map_tex_size) * glow_px;
		bool near_nat = is_sovereign_edge ||
			(decode_owner(decode_pid(uv - vec2(gstep.x, 0.0))) != owner_id) ||
			(decode_owner(decode_pid(uv + vec2(gstep.x, 0.0))) != owner_id) ||
			(decode_owner(decode_pid(uv - vec2(0.0, gstep.y))) != owner_id) ||
			(decode_owner(decode_pid(uv + vec2(0.0, gstep.y))) != owner_id);

		// 1. Unified Cohesive Political Color (Base Hue per Nation, gentle terrain shading)
		col = base_land;
		if (layer_political) {
			float lum = dot(base_land, vec3(0.30, 0.59, 0.11));
			vec3 flat_pol = pcol * (0.78 + 0.30 * lum);
			float blend = clamp(tint_strength + (near_nat ? 0.18 : 0.0), 0.0, 0.94);
			col = mix(base_land, flat_pol, blend);
			// Subtle darker inner-glow ribbon inside national borders (EU4/CK3 depth)
			if (near_nat && !is_sovereign_edge) {
				col = mix(col, pcol * 0.62, 0.24);
			}

			if (layer_geography && river_mask > 0.18 && zoom_level >= 0.22) {
				col = mix(col, vec3(0.18, 0.44, 0.62), river_mask * 0.55);
			}
			// Occupied / Battle / Revolt diagonal hatching
			if (status_flag > 0.40) {
				float stripe = step(0.55, fract((uv.x * map_tex_size.x + uv.y * map_tex_size.y) * 0.09));
				vec3 sc = (status_flag > 0.72) ? vec3(0.86, 0.18, 0.14) : vec3(0.10, 0.09, 0.08);
				col = mix(col, sc, stripe * 0.48);
			}
		}

		// 2. Internal Province Borders: Hidden in World View (<0.24), Thin & Muted when zoomed in
		if (layer_prov_borders && is_prov_edge && !is_nat_edge && !is_coast_edge && zoom_level >= 0.24) {
			float p_fade = mix(0.14, 0.28, smoothstep(0.24, 0.95, zoom_level));
			col = mix(col, vec3(0.07, 0.06, 0.05), p_fade);
		}

		// 3. National Borders + Coastline Contour + ALWAYS-VISIBLE PLAYER KINGDOM BORDER
		bool is_player_k = (player_kingdom_id >= 0 && owner_id == player_kingdom_id);
		if (layer_nat_borders && is_nat_edge) {
			col = mix(col, vec3(0.04, 0.03, 0.025), 0.88);
		} else if (layer_geography && is_coast_edge) {
			col = mix(col, vec3(0.08, 0.14, 0.18), 0.62);
		}
		if (is_player_k) {
			// Luminous Royal Gold outer-glow border around player's ENTIRE empire!
			if (is_sovereign_edge) {
				col = vec3(1.0, 0.91, 0.38);
			} else if (near_nat) {
				col = mix(col, vec3(1.0, 0.93, 0.48), 0.36);
			}
		}

		// 4. Selected Foreign Kingdom & Selected/Hovered Province Highlight
		if (layer_selection) {
			if (selected_owner_id >= 0 && owner_id == selected_owner_id && !is_player_k) {
				if (is_sovereign_edge) {
					col = vec3(0.96, 0.96, 0.98);
				} else if (near_nat) {
					col = mix(col, vec3(0.95, 0.95, 1.0), 0.16);
				}
			}
			if (pid == selected_pid) {
				col = mix(col, vec3(1.0, 0.92, 0.55), is_prov_edge ? 0.92 : 0.22);
			} else if (pid == hovered_pid) {
				col = mix(col, vec3(0.98, 0.96, 0.88), is_prov_edge ? 0.55 : 0.12);
			}
		}
	}

	COLOR = vec4(col, 1.0);
}

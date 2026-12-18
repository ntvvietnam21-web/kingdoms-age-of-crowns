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
		// 1. Vivid 3D Topographical Relief Lighting (sharp mountain ridges, hills, valleys, micro-texture)
		vec3 nrm = normalize(vec3((nd.r * 2.0 - 1.0) * 1.45, (nd.g * 2.0 - 1.0) * 1.45, 0.52));
		float sun = clamp(dot(nrm, normalize(vec3(-0.62, -0.52, 0.58))), 0.0, 1.0);
		float slope_shade = 0.62 + sun * 0.66;
		// Subtle procedural cartographic paper/terrain grain for close-up richness
		float micro = fract(sin(dot(floor(uv * map_tex_size * 1.5), vec2(12.9898, 78.233))) * 43758.5453);
		float grain = mix(0.96, 1.04, micro);
		// Contrast-enhanced terrain relief so forests, mountains, highlands & deserts stay crisp
		vec3 relief_boost = clamp((relief - 0.5) * 1.32 + 0.5, 0.08, 0.96);
		vec3 base_land = layer_terrain ? (relief_boost * slope_shade * grain) : vec3(0.55, 0.53, 0.48);

		vec2 luv = pid_to_lut_uv(pid);
		vec3 pcol = texture(province_color_lut, luv).rgb;
		vec4 ostate = texture(province_owner_lut, luv);
		int owner_id = int(round(ostate.r * 255.0)) + int(round(ostate.g * 255.0)) * 256;
		float status_flag = ostate.b;

		// Dual-tier adaptive pixel steps: thin dotted internal borders vs thick solid national borders
		float step_px = clamp(0.62 / max(zoom_level, 0.15), 0.85, 3.2);
		vec2 px_step = (1.0 / map_tex_size) * step_px;
		int p_l = decode_pid(uv - vec2(px_step.x, 0.0));
		int p_r = decode_pid(uv + vec2(px_step.x, 0.0));
		int p_u = decode_pid(uv - vec2(0.0, px_step.y));
		int p_d = decode_pid(uv + vec2(0.0, px_step.y));

		bool is_prov_edge = (p_l != pid) || (p_r != pid) || (p_u != pid) || (p_d != pid);
		bool is_coast_edge = (p_l <= 0) || (p_r <= 0) || (p_u <= 0) || (p_d <= 0);

		// Thicker national border sampling (1.70x step) for crisp country silhouettes
		vec2 nat_step = px_step * 1.70;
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

		// Inner-bevel ribbon inside national borders (AoH3/EU4 depth)
		float glow_px = clamp(2.8 / max(zoom_level, 0.15), 3.4, 14.0);
		vec2 gstep = (1.0 / map_tex_size) * glow_px;
		bool near_nat = is_sovereign_edge ||
			(decode_owner(decode_pid(uv - vec2(gstep.x, 0.0))) != owner_id) ||
			(decode_owner(decode_pid(uv + vec2(gstep.x, 0.0))) != owner_id) ||
			(decode_owner(decode_pid(uv - vec2(0.0, gstep.y))) != owner_id) ||
			(decode_owner(decode_pid(uv + vec2(0.0, gstep.y))) != owner_id);

		// 2. Zoom-Adaptive Multiply Political Wash (Stronger at World View, Translucent over 3D Relief when Zoomed In!)
		col = base_land;
		if (layer_political) {
			float lum = clamp(dot(base_land, vec3(0.30, 0.59, 0.11)), 0.12, 1.15);
			// Multiply-style political wash preserves mountain ridges, valleys & forests right through the nation's color!
			vec3 mul_pol = pcol * (0.42 + 0.92 * lum) * mix(vec3(1.0), base_land / max(lum, 0.15), 0.38);
			float zoom_t = smoothstep(0.22, 1.35, zoom_level);
			float dynamic_tint = mix(tint_strength + 0.08, tint_strength * 0.72, zoom_t);
			float blend = clamp(dynamic_tint + (near_nat ? 0.14 : 0.0), 0.0, 0.90);
			col = mix(base_land, mul_pol, blend);
			// Darker inner-bevel shadow along national borders
			if (near_nat && !is_sovereign_edge) {
				col = mix(col, pcol * 0.48, 0.30);
			}

			// Crisp deep-blue rivers always clearly visible through political color when zoomed in
			if (layer_geography && river_mask > 0.14 && zoom_level >= 0.22) {
				col = mix(col, vec3(0.08, 0.24, 0.38), clamp(river_mask * 0.82, 0.0, 0.85));
			}
			// Occupied / Battle / Revolt diagonal hatching
			if (status_flag > 0.40) {
				float stripe = step(0.55, fract((uv.x * map_tex_size.x + uv.y * map_tex_size.y) * 0.09));
				vec3 sc = (status_flag > 0.72) ? vec3(0.86, 0.18, 0.14) : vec3(0.10, 0.09, 0.08);
				col = mix(col, sc, stripe * 0.48);
			}
		}

		// 3. Internal Province Borders: Delicate Dotted/Dashed Line (AoH3 Reference Style!)
		if (layer_prov_borders && is_prov_edge && !is_nat_edge && !is_coast_edge && zoom_level >= 0.24) {
			float dash_freq = 0.26 * clamp(zoom_level, 0.25, 2.5);
			float dash_pat = step(0.42, fract((uv.x * map_tex_size.x + uv.y * map_tex_size.y) * dash_freq));
			float p_fade = mix(0.22, 0.42, smoothstep(0.24, 1.0, zoom_level)) * dash_pat;
			col = mix(col, vec3(0.06, 0.05, 0.04), p_fade);
		}

		// 4. Solid Thick Dark National Borders + Coastline Contour + Player Gold Border
		bool is_player_k = (player_kingdom_id >= 0 && owner_id == player_kingdom_id);
		if (layer_nat_borders && is_nat_edge) {
			col = mix(col, vec3(0.03, 0.025, 0.02), 0.90);
		} else if (layer_geography && is_coast_edge) {
			col = mix(col, vec3(0.05, 0.09, 0.12), 0.72);
		}
		if (is_player_k) {
			if (is_sovereign_edge) {
				col = vec3(0.95, 0.84, 0.36);
			} else if (near_nat) {
				col = mix(col, vec3(0.95, 0.86, 0.42), 0.28);
			}
		}

		// 5. Crisp Luminous Selection & Hover Outline (ÖDEMİŞ Reference Style!)
		if (layer_selection) {
			if (selected_owner_id >= 0 && owner_id == selected_owner_id && !is_player_k) {
				if (is_sovereign_edge) {
					col = vec3(0.94, 0.94, 0.96);
				} else if (near_nat) {
					col = mix(col, vec3(0.95, 0.95, 1.0), 0.14);
				}
			}
			if (pid == selected_pid) {
				col = mix(col, vec3(0.98, 0.94, 0.72), is_prov_edge ? 0.95 : 0.22);
			} else if (pid == hovered_pid) {
				col = mix(col, vec3(0.96, 0.96, 0.92), is_prov_edge ? 0.82 : 0.14);
			}
		}
	}

	COLOR = vec4(col, 1.0);
}

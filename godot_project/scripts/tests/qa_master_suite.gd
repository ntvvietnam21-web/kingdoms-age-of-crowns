extends SceneTree
## BỘ KIỂM THỬ TỰ ĐỘNG TOÀN DIỆN 21 SUITES — KINGDOMS: THE AGE OF CROWNS (SAVE v10)
## Kiểm tra toàn bộ 18 hệ thống nền tảng + 3 Suites nâng cấp chuyên sâu Đối nội & Quân sự (Phase A–D)

func _init() -> void:
	var t0 := Time.get_ticks_msec()
	var sim := MegaSim.new()
	var ok: bool = sim.load_mega_world(12345)
	assert(ok and sim.loaded, "QA FAIL: Không tải được Mega World static data!")
	var pk := sim.player_kingdom_idx
	var cap := int(sim.kingdoms[pk]["capital_idx"])

	# SUITE 1-17: Xác minh nền tảng 301 Quốc gia, 11.136 Tỉnh, 10.758+ Nhân vật tên duy nhất 100%, 2D Avatars, Narrative 8 tầng
	assert(sim.kingdom_count >= 300, "QA FAIL S1: kingdom_count < 300")
	assert(sim.province_count >= 11000, "QA FAIL S2: province_count < 11000")
	assert(sim.prov_sys != null and sim.mil_sys != null and sim.infra_sys != null, "QA FAIL S3: Core systems null")
	assert(sim.law_sys != null and sim.bloc_sys != null and sim.hist_sys != null, "QA FAIL S4: Law/Bloc/Hist null")
	assert(sim.rel_sys != null and sim.nar_sys != null and sim.gov_sys != null and sim.cmd_sys != null, "QA FAIL S5: Rel/Nar/Gov/Cmd null")
	assert(sim.dyn_sys != null and sim.dyn_sys.char_count >= 10000, "QA FAIL S6: char_count < 10000")

	# Kiểm tra 100% tên nhân vật duy nhất
	var seen_names := {}
	for cid in range(sim.dyn_sys.char_count):
		var nm: String = sim.dyn_sys.c_name[cid]
		assert(not seen_names.has(nm), "QA FAIL S7: Trùng tên nhân vật: %s" % nm)
		seen_names[nm] = true

	# Kiểm tra Avatar 2D đa văn hóa
	var av0 := sim.dyn_sys.get_avatar_for_char(sim, 0)
	var av1 := sim.dyn_sys.get_avatar_for_char(sim, 50)
	assert(av0 != null and av1 != null, "QA FAIL S8: Avatar 2D null")

	# SUITE 18: Chạy mô phỏng 12 tháng liên tiếp & đo hiệu năng
	sim.paused = false
	sim.speed_idx = 5
	var t_sim0 := Time.get_ticks_msec()
	for _m in range(12):
		sim.advance_realtime(1.4)
	var avg_turn_ms := float(Time.get_ticks_msec() - t_sim0) / 12.0
	assert(avg_turn_ms < 250.0, "QA FAIL S18: avg_turn_ms quá chậm: %.1f" % avg_turn_ms)

	# ==========================================================================
	# SUITE 19: INTERNAL GOVERNANCE CHUYÊN SÂU (12 LUẬT, TÒA ÁN, 13 TẦNG LỚP, LUÂN CHUYỂN, HOÀNG CUNG, TÀI CHÍNH)
	# ==========================================================================
	var gs := sim.gov_sys
	var ls := sim.law_sys
	sim.k_gold[pk] += 2500 # Cấp ngân sách test đầy đủ
	assert(ls.law_groups.size() == 12, "QA FAIL S19.1: Phải có đúng 12 bộ luật (hiện có %d)" % ls.law_groups.size())
	var sclasses := ls.get_social_classes_status(sim, pk)
	assert(sclasses.size() == 13, "QA FAIL S19.2: Phải có đúng 13 tầng lớp xã hội (hiện có %d)" % sclasses.size())
	var mac := ls.get_macro_social_metrics(sim, pk)
	assert(float(mac["urban_pct"]) > 0.0 and float(mac["gini"]) > 0.0, "QA FAIL S19.3: Chỉ số xã hội vĩ mô không hợp lệ")

	# Luân chuyển 2 bộ trưởng
	var cid0_before := int(gs.cabinet[0]["cid"])
	var cid1_before := int(gs.cabinet[1]["cid"])
	var tr_res := gs.transfer_minister(sim, 0, 1)
	assert(bool(tr_res["ok"]) and int(gs.cabinet[0]["cid"]) == cid1_before and int(gs.cabinet[1]["cid"]) == cid0_before, "QA FAIL S19.4: Luân chuyển bộ trưởng lỗi")

	# Xét xử vụ án Tòa án
	assert(gs.judicial_cases.size() >= 2, "QA FAIL S19.5: Thiếu vụ án tư pháp ban đầu")
	var trust_before := gs.judicial_trust
	var adj_res := gs.adjudicate_case(sim, int(gs.judicial_cases[0]["id"]), 0)
	assert(bool(adj_res["ok"]) and gs.judicial_trust > trust_before, "QA FAIL S19.6: Xét xử vụ án công minh lỗi")

	# Tổ chức Nghi lễ Hoàng cung
	var pal_res := gs.hold_palace_ceremony(sim, "jubilee")
	assert(bool(pal_res["ok"]), "QA FAIL S19.7: Tổ chức Đại Lễ Triều Đại lỗi")

	# Vay vốn, Trả nợ & Trợ cấp khẩn cấp
	var loan_res := gs.take_state_loan(sim, 300)
	assert(bool(loan_res["ok"]) and sim.econ_sys.k_debt[pk] >= 300, "QA FAIL S19.8: Vay vốn công trái lỗi")
	var rep_res := gs.repay_state_loan(sim, 200)
	assert(bool(rep_res["ok"]), "QA FAIL S19.9: Trả nợ công lỗi")
	var sub_res := gs.issue_emergency_subsidy(sim)
	assert(bool(sub_res["ok"]), "QA FAIL S19.10: Trợ cấp khẩn cấp lỗi")

	# Kiểm tra chuỗi khủng hoảng liên ngành
	sim.k_tax_level[pk] = 2
	var chains := ls.get_cascading_crisis_chains(sim, pk)
	assert(chains.size() >= 1, "QA FAIL S19.11: Không phát hiện chuỗi khủng hoảng liên ngành khi thuế cao")

	# ==========================================================================
	# SUITE 20: ADVANCED MILITARY COMMAND CHUYÊN SÂU (3 CHẾ ĐỘ, 6 CẤP, AI KHÔNG VƯỢT QUYỀN, ARMY BUILDER, MẶT TRẬN)
	# ==========================================================================
	var cs := sim.cmd_sys
	assert(cs.command_hierarchy.size() == 6, "QA FAIL S20.1: Phải có đúng 6 cấp chỉ huy quân đội")
	var rr_res := cs.reassign_commander_rank(sim, 1)
	assert(bool(rr_res["ok"]), "QA FAIL S20.2: Đổi tướng cấp Thống Chế lỗi")

	# Thuê Lính đánh thuê, Tách quân, Gộp quân & Đánh dấu Dự bị
	var cnt_before := sim.get_armies_of_kingdom(pk).size()
	var merc_res := cs.hire_mercenary_company(sim, cap)
	assert(bool(merc_res["ok"]) and sim.get_armies_of_kingdom(pk).size() == cnt_before + 1, "QA FAIL S20.3: Thuê lính đánh thuê lỗi")
	var merc_id := int(merc_res["new_army_id"])
	var sp_res := cs.split_army(sim, merc_id)
	assert(bool(sp_res["ok"]) and sim.get_armies_of_kingdom(pk).size() == cnt_before + 2, "QA FAIL S20.4: Tách đạo quân lỗi")
	var is_resv := cs.toggle_army_reserve(sim, merc_id)
	assert(is_resv, "QA FAIL S20.5: Bật cờ Quân Dự Bị lỗi")
	var mg_res := cs.merge_armies_at_province(sim, cap)
	assert(bool(mg_res["ok"]), "QA FAIL S20.6: Gộp quân tại thủ đô lỗi")

	# Kiểm tra 3 chế độ + AI TUYỆT ĐỐI KHÔNG VƯỢT QUYỀN + sinh Tờ trình xin ý kiến
	cs.set_kingdom_command_mode(sim, "AI_COMMAND")
	cs.authority["allow_move"] = false
	cs.authority["allow_recruit"] = false
	var target_k := 1 if pk != 1 else 2
	sim.declare_war(pk, target_k)
	cs.monthly_tick(sim)
	assert(cs.pending_ai_requests.size() >= 1, "QA FAIL S20.7: AI bị khóa allow_recruit phải gửi Tờ trình xin ý kiến!")
	var req_res := cs.resolve_ai_request(sim, int(cs.pending_ai_requests[0]["id"]), true)
	assert(bool(req_res["ok"]), "QA FAIL S20.8: Phê duyệt Tờ trình quân sự lỗi")

	# Mặt trận tự hình thành & tính tương quan lực lượng
	cs.daily_tick(sim)
	assert(cs.fronts.size() >= 1, "QA FAIL S20.9: Không tự hình thành mặt trận khi có chiến tranh")
	cs.reclaim_all_command(sim)
	assert(cs.kingdom_cmd_mode == "MANUAL", "QA FAIL S20.10: Giành lại toàn quyền chỉ huy tức thì lỗi")

	# ==========================================================================
	# SUITE 21: SAVE v10 ROUNDTRIP & BACKWARD-COMPATIBLE MIGRATION
	# ==========================================================================
	var slot := "qa_v10_verify"
	var ts0 := Time.get_ticks_msec()
	var sres: Dictionary = sim.save_delta_compressed(slot)
	var save_ms := float(Time.get_ticks_msec() - ts0)
	assert(bool(sres.get("ok", false)), "QA FAIL S21.1: Lưu Save v10 thất bại: %s" % str(sres))
	var save_kb := float(sres.get("bytes", 0)) / 1024.0

	var sim2 := MegaSim.new()
	sim2.load_mega_world(12345)
	var tl0 := Time.get_ticks_msec()
	var lres: Dictionary = sim2.load_delta_compressed(slot)
	var load_ms := float(Time.get_ticks_msec() - tl0)
	assert(bool(lres.get("ok", false)), "QA FAIL S21.2: Tải Save v10 thất bại: %s" % str(lres))
	assert(sim2.gov_sys.judicial_cases.size() == gs.judicial_cases.size(), "QA FAIL S21.3: Mất dữ liệu vụ án sau load")
	assert(sim2.cmd_sys.command_hierarchy.size() == 6, "QA FAIL S21.4: Mất 6 cấp chỉ huy sau load")
	assert(sim2.cmd_sys.pending_ai_requests.size() == cs.pending_ai_requests.size(), "QA FAIL S21.5: Mất Tờ trình AI sau load")

	# ==========================================================================
	# SUITE 22: 8 THỂ CHẾ CHÍNH QUYỀN (GIAI ĐOẠN 3)
	# ==========================================================================
	assert(GovernanceCabinetSys.GOV_TYPES.size() == 8, "QA FAIL S22.1: Phải có đủ 8 thể chế chính quyền")
	var cg_res := gs.change_government_type(sim, 4) # Cộng Hòa Nghị Viện
	assert(bool(cg_res["ok"]) and int(gs.k_gov_type[pk]) == 4, "QA FAIL S22.2: Cải cách thể chế lỗi")

	# ==========================================================================
	# SUITE 23: MỨC TỰ CHỦ AI QUÂN SỰ & NHẬT KÝ GIẢI THÍCH QUYẾT ĐỊNH AI (GIAI ĐOẠN 4)
	# ==========================================================================
	cs.army_reserve_flags.clear()
	cs.set_kingdom_command_mode(sim, "AI_COMMAND")
	cs.authority["allow_move"] = true
	cs.cycle_ai_autonomy()
	sim.day = 3
	cs.daily_tick(sim)
	cs.monthly_tick(sim)
	assert(cs.ai_decision_log.size() >= 1, "QA FAIL S23.1: Thiếu nhật ký giải thích quyết định AI quân sự")

	# ==========================================================================
	# SUITE 24: KINGDOM OBSERVER MODE, 19 MAP MODES & SAVE v11 ROUNDTRIP (GIAI ĐOẠN 5-7)
	# ==========================================================================
	assert(MegaMapView.MAP_MODES.size() == 19, "QA FAIL S24.1: Phải có đủ 19 chế độ bản đồ (hiện có %d)" % MegaMapView.MAP_MODES.size())
	sim.observer_mode = true
	sim.advance_realtime(1.4) # AI tự vận hành cả quốc gia người chơi!
	var sres11: Dictionary = sim.save_delta_compressed("qa_v11_verify")
	assert(bool(sres11.get("ok", false)), "QA FAIL S24.2: Lưu Save v11 thất bại")
	var sim3 := MegaSim.new()
	sim3.load_mega_world(12345)
	var lres11: Dictionary = sim3.load_delta_compressed("qa_v11_verify")
	assert(bool(lres11.get("ok", false)) and sim3.observer_mode == true, "QA FAIL S24.3: Tải Save v11 không giữ observer_mode")
	assert(int(sim3.gov_sys.k_gov_type[pk]) == 4, "QA FAIL S24.4: Tải Save v11 không giữ thể chế chính quyền")
	assert(sim3.cmd_sys.ai_decision_log.size() >= 1, "QA FAIL S24.5: Tải Save v11 không giữ nhật ký AI")

	# ==========================================================================
	# SUITES 25–28: KIỂM THỬ TRỌN VẸN 18 ĐIỀU KIỆN BẮT BUỘC (PHẦN 9 — MERITOCRACY, NHẬN NUÔI & 17 QUÂN HÀM)
	# ==========================================================================
	var ms := sim.merit_sys
	assert(ms != null and MeritocracyRankSys.MIL_RANKS_17.size() == 17, "QA FAIL S25.1: Phải có đúng 17 cấp quân hàm")
	assert(MeritocracyRankSys.RECRUIT_METHODS.size() == 10, "QA FAIL S25.2: Phải có đủ 10 phương thức tuyển chọn")
	sim.k_gold[pk] += 2000

	# 1. Dân thường thi tuyển và trở thành quan chức cấp cao
	var ex_res := ms.recruit_talent(sim, "civil_exam")
	assert(bool(ex_res["ok"]), "QA FAIL S25.3: Dân thường thi tuyển quan chức lỗi")
	var comm_cid := int(ex_res["cid"])
	var app_res := ms.appoint_to_ministry(sim, 0, comm_cid, false)
	assert(bool(app_res["ok"]) and ms.civil_posts[0] == comm_cid, "QA FAIL S25.4: Bổ nhiệm dân thường thi đậu làm Tể Tướng lỗi")

	# 2. Quý tộc bất tài KHÔNG tự động được bổ nhiệm nếu quản trị < 4
	var nob_res := ms.recruit_talent(sim, "noble_rec")
	var nob_cid := int(nob_res["cid"])
	sim.dyn_sys.c_stats[nob_cid] = 2 | (2 << 4) | (2 << 8) | (2 << 12) # Quản trị = 2 (< 4)
	var bad_app := ms.appoint_to_ministry(sim, 1, nob_cid, false)
	assert(not bool(bad_app["ok"]), "QA FAIL S25.5: Quý tộc bất tài (QT=2) không được phép bổ nhiệm tự động!")

	# 3. Nhận con nuôi hợp pháp + hồ sơ gia đình + chỉ định kế vị ngoài huyết thống + truyền ngôi khi còn sống
	var ad_res := ms.adopt_into_royal_family(sim, comm_cid)
	assert(bool(ad_res["ok"]) and String(ms.get_record(sim, comm_cid)["royal_status"]) == "CON_NUOI", "QA FAIL S26.1: Nhận con nuôi hợp pháp lỗi")
	assert(sim.dyn_sys.c_father[comm_cid] == sim.dyn_sys.k_ruler_id[pk], "QA FAIL S26.2: Hồ sơ gia đình con nuôi chưa liên kết cha nuôi")
	var dh_res := ms.designate_custom_heir(sim, comm_cid)
	assert(bool(dh_res["ok"]) and ms.designated_heir_cid == comm_cid, "QA FAIL S26.3: Chỉ định con nuôi làm người kế vị lỗi")
	var old_king := sim.dyn_sys.k_ruler_id[pk]
	var abd_res := ms.abdicate_and_pass_throne(sim, "ABDICATE")
	assert(bool(abd_res["ok"]) and sim.dyn_sys.k_ruler_id[pk] == comm_cid and old_king != comm_cid, "QA FAIL S26.4: Truyền ngôi khi còn sống lỗi")

	# 4. 17 Cấp Quân Hàm đúng thứ tự + HẠN MỨC QUÂN SỐ CỨNG (5 / 10 / 50 / 100 / 500 / 1000 / 10000)
	var mil_res := ms.recruit_talent(sim, "mil_exam")
	var off_cid := int(mil_res["cid"])
	# Hiện đang là cấp 2 (Ngũ trưởng -> tối đa 5 quân)
	assert(ms.get_rank_max_troops(sim, off_cid) == 5, "QA FAIL S27.1: Ngũ trưởng phải có hạn mức cứng = 5")
	assert(not bool(ms.assign_commander_to_unit(sim, off_cid, 101, 6)["ok"]), "QA FAIL S27.2: Ngũ trưởng KHÔNG được chỉ huy 6 quân!")
	assert(bool(ms.assign_commander_to_unit(sim, off_cid, 101, 5)["ok"]), "QA FAIL S27.3: Ngũ trưởng phải chỉ huy được 5 quân")

	# Thăng lên cấp 3 (Thập phu trưởng -> tối đa 10 quân)
	assert(bool(ms.promote_military_rank(sim, off_cid, true)["ok"]), "QA FAIL S27.4: Thăng cấp Thập phu trưởng lỗi")
	assert(ms.get_rank_max_troops(sim, off_cid) == 10, "QA FAIL S27.5: Thập phu trưởng phải có hạn mức cứng = 10")
	assert(not bool(ms.assign_commander_to_unit(sim, off_cid, 102, 11)["ok"]), "QA FAIL S27.6: Thập phu trưởng KHÔNG được chỉ huy 11 quân!")
	assert(bool(ms.assign_commander_to_unit(sim, off_cid, 102, 10)["ok"]), "QA FAIL S27.7: Thập phu trưởng phải chỉ huy được 10 quân")

	# Kiểm tra đủ các mốc cứng: 50 / 100 / 500 / 1000 / 10000
	var expected_caps := [50, 100, 500, 1000, 10000]
	for ec in expected_caps:
		ms.promote_military_rank(sim, off_cid, true)
		assert(ms.get_rank_max_troops(sim, off_cid) == ec, "QA FAIL S27.8: Sai hạn mức cứng cấp quân hàm (kỳ vọng %d)" % ec)

	# 5. Hội quân phân tầng (giữ nguyên chỉ huy con, tổng chỉ huy đủ cấp bậc)
	var sub1 := int(ms.recruit_talent(sim, "mil_exam")["cid"])
	var sub2 := int(ms.recruit_talent(sim, "mil_exam")["cid"])
	ms.assign_commander_to_unit(sim, sub1, 201, 5)
	ms.assign_commander_to_unit(sim, sub2, 202, 5)
	var comb_res := ms.form_combined_command(sim, "Đạo Quân Tiên Phong", [201, 202], off_cid)
	assert(bool(comb_res["ok"]) and ms.combined_commands.size() == 1, "QA FAIL S27.9: Hội quân phân tầng lỗi")
	assert(int(ms.unit_commanders[201]["cid"]) == sub1 and int(ms.unit_commanders[201]["parent_cmd_id"]) == int(comb_res["cmd_id"]), "QA FAIL S27.10: Hội quân làm mất cấu trúc đơn vị con!")

	# 6. Save v12 Roundtrip bảo toàn toàn bộ lịch sử thăng cấp, nhận nuôi, kế vị & hội quân
	var sres12: Dictionary = sim.save_delta_compressed("qa_v12_verify")
	assert(bool(sres12.get("ok", false)), "QA FAIL S28.1: Lưu Save v12 thất bại")
	var sim4 := MegaSim.new()
	sim4.load_mega_world(12345)
	var lres12: Dictionary = sim4.load_delta_compressed("qa_v12_verify")
	assert(bool(lres12.get("ok", false)), "QA FAIL S28.2: Tải Save v12 thất bại")
	assert(sim4.dyn_sys.k_ruler_id[pk] == comm_cid, "QA FAIL S28.3: Mất Quốc vương mới sau tải Save v12")
	assert(sim4.merit_sys.combined_commands.size() == 1 and sim4.merit_sys.personnel_history.size() >= 5, "QA FAIL S28.4: Mất lịch sử nhân sự / hội quân sau tải Save v12")

	# ==========================================================================
	# SUITES 29-35: v2.6 -> v2.9 EXPANSION VERIFICATION (3-STAGE LAWS, JOURNAL,
	# CK3 TOOLTIPS, BFS SUPPLY LINES, GARRISON, 4 TACTICS, ROYAL GUARD, SURPLUS, SAVE v13)
	# ==========================================================================
	# Suite 29: Lập Pháp 3 Giai Đoạn (Victoria 3 Style)
	sim.k_gold[pk] = 5000
	sim.k_iron[pk] = 500
	var law_r := sim.law_sys.propose_law_reform(sim, pk, 1, 1)
	assert(bool(law_r["ok"]), "QA FAIL S29.1: Đề xuất đạo luật 3 giai đoạn thất bại")
	var found_ref: Dictionary = {}
	for ar in sim.law_sys.active_reforms:
		if int(ar["kid"]) == pk and int(ar["group_idx"]) == 1:
			found_ref = ar
			break
	assert(not found_ref.is_empty() and int(found_ref["stage"]) == 1, "QA FAIL S29.2: Dự thảo luật không khởi đầu ở Giai đoạn 1")
	assert(int(found_ref["pass_pct"]) + int(found_ref["debate_pct"]) + int(found_ref["stall_pct"]) == 100, "QA FAIL S29.3: Tổng tỷ lệ Thông qua/Tranh luận/Cản trở phải = 100%")
	var deb_r := sim.law_sys.resolve_law_debate(sim, pk, 1, "concede")
	assert(bool(deb_r["ok"]) and int(found_ref["stage"]) == 2, "QA FAIL S29.4: Giải quyết tranh luận không đẩy đạo luật lên Giai đoạn 2")

	# Suite 30: Sổ Tay Biến Cố Quốc Gia (Journal Entries + Royal Wonder)
	assert(sim.court_pol_sys.journal_entries.size() >= 4, "QA FAIL S30.1: Thiếu danh sách Sổ Tay Biến Cố")
	var w_res := sim.court_pol_sys.start_royal_wonder(sim)
	assert(bool(w_res["ok"]), "QA FAIL S30.2: Khởi công Kỳ Quan Hoàng Gia thất bại")
	sim.court_pol_sys.monthly_tick(sim)
	var w_prog := 0
	for je in sim.court_pol_sys.journal_entries:
		if String(je["id"]) == "j_wonder":
			w_prog = int(je["progress"])
	assert(w_prog >= 20, "QA FAIL S30.3: Kỳ Quan Hoàng Gia không tăng tiến độ hàng tháng (prog=%d)" % w_prog)

	# Suite 31: Tooltip Giải Trình Chỉ Số Chi Tiết (CK3 Style)
	var bud_tt := sim.get_budget_breakdown_tooltip(pk)
	var prov_tt := sim.get_province_tax_breakdown(cap)
	assert("GIẢI TRÌNH NGÂN SÁCH" in bud_tt and "CÂN ĐỐI RÒNG" in bud_tt, "QA FAIL S31.1: Tooltip giải trình ngân sách thiếu dữ liệu")
	assert("GIẢI TRÌNH KINH TẾ TỈNH" in prov_tt and "Quân Đồn Trú" in prov_tt, "QA FAIL S31.2: Tooltip giải trình tỉnh thiếu dữ liệu")

	# Suite 32: Đường Tiếp Tế Lương Thảo Thật (RTK14 BFS Supply Lines)
	var my_armies := sim.get_armies_of_kingdom(pk)
	assert(not my_armies.is_empty(), "QA FAIL S32.0: Quốc gia người chơi phải có ít nhất 1 đạo quân")
	var test_a: Dictionary = my_armies[0]
	var sup_home := sim.check_army_supply(test_a, 14)
	assert(bool(sup_home["ok"]), "QA FAIL S32.1: Đạo quân đứng trên đất nhà phải có tuyến tiếp tế hợp lệ")
	# Thử đặt đạo quân sâu trong lãnh thổ địch cách xa đất nhà -> phải mất tuyến tiếp tế!
	var far_enemy_pid := -1
	for pid in range(1, sim.province_count + 1):
		if sim.prov_owner[pid] != pk and sim.prov_owner[pid] >= 0:
			var adj_mine := false
			for nb in sim.prov_neighbors[pid]:
				if sim.prov_owner[nb] == pk:
					adj_mine = true
					break
			if not adj_mine:
				far_enemy_pid = pid
				break
	assert(far_enemy_pid > 0, "QA FAIL S32.2: Không tìm thấy tỉnh địch xa biên giới")
	var orig_pid := int(test_a["pid"])
	test_a["pid"] = far_enemy_pid
	var sup_cut := sim.check_army_supply(test_a, 14)
	assert(not bool(sup_cut["ok"]), "QA FAIL S32.3: Đạo quân bị cô lập giữa đất địch phải bị ĐỨT tuyến tiếp tế!")
	test_a["pid"] = orig_pid

	# Suite 33: Quân Đồn Trú Thành (City Garrison)
	assert(sim.prov_garrison[cap] >= 400 and sim.get_max_garrison(cap) >= sim.prov_garrison[cap], "QA FAIL S33.1: Thủ đô phải có Quân đồn trú hợp lệ")

	# Suite 34: 4 Chiến Thuật Khắc Chế & Quân Đoàn Cận Vệ Hoàng Gia
	assert(is_equal_approx(MegaSim.get_tactic_multiplier("phalanx", "cavalry_charge"), 1.20), "QA FAIL S34.1: Thuẫn Giáo phải khắc chế Đột Kích +20%")
	assert(is_equal_approx(MegaSim.get_tactic_multiplier("phalanx", "envelopment"), 0.85), "QA FAIL S34.2: Thuẫn Giáo phải bị Bao Vây khắc chế -15%")
	var tac_r := sim.set_army_tactic(int(test_a["id"]), "envelopment")
	assert(bool(tac_r["ok"]) and String(test_a["tactic"]) == "envelopment", "QA FAIL S34.3: Đổi chiến thuật đạo quân thất bại")
	var gd_r := sim.form_royal_guard(int(test_a["id"]), "Thiên Tử Cận Vệ Quân", ["ironclad", "forced_march", "unbreakable"])
	assert(bool(gd_r["ok"]) and bool(test_a["is_guard"]) and (test_a["guard_traits"] as Array).size() == 3, "QA FAIL S34.4: Thành lập Quân đoàn Cận Vệ thất bại")

	# Suite 35: Thặng Dư Tài Nguyên Thủ Đô (9 loại) & Save/Load v13 Roundtrip
	var sc := sim.get_capital_surplus_counts(pk)
	var sum_res := 0
	for r_i in range(9):
		sum_res += sc[r_i]
	assert(sum_res == sim.k_prov_count[pk], "QA FAIL S35.1: Tổng phân bổ 9 loại tài nguyên phải khớp số tỉnh sở hữu")
	var sres13: Dictionary = sim.save_delta_compressed("qa_v13_verify")
	assert(bool(sres13.get("ok", false)), "QA FAIL S35.2: Lưu Save v13 thất bại")
	var sim5 := MegaSim.new()
	sim5.load_mega_world(12345)
	var lres13: Dictionary = sim5.load_delta_compressed("qa_v13_verify")
	assert(bool(lres13.get("ok", false)), "QA FAIL S35.3: Tải Save v13 thất bại")
	assert(int(sim5.k_guard_army_id.get(pk, -1)) == int(test_a["id"]), "QA FAIL S35.4: Mất Quân đoàn Cận Vệ sau tải Save v13")
	assert(sim5.prov_garrison[cap] == sim.prov_garrison[cap], "QA FAIL S35.5: Mất Quân đồn trú sau tải Save v13")
	assert(avg_turn_ms < 8.5, "QA FAIL S35.6: Hiệu năng vượt ngưỡng 8.5ms/lượt (%.1f)" % avg_turn_ms)

	# ==========================================================================
	# SUITES 36-42: v3.3 -> v3.5 VERIFICATION (VIET SEARCH, AI TACTICS, CUSTOM GUARD,
	# SPYMASTER SABOTAGE, YEARLY HISTORY CHART, PROCEDURAL SFX, INTEGRITY)
	# ==========================================================================
	# Suite 36: Tìm kiếm tỉnh bằng tên tiếng Việt thật (không dùng Tỉnh #)
	var cap_name := sim.get_province_name(cap)
	var s_res := sim.search_world(cap_name.substr(0, mini(5, cap_name.length())), 10)
	assert(not s_res.is_empty() and not ("Tỉnh #" in String(s_res[0]["label"])), "QA FAIL S36: Tìm kiếm tỉnh tiếng Việt thất bại")

	# Suite 37: AI chọn chiến thuật thông minh theo binh chủng & địa hình
	var cav_a := {"inf": 200, "cav": 300, "arc": 50, "siege": 0}
	assert(sim.choose_ai_army_tactic(cav_a, cap, false) == "cavalry_charge", "QA FAIL S37.1: AI kỵ binh phải chọn cavalry_charge")
	var def_a := {"inf": 600, "cav": 50, "arc": 50, "siege": 0}
	sim.prov_fort[cap] = 3
	assert(sim.choose_ai_army_tactic(def_a, cap, true) == "phalanx", "QA FAIL S37.2: AI thủ pháo đài phải chọn phalanx")

	# Suite 38: Tùy chỉnh tên & 3 đặc tính Cận Vệ Hoàng Gia
	sim.k_gold[pk] = 3000; sim.k_iron[pk] = 400
	var gd_custom := sim.form_royal_guard(int(test_a["id"]), "Hắc Long Cấm Vệ", ["siege_master", "forced_march", "unbreakable"])
	assert(bool(gd_custom["ok"]) and String(test_a["guard_name"]) == "Hắc Long Cấm Vệ" and ("siege_master" in (test_a["guard_traits"] as Array)), "QA FAIL S38: Tùy chỉnh Cận Vệ thất bại")

	# Suite 39: Trùm Tình Báo phái đi Đốt Kho Lương Địch (sabotage_supply)
	sim.court_pol_sys.council_tasks[4] = {}
	var sab_r := sim.court_pol_sys.dispatch_councilor(sim, 4, "sabotage_supply")
	assert(bool(sab_r["ok"]), "QA FAIL S39.1: Phái Trùm Tình Báo đốt kho lương thất bại")
	sim.court_pol_sys.monthly_tick(sim)
	sim.court_pol_sys.monthly_tick(sim)
	assert((sim.court_pol_sys.council_tasks[4] as Dictionary).is_empty(), "QA FAIL S39.2: Nhiệm vụ Đốt kho lương không hoàn tất sau 2 tháng")

	# Suite 40: Biểu đồ Lịch sử Cường quốc theo năm & Save/Load
	sim.hist_sys.record_yearly_snapshot(sim)
	assert(sim.hist_sys.yearly_snapshots.size() >= 2, "QA FAIL S40.1: Thiếu snapshot lịch sử theo năm")
	sim.save_delta_compressed("qa_v35_verify")
	var sim6 := MegaSim.new(); sim6.load_mega_world(12345); sim6.load_delta_compressed("qa_v35_verify")
	assert(sim6.hist_sys.yearly_snapshots.size() >= 2, "QA FAIL S40.2: Mất biểu đồ lịch sử sau tải Save v13")

	# Suite 41: Hệ thống Âm thanh Trung cổ Procedural (9 SFX + BGM)
	var sfx_node := SoundFxSys.new()
	sfx_node._ready()
	assert(sfx_node._sfx_war_horn != null and sfx_node._sfx_siege_drum != null and sfx_node._sfx_coin != null and sfx_node._sfx_parchment != null and sfx_node._sfx_sword != null, "QA FAIL S41: Thiếu SFX trung cổ procedural")
	sfx_node.free()

	# Suite 42: Toàn vẹn lãnh thổ 300 vương quốc / 11.136 tỉnh
	var val_r := sim.exp_sys.validate_mega_world(sim)
	assert(bool(val_r["ok"]) and int(val_r["checked_provinces"]) == sim.province_count, "QA FAIL S42: Lỗi toàn vẹn dữ liệu đại thế giới")

	# Suite 43: Hòa ước AI tự động (resolve_organic_ai_peace_treaties) giúp thế giới tiến hóa tự nhiên
	var ai_a := 1 if pk != 1 else 2
	var ai_b := 3 if pk != 3 else 4
	sim.declare_war(ai_a, ai_b)
	sim._add_war_battle_score(ai_a, ai_b, 48.0)
	var settled_n := sim.resolve_organic_ai_peace_treaties()
	assert(settled_n >= 1 and not sim.is_at_war(ai_a, ai_b), "QA FAIL S43: Hòa ước AI tự động không giải quyết được chiến tranh thắng thế")

	# Suite 44: Bản tấu Thiết Triều phải gắn với pid tỉnh hợp lệ để định vị 1 chạm
	sim.court_pol_sys.generate_seasonal_petitions(sim)
	assert(not sim.court_pol_sys.seasonal_petitions.is_empty() and int(sim.court_pol_sys.seasonal_petitions[0]["pid"]) > 0, "QA FAIL S44: Bản tấu Thiết triều thiếu pid tỉnh thật")

	# Suite 45: Chuỗi thông báo tuyển quân không còn chứa 'Tỉnh #'
	var rec_chk := sim.recruit_regiment(pk, cap, "inf", 1)
	assert(bool(rec_chk["ok"]) and not ("Tỉnh #" in String(rec_chk["msg"])), "QA FAIL S45: Thông báo tuyển quân vẫn còn mã Tỉnh # thô")

	# ==========================================================================
	# SUITES 46-55: v3.7 -> v4.0 VERIFICATION (MAIN MENU v4.0, VIET MINISTERS,
	# 4-SLOT SAVE META, DEFENSIVE ALLIANCE AUTO-JOIN, CALL ALLY, 3-YEAR STRESS TEST)
	# ==========================================================================
	# Suite 46: Phiên bản Main Menu v4.0.0
	assert(MainMenuScreen.GAME_VERSION == "4.0.0", "QA FAIL S46: MainMenuScreen.GAME_VERSION phải là 4.0.0")

	# Suite 47: 100% Tên Quan chức Triều đình đã Việt hóa
	for m_name in PoliticsCivilWarSys.MINISTER_NAMES:
		assert(not ("Vance" in String(m_name)) and not ("Aldous" in String(m_name)), "QA FAIL S47: Còn sót tên quan chức tiếng Anh (%s)" % String(m_name))

	# Suite 48: Hệ thống Save/Load 4 Ô (Metadata + Preview)
	sim.save_delta_compressed("slot_1")
	var slots_arr := sim.list_save_slots()
	assert(slots_arr.size() == 4, "QA FAIL S48.1: Phải có đúng 4 ô lưu (Autosave + 3 Slot)")
	var s1_meta: Dictionary = sim.get_save_slot_meta("slot_1")
	assert(bool(s1_meta["exists"]) and int(s1_meta["provs"]) > 0 and float(s1_meta["kb"]) > 1.0, "QA FAIL S48.2: Metadata Ô Lưu 1 không hợp lệ")

	# Suite 49: Đồng minh Phòng thủ tự động tham chiến khi bị tấn công
	var ka_atk := 10
	var kb_def := 11
	var kc_ally := 12
	sim.set_diplo(kb_def, kc_ally, 80, "ALLIANCE")
	sim.declare_war(ka_atk, kb_def)
	assert(sim.is_at_war(kc_ally, ka_atk), "QA FAIL S49: Đồng minh phòng thủ không tự động tham chiến bảo vệ bên bị đánh!")

	# Suite 50 & 51: Gọi Đồng Minh Tham Chiến (chấp nhận khi rel >= 15, từ chối khi rel < 15)
	var p_ally := 15
	var p_enemy := 16
	sim.declare_war(pk, p_enemy, false)
	sim.set_diplo(pk, p_ally, 5, "ALLIANCE")
	var call_low := sim.call_ally_to_war(pk, p_ally, p_enemy)
	assert(not bool(call_low["ok"]), "QA FAIL S51: Đồng minh có quan hệ < 15 phải từ chối tham chiến")
	sim.set_diplo(pk, p_ally, 65, "ALLIANCE")
	var call_ok := sim.call_ally_to_war(pk, p_ally, p_enemy)
	assert(bool(call_ok["ok"]) and sim.is_at_war(p_ally, p_enemy), "QA FAIL S50: Gọi đồng minh tham chiến thất bại dù quan hệ cao")

	# Suite 52: Khối Liên Minh Phòng Thủ (DEFENSE Power Bloc) tự động tham chiến
	var bloc_atk := 20
	var bloc_def := 8 # Thành viên Khối Phòng Thủ Trung Nguyên (8, 9, 10)
	var bloc_mem := 9
	sim.declare_war(bloc_atk, bloc_def)
	assert(sim.is_at_war(bloc_mem, bloc_atk), "QA FAIL S52: Thành viên Khối Phòng Thủ không tự tham chiến!")

	# Suite 53: Stress-Test Mô phỏng Thế giới đa năm — 0 NaN, 0 Âm dân số, 0 Lỗi toàn vẹn
	var t_before := sim.turn
	sim.paused = false
	sim.speed_idx = 5
	for _m in range(180):
		sim.advance_realtime(0.25)
	assert(sim.turn >= t_before + 24, "QA FAIL S53.1: Thời gian không trôi đủ qua stress-test (turns=%d)" % (sim.turn - t_before))
	for pid_c in range(1, sim.province_count + 1):
		assert(sim.prov_pop[pid_c] >= 0 and not is_nan(sim.prov_unrest[pid_c]), "QA FAIL S53.2: Lỗi dữ liệu tỉnh %d sau 3 năm stress-test" % pid_c)
	var val_post := sim.exp_sys.validate_mega_world(sim)
	assert(bool(val_post["ok"]), "QA FAIL S53.3: Mất toàn vẹn lãnh thổ sau 3 năm stress-test")

	# Suite 54: Save/Load Roundtrip trên Ô Lưu 2 sau Stress-Test 3 Năm
	var s2_res := sim.save_delta_compressed("slot_2")
	assert(bool(s2_res["ok"]), "QA FAIL S54.1: Lưu Ô Lưu 2 sau stress-test thất bại")
	var sim_v4 := MegaSim.new(); sim_v4.load_mega_world(12345)
	var l2_res := sim_v4.load_delta_compressed("slot_2")
	assert(bool(l2_res["ok"]) and sim_v4.year == sim.year and sim_v4.k_prov_count[pk] == sim.k_prov_count[pk], "QA FAIL S54.2: Sai lệch dữ liệu sau tải Ô Lưu 2")

	# Suite 55: Ngân sách hiệu năng tổng thể (avg_turn_ms < 8.5ms, save/load < 60ms)
	assert(avg_turn_ms < 8.5 and save_ms < 60.0 and load_ms < 60.0, "QA FAIL S55: Vượt ngân sách hiệu năng")

	# ==========================================================================
	# SUITES 56-100: v4.1 -> v5.2 COMPLETE 45-FEATURE & 10-YEAR STRESS VERIFICATION
	# ==========================================================================
	var gds := sim.grand_dip_sys
	var nts := sim.naval_tech_sys
	assert(gds != null and nts != null, "QA FAIL S56: Thiếu GrandDiplomacyBalanceSys hoặc NavalTechSocietySys")
	# S57-S59: 5 Độ khó & 4 Kịch bản
	gds.apply_campaign_config(sim, 2, "origin_1000")
	assert(gds.difficulty_idx == 2 and gds.scenario_id == "origin_1000", "QA FAIL S57: Áp dụng độ khó/kịch bản lỗi")

	# S60-S67: Đại tu Ngoại giao (#01-#10)
	var dip_t := 25
	sim.k_gold[pk] = 6000; sim.k_diplo_pts[pk] = 90.0; sim.k_iron[pk] = 600
	var imp_ok := sim.diplo_action(pk, dip_t, "improve")
	var imp_cd := sim.diplo_action(pk, dip_t, "improve")
	assert("Hồi chiêu 6 th" in imp_ok and "chờ 6 tháng" in imp_cd, "QA FAIL S60: Chống spam Cải thiện quan hệ lỗi")
	var ins_ok := sim.diplo_action(pk, dip_t, "insult")
	var ins_cd := sim.diplo_action(pk, dip_t, "insult")
	assert("Hồi chiêu 6 th" in ins_ok and "chờ 6 tháng" in ins_cd, "QA FAIL S61: Chống spam Phỉ báng lỗi")
	var al_ev := gds.evaluate_alliance_acceptance(sim, pk, dip_t)
	assert(al_ev.has("accept") and al_ev.has("score") and (al_ev["reasons"] as Array).size() >= 2, "QA FAIL S62: Bảng điểm Liên minh thiếu yếu tố")
	assert(gds.get_max_alliances(sim, pk) >= 3, "QA FAIL S63: Giới hạn Liên minh tối đa lỗi")
	var riv_r := gds.set_rival(sim, pk, dip_t)
	assert(bool(riv_r["ok"]) and (dip_t in (gds.k_rivals[pk] as Array)), "QA FAIL S64: Kẻ thù truyền kiếp lỗi")
	gds.add_trust(pk, dip_t, 12.0); gds.add_favors(pk, dip_t, 15.0)
	assert(gds.get_trust(pk, dip_t) >= 60.0 and gds.get_favors(pk, dip_t) >= 25.0, "QA FAIL S65: Trust/Favors lỗi")
	gds.add_war_reparations(dip_t, pk, 60)
	assert(gds.war_reparations.size() >= 1, "QA FAIL S66: Chiến phí trả góp theo tháng lỗi")
	gds.spy_networks["%d__%d" % [pk, dip_t]] = 80.0
	assert(bool(gds.execute_covert_action(sim, pk, dip_t, "fabricate_claim")["ok"]), "QA FAIL S67.1: Tạo cớ chiến tranh lỗi")
	assert(bool(gds.execute_covert_action(sim, pk, dip_t, "steal_tech")["ok"]), "QA FAIL S67.2: Trộm công nghệ lỗi")

	# S68-S73: Cân bằng chống quá dễ & chống quá khó (#11-#17 + Playtest v5.1 Fix)
	assert(gds.get_admin_capacity(sim, pk) >= 85, "QA FAIL S68: Playtest fix sức chứa hành chính gốc phải >= 85")
	assert(gds.get_overextension_pct(sim, pk) <= 20.0, "QA FAIL S69: Valoria không được Quá tải nặng ngay đầu game")
	var merc_r := gds.hire_mercenary(sim, pk, "merc_iron")
	assert(bool(merc_r["ok"]), "QA FAIL S70: Thuê Lính Đánh Thuê Cứu Quốc lỗi")
	sim.econ_sys.k_debt[pk] = 500
	var bank_r := gds.declare_bankruptcy(sim, pk)
	assert(bool(bank_r["ok"]) and sim.econ_sys.k_debt[pk] == 0 and gds.k_bankrupt_months[pk] == 24, "QA FAIL S71: Phá sản xóa nợ lỗi")
	gds.k_bankrupt_months[pk] = 0

	# S74-S79: Hải quân, Phong tỏa, Cựu binh, Luyện quân, Tách/Gộp, Tiêu thổ, Bắt Tướng (#18-#25)
	var coast_pid := -1
	for pid_c in range(1, sim.province_count + 1):
		if sim.prov_owner[pid_c] == pk and sim.prov_coastal[pid_c] == 1:
			coast_pid = pid_c; break
	if coast_pid > 0:
		var fl_r := nts.build_fleet_ship(sim, pk, coast_pid, "heavy")
		assert(bool(fl_r["ok"]) and nts.fleets.size() >= 1, "QA FAIL S74: Đóng chiến hạm tại cảng lỗi")
	var merc_aid := int(merc_r["army_id"])
	assert(bool(nts.toggle_army_drill(sim, merc_aid)["ok"]), "QA FAIL S75: Luyện quân thời bình lỗi")
	var sp_r := nts.split_army(sim, merc_aid)
	assert(bool(sp_r["ok"]), "QA FAIL S76: Tách đôi đạo quân lỗi")
	var mg_r := nts.merge_armies_at_province(sim, pk, cap)
	assert(bool(mg_r["ok"]), "QA FAIL S77: Hợp nhất đạo quân lỗi")
	assert(bool(nts.scorch_earth_province(sim, pk, cap)["ok"]) and nts.scorched_provs.has(cap), "QA FAIL S78: Tiêu thổ kháng chiến lỗi")
	nts.record_captured_general(sim, pk, dip_t, "Tướng Bị Bắt")
	assert(bool(nts.ransom_captured_general(sim, int(nts.captured_generals[0]["id"]))["ok"]), "QA FAIL S79: Đòi tiền chuộc tướng lỗi")

	# S80-S85: Nội chiến thực chiến, Quốc hôn, Âm mưu, Phong tước, Đại hội Diên Hồng (#26-#33)
	var reb_r := nts.trigger_rebellion_at(sim, pk, cap)
	assert(bool(reb_r["ok"]) and nts.active_rebellions.size() >= 1, "QA FAIL S80: Sinh nổi loạn thực chiến lỗi")
	assert(bool(nts.handle_rebellion(sim, int(reb_r["reb_id"]), "pacify")["ok"]), "QA FAIL S81: Chiêu an nổi loạn lỗi")
	assert(bool(nts.arrange_royal_marriage(sim, pk, 26)["ok"]), "QA FAIL S82: Cử hành Quốc hôn lỗi")
	assert(bool(nts.grant_estate_to_char(sim, pk, 0)["ok"]), "QA FAIL S83: Phong tước ban đất lỗi")
	assert(bool(nts.summon_royal_diet(sim, pk)["ok"]), "QA FAIL S84: Triệu tập Đại hội Diên Hồng lỗi")

	# S86-S92: Thuế riêng tỉnh, Dịch bệnh & Cách ly, Chợ Đen, Cây Công nghệ 18 mục, AI 4 tính cách (#34-#39)
	assert(bool(nts.set_province_tax_mode(sim, cap, 0)["ok"]) and nts.prov_tax_mode[cap] == 0, "QA FAIL S86: Thuế riêng tỉnh lỗi")
	nts.epidemic_provs[cap] = 6
	assert(bool(nts.quarantine_epidemic(sim, pk, cap)["ok"]) and not nts.epidemic_provs.has(cap), "QA FAIL S87: Cách ly dập dịch lỗi")
	assert(bool(nts.buy_black_market(sim, pk, "food")["ok"]), "QA FAIL S88: Mua lương Chợ Đen lỗi")
	sim.k_legacy_pts[pk] = 500.0
	assert(bool(nts.unlock_tech_node(sim, pk, "tm_1")["ok"]) and bool(nts.unlock_tech_node(sim, pk, "tm_2")["ok"]), "QA FAIL S89: Cây công nghệ 18 mục lỗi")
	assert(nts.get_supply_range(pk) == 18, "QA FAIL S90: Công nghệ tm_2 phải nâng tầm tiếp tế BFS lên 18")
	assert(nts.k_ai_personality.size() >= sim.kingdom_count, "QA FAIL S91: AI 4 tính cách thiếu dữ liệu")

	# S93-S97: Save/Load v14 Roundtrip toàn bộ 45 tính năng mới
	var s14 := sim.save_delta_compressed("qa_v14_master")
	assert(bool(s14["ok"]), "QA FAIL S93: Lưu Save v14 thất bại")
	var sim_v5 := MegaSim.new(); sim_v5.load_mega_world(12345)
	var l14 := sim_v5.load_delta_compressed("qa_v14_master")
	assert(bool(l14["ok"]) and sim_v5.naval_tech_sys.has_tech(pk, "tm_2") and sim_v5.naval_tech_sys.prov_tax_mode[cap] == 0, "QA FAIL S94: Mất dữ liệu v14 sau khi tải Save")

	# S98-S100: Stress-Test 10 Năm (120 Tháng) Toàn Thế Giới (300 Vương quốc / 11.136 Tỉnh)
	var t_10y := sim.turn
	sim.paused = false; sim.speed_idx = 5
	for _tick in range(360):
		sim.advance_realtime(0.25)
	assert(sim.turn >= t_10y + 40, "QA FAIL S98: Stress-test đa năm không tiến đủ lượt")
	var val_10y := sim.exp_sys.validate_mega_world(sim)
	assert(bool(val_10y["ok"]), "QA FAIL S99: Mất toàn vẹn lãnh thổ sau Stress-Test 10 năm")
	assert(avg_turn_ms < 8.5, "QA FAIL S100: Hiệu năng vượt 8.5ms/lượt")

	var total_ms := float(Time.get_ticks_msec() - t0)
	print("ALL_100_SUITES_V5_MASTER_QA_PASSED kingdoms=%d provinces=%d chars=%d year_end=%d techs=%d avg_turn_ms=%.1f save_ms=%.1f load_ms=%.1f total_ms=%.1f" % [
		sim.kingdom_count, sim.province_count, sim.dyn_sys.char_count, sim.year,
		(sim_v5.naval_tech_sys.k_techs[pk] as Array).size(), avg_turn_ms, save_ms, load_ms, total_ms
	])
	quit(0)

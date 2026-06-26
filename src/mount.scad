// =============================================================
// mount.scad — メイン組立 / 出力エントリポイント
// =============================================================
// 出力対象は -D 'part="..."' で切替（GUIで直接開いた場合は "mount"）。
//   make            → mount（既定）
//   make calibration / x1-gauge / gotek-gauge / skeleton
//
// 方針:
//  - params は include（変数を取り込む）。lib は use（モジュールのみ）。
//  - use は外側変数を取り込まないため、各モジュールへは params 値を
//    「引数で渡す」（暗黙のグローバル参照を避ける）。
//  - 参照ソリッド(Gotek/X1)の % は、参照モジュール内部ではなく
//    この呼び出し側に置く（STL には出力されない）。
//  - 必須実測値の assert は「出力対象ごと」に実行する。
//    （校正片は X1/Gotek 寸法が未確定でも生成できる）
// -------------------------------------------------------------
include <params.scad>
use <lib/gotek_ref.scad>
use <lib/x1_ref.scad>
use <lib/x1_interface.scad>
use <lib/bracket.scad>
use <lib/gauges.scad>
use <lib/bezel.scad>

// 出力対象（GUIデフォルト + 不正値検査）
part = is_undef(part) ? "mount" : part;
assert(
    part == "mount" || part == "calibration" || part == "x1_gauge" ||
    part == "gotek_gauge" || part == "skeleton" || part == "bezel" ||
    part == "half",
    str("Unknown part: ", part)
);

$fn = 64;

// 本体（必須値 assert + bracket）。mount と half で共用する。
module mount_body() {
    assert(!is_undef(x1_bay_clear_width),  "Measure x1_bay_clear_width before building");
    assert(!is_undef(x1_bay_clear_height), "Measure x1_bay_clear_height before building");
    assert(!is_undef(x1_bay_clear_depth),  "Measure x1_bay_clear_depth before building");
    assert(!is_undef(gotek_width),  "Measure gotek_width before building");
    assert(!is_undef(gotek_height), "Measure gotek_height before building");
    assert(!is_undef(gotek_depth),  "Measure gotek_depth before building");
    // 組立配置の健全性（前面開口に収まり、天井を超えないこと）
    assert(gotek_pos_z >= x1_front_open_bottom,
           "Gotek front falls below the front opening");
    assert(gotek_pos_z + gotek_height <= x1_bay_clear_height,
           "Gotek top exceeds bay ceiling");
    bracket(
        bay_w = x1_bay_clear_width, bay_h = x1_bay_clear_height, bay_d = x1_bay_clear_depth,
        gotek_w = gotek_width, gotek_h = gotek_height, gotek_d = gotek_depth,
        gx = gotek_pos_x, gy = gotek_pos_y, gz = gotek_pos_z,
        mount_y = x1_mount_hole_y, mount_z = x1_mount_hole_z,
        ghole_y = gotek_side_hole_y, ghole_z = gotek_side_hole_z,
        through_d = screw_through_d, driver_d = driver_clear_d,
        tap_d = screw_pilot_d, tap_depth = x1_tap_depth,
        boss_d = boss_d, boss_len = boss_len,
        outer_wall = outer_wall_t, inner_wall = inner_wall_t,
        rib_y = floor_rib_y, rib_t = floor_rib_t,
        end_t = end_plate_t, brace_w = brace_w, brace_margin = brace_margin,
        top_kf = top_keep_front, top_kb = top_keep_back,
        top_drop = top_drop, top_slope = top_slope,
        front_end_t = front_end_t, pin_pos = pin_pos,
        pin_hole_d = pin_hole_d, pin_hole_depth = pin_hole_depth,
        fit = fit_clearance, insertion = insertion_clearance
    );
}

// ---- 出力対象ごとの分岐（必須寸法の assert も対象ごとに実行）----
if (part == "mount") {
    mount_body();

    // 前面ベゼルは別部品（ハメ込み式）。位置・ピン噛み合い確認のため重ねる
    % bezel(bay_w = x1_bay_clear_width,
            z0 = (x1_bay_clear_height + x1_panel_top_over) - bezel_base_h,
            base_w = bezel_base_w, base_h = bezel_base_h, base_t = bezel_base_t,
            face_w = bezel_face_w, face_h = bezel_face_h, face_t = bezel_face_t,
            open_x = gotek_pos_x, open_z = gotek_pos_z,
            open_w = gotek_width, open_h = gotek_height, open_clear = bezel_open_clear,
            pin_pos = pin_pos, pin_d = pin_d, pin_len = pin_len);

    // 参照ソリッド（% は呼び出し側に置く。STL には出力されない）
    % gotek_ref(w = gotek_width, h = gotek_height, d = gotek_depth,
                gx = gotek_pos_x, gy = gotek_pos_y, gz = gotek_pos_z);
    // X1 ベイ内寸の参照枠＋前面パネル: 収まりとパネル位置を確認
    % x1_ref(bay_w = x1_bay_clear_width, bay_h = x1_bay_clear_height,
             bay_d = x1_bay_clear_depth,
             panel_w = x1_panel_w, panel_d = x1_panel_d, panel_h = x1_panel_h,
             panel_top_over = x1_panel_top_over);
}
else if (part == "calibration") {
    // X1/Gotek 寸法に依存しない、ネジ・嵌合の校正片（今すぐ生成可）
    calibration_coupon(
        through_d = screw_through_d,
        pilot_d   = screw_pilot_d,
        insert_d  = screw_insert_d,
        head_d    = screw_head_d
    );
}
else if (part == "x1_gauge") {
    assert(!is_undef(x1_mount_hole_y), "Define X1 side mount holes before building x1_gauge");
    x1_gauge();
}
else if (part == "gotek_gauge") {
    assert(!is_undef(gotek_width),  "Measure gotek_width before building gotek_gauge");
    assert(!is_undef(gotek_height), "Measure gotek_height before building gotek_gauge");
    gotek_gauge();
}
else if (part == "skeleton") {
    assert(!is_undef(x1_bay_clear_width),  "Measure x1_bay_clear_width before building skeleton");
    assert(!is_undef(x1_bay_clear_height), "Measure x1_bay_clear_height before building skeleton");
    skeleton_gauge();
}
else if (part == "bezel") {
    assert(!is_undef(gotek_width),  "Measure gotek_width before building bezel");
    assert(!is_undef(gotek_height), "Measure gotek_height before building bezel");
    bezel(bay_w = x1_bay_clear_width,
          z0 = (x1_bay_clear_height + x1_panel_top_over) - bezel_base_h,
          base_w = bezel_base_w, base_h = bezel_base_h, base_t = bezel_base_t,
          face_w = bezel_face_w, face_h = bezel_face_h, face_t = bezel_face_t,
          open_x = gotek_pos_x, open_z = gotek_pos_z,
          open_w = gotek_width, open_h = gotek_height, open_clear = bezel_open_clear,
          pin_pos = pin_pos, pin_d = pin_d, pin_len = pin_len);
}
else if (part == "half") {
    // 左の「外板＋内板＋端板＋全ネジ穴/ピン穴」だけ切り出す（確認用・印刷節約）。
    // 幅を内板の右端(gotek_pos_x)までに絞り、中央の桟・×ブレースは含めない。
    intersection() {
        mount_body();
        translate([-1, -10, -1])
            cube([gotek_pos_x + 2, x1_bay_clear_depth + 20, x1_bay_clear_height + 2]);
    }
}

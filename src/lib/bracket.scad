// =============================================================
// bracket.scad — マウンタ本体（責務: 隙間を埋め Gotek を保持する構造）
// =============================================================
// Phase 3（板分離版）: 上から見ると 4枚の縦板＋底板。
//   +-+-------+-+
//   | | GOTEK | |   左右それぞれ「外板(ベイ側面)＋内板(Gotek密着)」の2枚、
//   | |       | |   間は空洞。外板=X1取付(ボス+タッピング)、内板=Gotek保持(通し穴)。
//   +-+-------+-+
//   +-----------+   底板（全幅）で4枚を連結し、Gotek を前面開口の高さに載せる。
//
// 前面(Y=0)と Gotek 上面は開放、背面はケーブル用に開放。
// すべて引数渡し。剛性リブ・内板の高さ最適化は次イテレーション。
// -------------------------------------------------------------
use <x1_interface.scad>

// 底の×ブレース（Gotek下のせん断剛性）。矩形 [x0,x1]×[y0,y1] に幅 w の×を高さ h で。
module floor_x_brace(x0, x1, y0, y1, w, h) {
    cx = (x0 + x1) / 2;  cy = (y0 + y1) / 2;
    len = sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0));
    ang = atan2(y1 - y0, x1 - x0);
    linear_extrude(h)
        for (a = [ang, -ang])
            translate([cx, cy]) rotate(a) square([len, w], center = true);
}

// 上辺を削るソリッド（difference 用）。前後端は bay_h で残し、中央を drop 下げ、
// kf/kb から slope の斜めで遷移する。X 方向に全幅貫通。
module top_cut_profile(bay_w, bay_h, bay_d, kf, kb, drop, slope) {
    tk = bay_h - drop;
    pts = [
        [0, bay_h], [kf, bay_h], [kf + slope, tk],
        [bay_d - kb - slope, tk], [bay_d - kb, bay_h], [bay_d, bay_h],
        [bay_d, bay_h + 10], [0, bay_h + 10],
    ];
    translate([-1, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(bay_w + 2)
                polygon(pts);
}

module bracket(bay_w, bay_h, bay_d,
               gotek_w, gotek_h, gotek_d,
               gx, gy, gz,
               mount_y, mount_z,
               ghole_y, ghole_z,
               through_d, driver_d, tap_d, tap_depth, boss_d, boss_len,
               outer_wall, inner_wall, rib_y, rib_t, end_t, brace_w, brace_margin,
               top_kf, top_kb, top_drop, top_slope,
               front_end_t, pin_pos, pin_hole_d, pin_hole_depth, fit, insertion) {

    // 板の X 位置
    lo0 = insertion;                 // 左外板 外面
    ro1 = bay_w - insertion;         // 右外板 外面
    li1 = gx - fit;                  // 左内板 内面（Gotek 左面に fit 隙間）
    ri0 = gx + gotek_w + fit;        // 右内板 内面（Gotek 右面に fit 隙間）

    // ×ブレースの収まる box（内板外面の手前まで＝食い込ませつつ突き抜けない / 前後マージン）
    bx0 = li1 - inner_wall + 0.3;
    bx1 = ri0 + inner_wall - 0.3;
    by0 = brace_margin;
    by1 = bay_d - brace_margin;

    difference() {
        union() {
            // 外板（左右・全高）
            translate([lo0, 0, 0])              cube([outer_wall, bay_d, bay_h]);
            translate([ro1 - outer_wall, 0, 0]) cube([outer_wall, bay_d, bay_h]);
            // 内板（左右・全高）
            translate([li1 - inner_wall, 0, 0]) cube([inner_wall, bay_d, bay_h]);
            translate([ri0, 0, 0])              cube([inner_wall, bay_d, bay_h]);
            // 底リブ（桟）: 前面＋ネジ穴Y で4枚を連結＋Gotek台。全面ベタにしない
            for (ry = rib_y)
                translate([lo0, ry, 0]) cube([ro1 - lo0, rib_t, gz]);
            // 剛性UP(1)＋前面ピン受け: 前面端板は厚め(front_end_t)、背面は end_t
            for (sx = [[lo0, li1], [ri0, ro1]]) {
                translate([sx[0], 0, 0])             cube([sx[1] - sx[0], front_end_t, bay_h]);
                translate([sx[0], bay_d - end_t, 0]) cube([sx[1] - sx[0], end_t, bay_h]);
            }
            // 剛性UP(2): Gotek下の×ブレース。box でクリップして内板からのハミ出しを除去
            // （端は内板に食い込み、外面手前で止まる＝突き抜けない）。
            intersection() {
                floor_x_brace(bx0, bx1, by0, by1, brace_w, gz);
                translate([bx0, by0, -0.1]) cube([bx1 - bx0, by1 - by0, gz + 0.2]);
            }
            // X1 取付ボス（外板内面から空洞側へ）
            x1_tap_bosses(bay_w = bay_w, mount_y = mount_y, mount_z = mount_z,
                          boss_d = boss_d, boss_len = boss_len,
                          outer_wall = outer_wall, insertion = insertion);
        }

        // X1 取付タッピング下穴
        x1_tap_holes(bay_w = bay_w, mount_y = mount_y, mount_z = mount_z,
                     pilot_d = tap_d, depth = tap_depth, insertion = insertion);

        // Gotek 側面 M3 保持（内板=通し穴 / 外板=ドライバー差し込み大穴）
        gotek_clamp_holes(bay_w = bay_w, hole_y = ghole_y, z = gz + ghole_z, gy = gy,
                          through_d = through_d, driver_d = driver_d,
                          outer_wall = outer_wall, insertion = insertion);

        // 上辺プロファイル: 中央を下げて天井金具クリアランス（前後端は残す）
        top_cut_profile(bay_w, bay_h, bay_d, top_kf, top_kb, top_drop, top_slope);

        // 前面パネル ハメ込み用のピン受け穴（前面端板に Y 方向）
        for (p = pin_pos)
            translate([p[0], -1, p[1]]) rotate([-90, 0, 0])
                cylinder(d = pin_hole_d, h = pin_hole_depth + 1);
    }
}

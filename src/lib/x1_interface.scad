// =============================================================
// x1_interface.scad — X1 取付フィーチャ + Gotek 保持穴（穴/ボス ソリッド）
// =============================================================
// bracket.scad の union()/difference() 側から呼ぶ。
//   - x1_tap_bosses : 外板内面から空洞側へ出す M3 タッピングボス（union）
//   - x1_tap_holes  : ボスへ通すタッピング下穴（difference）
//   - gotek_through : Gotek 側面 M3 への通し穴（difference）
// すべて引数渡し。穴は外面側から内側へ（左右別方向）。
// -------------------------------------------------------------

// X1 取付ボス（外板の内面から空洞側へ。タッピング深さを稼ぐ）
module x1_tap_bosses(bay_w, mount_y, mount_z, boss_d, boss_len, outer_wall, insertion) {
    eps = 0.01;
    for (yy = mount_y, zz = mount_z) {
        translate([insertion + outer_wall - eps, yy, zz])
            rotate([0, 90, 0])  cylinder(d = boss_d, h = boss_len);     // 左: 内向き +X
        translate([bay_w - insertion - outer_wall + eps, yy, zz])
            rotate([0, -90, 0]) cylinder(d = boss_d, h = boss_len);     // 右: 内向き -X
    }
}

// X1 取付タッピング下穴（外面から内側へ。外板＋ボス内に収まる深さ）
module x1_tap_holes(bay_w, mount_y, mount_z, pilot_d, depth, insertion) {
    eps = 0.01;
    for (yy = mount_y, zz = mount_z) {
        translate([insertion - eps, yy, zz])
            rotate([0, 90, 0])  cylinder(d = pilot_d, h = depth);       // 左外面から +X
        translate([bay_w - insertion + eps, yy, zz])
            rotate([0, -90, 0]) cylinder(d = pilot_d, h = depth);       // 右外面から -X
    }
}

// Gotek 保持: 内板にネジ通し穴(through_d) + 外板にドライバー差し込み用の大穴。
// ネジ頭は空洞側に来るので、外板の大穴からドライバーを差し込んで締める。
module gotek_clamp_holes(bay_w, hole_y, z, gy, through_d, driver_d, outer_wall, insertion) {
    eps = 0.01;
    for (yy = hole_y) {
        y = gy + yy;
        // ネジ通し穴（全幅貫通＝実際は左右内板を貫く）
        translate([-1, y, z]) rotate([0, 90, 0])
            cylinder(d = through_d, h = bay_w + 2);
        // 左外板: ドライバー差し込み大穴
        translate([insertion - eps, y, z]) rotate([0, 90, 0])
            cylinder(d = driver_d, h = outer_wall + 1 + eps);
        // 右外板: ドライバー差し込み大穴
        translate([bay_w - insertion - outer_wall - eps, y, z]) rotate([0, 90, 0])
            cylinder(d = driver_d, h = outer_wall + 1 + 2 * eps);
    }
}

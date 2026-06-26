// =============================================================
// bezel.scad — 前面ベゼル（Phase 6）
// =============================================================
// 2段重ね: マウンタ側=ベース板(2mm・大) + 手前=化粧板(3mm・小, 上下左右2mm内)。
// Gotek 前面がそのまま出る矩形開口（外形 102×25）を両板に貫通で開ける。
// マウンタ座標で配置（Y=0=前面、手前が Y- 方向）。
// マウンタへの接続（ネジ/スナップ）は次段階。
// すべて引数渡し。
// -------------------------------------------------------------

// z0 = ベース板の下辺 Z。開口は Gotek 外形位置に合わせる。
// overlap: 本体一体化時にマウンタ前面(Y=0)へ食い込ませる接合代（単体出力は 0）。
// pin_pos: 本体へ差し込むハメ込みピンの [X,Z]（裏 Y=0 から本体側 +Y へ突出）。
module bezel(bay_w, z0,
             base_w, base_h, base_t, face_w, face_h, face_t,
             open_x, open_z, open_w, open_h, overlap = 0, open_clear = 0,
             pin_pos = [], pin_d = 0, pin_len = 0) {
    face_z0 = z0 + (base_h - face_h) / 2;   // 上下中央（左右も中央）
    difference() {
        union() {
            // ベース板（大・マウンタ側 Y=-base_t..overlap。overlap だけ本体へ食い込む）
            translate([(bay_w - base_w) / 2, -base_t, z0])
                cube([base_w, base_t + overlap, base_h]);
            // 化粧板（小・手前）。base 側へ 0.5 食い込ませて確実に融合（面一接触を避ける）
            translate([(bay_w - face_w) / 2, -(base_t + face_t), face_z0])
                cube([face_w, face_t + 0.5, face_h]);
        }
        // Gotek 開口（両板を Y 方向に貫通）。open_clear で上下左右に拡大（中心は不変）
        translate([open_x - open_clear, -(base_t + face_t) - 1, open_z - open_clear])
            cube([open_w + 2 * open_clear, base_t + face_t + 2 + overlap, open_h + 2 * open_clear]);
    }
    // ハメ込みピン（裏 Y=0 から本体側 +Y へ。ベース板へ少し食い込ませ面一接触を回避）
    for (p = pin_pos)
        translate([p[0], -0.5, p[1]]) rotate([-90, 0, 0])
            cylinder(d = pin_d, h = pin_len + 0.5);
}

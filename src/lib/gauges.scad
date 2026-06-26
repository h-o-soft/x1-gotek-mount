// =============================================================
// gauges.scad — 検証用ゲージ群（Phase 4）
// =============================================================
// 相対位置を安価に検証するための段階ゲージ。
// すべて引数渡し。校正片(calibration_coupon)のみ X1/Gotek 寸法に
// 依存しないため Phase 0 から実装済み（配管確認も兼ねる）。
//
// 注意: 印刷時は本体と材料・プロセスを統一し、検証対象の穴・嵌合面が
// 本体と同じ積層方向になる向きで造形すること。
// -------------------------------------------------------------

// 校正片: ネジ各用途の穴を1列に並べたテスト板。
// 実機で各穴のはめ合いを確認し、params の径を校正する。
module calibration_coupon(through_d, pilot_d, insert_d, head_d, t = 4, pitch = 10) {
    holes = [through_d, pilot_d, insert_d, head_d];
    n = len(holes);
    w = pitch * (n + 1);
    difference() {
        cube([w, pitch * 2, t]);
        for (i = [0 : n - 1])
            translate([pitch * (i + 1), pitch, -1])
                cylinder(d = holes[i], h = t + 2);
    }
}

// X1 取付ゲージ: X1 穴間隔だけを保持した細長片（Phase 4 で実装）
module x1_gauge(/* holes_xy, through_d : Phase 1/4 */) {
    // Phase 4 で実装
}

// Gotek 保持部ゲージ: 側面ネジ穴・保持面のみ（Phase 4 で実装）
module gotek_gauge(/* gotek_width, screw_xy : Phase 1/4 */) {
    // Phase 4 で実装
}

// 骨格ゲージ: 全幅・全高を薄くした枠（X1取付穴とGotek前面位置の関係確認）
module skeleton_gauge(/* bay_width, bay_height, ... : Phase 1/4 */) {
    // Phase 4 で実装
}

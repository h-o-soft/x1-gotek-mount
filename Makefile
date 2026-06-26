# =============================================================
# Makefile — OpenSCAD ヘッドレス出力
# =============================================================
# OpenSCAD を呼ぶ。PATH に無ければ `make OPENSCAD=/path/to/openscad` で上書き。
# レシピ行はスペースではなく TAB であること（Make の必須仕様）。
# -------------------------------------------------------------
OPENSCAD ?= openscad
OSFLAGS  ?= --hardwarnings --check-parameters=true --check-parameter-ranges=true
DEPS      = src/mount.scad src/params.scad $(wildcard src/lib/*.scad)

.PHONY: all mount bezel half calibration x1-gauge gotek-gauge skeleton preview clean
.DEFAULT_GOAL := mount

all: mount

build:
	mkdir -p $@

# プレビューPNG（Gotek参照を半透明で重ねた等角図 + 上面図）
preview: | build
	$(OPENSCAD) --imgsize=1100,800 --projection=ortho \
	  --camera=0,0,0,62,0,38,700 --autocenter --viewall \
	  -D 'part="mount"' -o build/mount_iso.png src/mount.scad
	$(OPENSCAD) --imgsize=1000,700 --projection=ortho \
	  --camera=0,0,0,0,0,0,700 --autocenter --viewall \
	  -D 'part="mount"' -o build/mount_top.png src/mount.scad

# 出力対象は -D 'part="..."' で切替（% が part 名 = STL ファイル名）
build/%.stl: $(DEPS) | build
	$(OPENSCAD) $(OSFLAGS) -D 'part="$*"' -o $@ src/mount.scad

mount:       build/mount.stl
bezel:       build/bezel.stl
half:        build/half.stl
calibration: build/calibration.stl
x1-gauge:    build/x1_gauge.stl
gotek-gauge: build/gotek_gauge.stl
skeleton:    build/skeleton.stl

clean:
	rm -rf build

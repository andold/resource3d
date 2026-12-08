/*
	중간 지지대: 배치 래퍼 (#88, knife-before.scad 의 basis1p / basis2p, basis#37.scad 의 basis3p 수용)
	위치/회전/대칭만 하고 형상은 두지 않는다
	지지대 로컬 좌표: 판은 xy 평면 (x 0 ~ 기초.길이, y 0 ~ 상판 세로), 두께는 z
	몸체 좌표: 지지대 두 장이 xz 평면에 기초.각도.앞 만큼 기울어 서고, 상판이 그 위에 얹힌다
*/
include	<../knife-data.scad>

use <../table-top/table-top.scad>

//	지지대 판을 x 방향으로 뒤집는다 (왼쪽 지지대용). 뒤집은 뒤에도 x 는 0 ~ 기초.길이
module middle_support_mirror_p(data = DEFAULT) {
	translate([data["기초.길이"], 0, 0])
	mirror([1, 0, 0])
	children();
}

//	오른쪽 지지대를 세운다 (y = 상판.크기.x 쪽)
//	왼쪽 지지대와 xz 단면이 겹치도록 이동한다 (어떤 기초.각도.앞 에서도)
//		x = (기초.중복 - 기초.길이) * cos(앞), z = 기초.중복 - 기초.길이 * sin(앞)
module middle_support_right_p(data = DEFAULT) {
	angle = data["기초.각도.앞"];
	translate([(data["기초.중복"] - data["기초.길이"]) * cos(angle), data["상판.크기"].x, data["기초.중복"] - data["기초.길이"] * sin(angle)])
	rotate([0, 180 - angle, 0])
	rotate([0, 0, 180])
	rotate([90, 0, 0])
	children();
}

//	왼쪽 지지대를 세운다 (y = 0 쪽). 판은 middle_support_mirror_p 로 뒤집은 것을 받는다
module middle_support_left_p(data = DEFAULT) {
	translate([data["기초.중복"] * cos(data["기초.각도.앞"]), 0, 0])
	rotate([90, 0, 0])
	translate([0, data["기초.중복"], 0])
	rotate([0, 0, data["기초.각도.앞"] + 180])
	children();
}

//	상판을 지지대 위에 기울여 얹는다
module middle_support_table_top_p(data = DEFAULT) {
	y = data["기초.중복"];
	angle = data["기초.각도.앞"];

	translate([y * cos(angle), 0, y])
	rotate([0, angle, 0])
	translate([tableTopSize(undef, undef, undef, data).y, 0, 0])
	rotate([0, 0, 90])
	children();
}

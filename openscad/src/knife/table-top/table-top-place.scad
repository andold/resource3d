/*
	상판: 배치 래퍼 (#88). 위치/회전만 하고 형상은 두지 않는다
	상판 로컬 좌표: 원점은 상판 좌하단 바닥, x 는 칼구멍 가로, y 는 칼구멍 세로, z 는 두께 방향
*/
include	<../../common/constants.scad>
include	<../knife-data.scad>

use <punch.scad>

//	칼구멍 영역의 원점(좌하단)으로 옮긴다
module table_top_punch_p(margin) {
	translate([margin, margin, 0])
	children();
}

//	손잡이 가이드 위치: 식도 구멍들을 thick 만큼 둘러싼다
module table_top_handle_p(thick, margin, delta, data) {
	translate([margin + chefsInfo(delta, data)[0] - thick, margin - thick, 0])
	children();
}

//	빵칼 등받이 위치: 빵칼 구멍 시작점(칼구멍 영역 원점 + 빵칼.시작)에 맞춘다
module table_top_bread_back_p(thick, margin, data) {
	translate([margin + data["칼구멍.빵칼.시작"], margin - thick / 2 + data["상판.등받이.두께"], thick])
	children();
}

//	좌우 끝면 나사구멍 위치: side = 0 왼쪽, 1 오른쪽 / row = 0 앞, 1 뒤
module table_top_hole_p(base, thick, side, row) {
	translate([side == 0 ? -EPSILON : base.x + EPSILON, row == 0 ? thick / 2 : base.y - thick / 2, thick / 2])
	rotate([0, side == 0 ? 90 : -90, 0])
	children();
}

//	서명 위치: 상판 윗면, 손잡이 가이드 왼쪽의 칼구멍 앞 여백 (오른쪽 정렬)
module table_top_sign_p(thick, margin, delta, data) {
	translate([margin + chefsInfo(delta, data)[0] - thick - margin / 2, margin / 4, thick])
	children();
}

//	확인용 식도(유령) 위치: 손잡이 가이드 위에 거꾸로 세운다
module table_top_ghost_p(margin, delta, data) {
	p = data["상판.유령칼.날"];
	translate([chefsInfo(delta, data)[0] + margin + 44.5, margin + 23.5, -p[2] / 2 + data["상판.손잡이.높이"] + 1])
	rotate([0, 0, 180])
	children();
}

/*
	상판: 형상 (#88, top/landscape.scad 수용)
	배치는 table-top-place.scad 의 table_top_*_p 래퍼가 맡는다
*/
use <MCAD/boxes.scad>

include	<../../common/constants.scad>
include	<../knife-data.scad>
use <../../common/library.scad>
use <../../common/library_text.scad>

use <punch.scad>
use <table-top-place.scad>
use <../../common/utils.scad>

PALETTE = [
	[0.3, 0.1, 0.0, 0.5],	//	갈색, 칼손잡이
	[0.5, 0.5, 0.5, 0.5],	//	회색, 칼날
	[0.9, 0.9, 0.9, 1.0],	//	흰색, 상판
	[0.0, 0.0, 0.9, 0.5],	//	파랑
	[0.0, 0.0, 0.0, 0.0]	//	검정 투명, 호환성 예약
];

//	한글 색 이름 → OpenSCAD color() 이름. 표에 없으면 그대로 쓴다 ("yellow", "#ff0" 등)
COLOR_NAME = object([
	["노랑",	"yellow"	],
	["빨강",	"red"		],
	["파랑",	"blue"		],
	["초록",	"green"		],
	["검정",	"black"		],
	["흰색",	"white"		],
	["회색",	"gray"		],
	["갈색",	"brown"		]
]);
function colorName(name) = is_undef(COLOR_NAME[name]) ? name : COLOR_NAME[name];

//	인자가 없으면 data 의 값을 쓴다
function tableTopThick(thick, data)	= is_undef(thick) ? data["상판.크기"].z : thick;
function tableTopMargin(margin, data)	= is_undef(margin) ? data["상판.여백"] : margin;
function tableTopDelta(delta, data)	= is_undef(delta) ? data["칼구멍.간격"] : delta;

// export: 상판 외곽 크기
function tableTopSize(thick, margin, delta, data = DEFAULT) = let(
	m = tableTopMargin(margin, data)
)	coreSize(tableTopDelta(delta, data), tableTopThick(thick, data), data) + [m * 2, m * 2, 0];

//	확인용 식도: p = [날두께, 날너비, 날길이], q = 손잡이
module chefsKnife(p, q) {
	difference() {
		union() {
			color("White", 1.0)	cube(p, true);
			note_type_1([p[0], p[1], p[2]]);
		}
		translate([0, 0, -p[2] / 1.8])
			rotate([15, 0, 0]) {
				cube([p[0] + 1, p[1], p[2] * 2], true);
			}
	}
	translate([0, (p[1] - q[1]) / 2, p[2] / 2 + q[2] / 2]) cube(q, true);
}

//	상판 본체
module table_top_plate(base, thick, data) {
	echo(str("상판 본체::", parent_module(0), ".", parent_module(1), "(", base, ")"));

	translate([base.x / 2, base.y / 2, thick / 2])
	roundedBox(base, data["상판.모서리반경"], true, $fn = FN);
	note_type_1([base.x, base.y, base.z]);
}

//	서명: 윗면 돋을새김. 원점은 글자 오른쪽 기준선
module table_top_sign(data) {
	echo(str("서명::", parent_module(0), ".", parent_module(1), "(", data["상판.서명"], ")"));

	color(colorName(data["상판.서명.색상"]))
	linear_extrude(data["상판.서명.두께"], center = false, slices = $preview ? 20 : 16 * 4)
	text(data["상판.서명"], size = data["상판.서명.크기"], halign = "right", $fn = FN);
}

//	손잡이 가이드 + 손잡이 등받이. 원점은 가이드의 좌하단
module table_top_handle(base, thick, margin, delta, data) {
	x = chefsInfo(delta, data)[1] + thick * 2;
	y = base.y / 2;
	z = data["상판.손잡이.높이"];
	back = [x, data["상판.등받이.두께"], data["상판.등받이.높이"]];
	echo(str("손잡이 가이드::", parent_module(0), ".", parent_module(1), "(", [x, y, z], ", ", back, ")"));

	roundedBoxNotCenter([x, y, z], 2, true);
	note_type_1([x, y, z]);

	// 손잡이 등받이
	translate([0, margin - thick + data["상판.등받이.두께"], z]) {
		roundedBoxNotCenter(back, 0.5, true);
		note_type_1(back);
	}
}

//	빵칼 등받이. 원점은 등받이의 좌하단
module table_top_bread_back(data) {
	size = [data["상판.빵칼등받이.길이"], data["상판.등받이.두께"], data["상판.등받이.높이"]];
	echo(str("빵칼 등받이::", parent_module(0), ".", parent_module(1), "(", size, ")"));

	roundedBoxNotCenter(size, 0.5, true);
	note_type_2("빵칼 등받이", size);
}

//	나사구멍 하나 (z 방향)
module table_top_hole(data) {
	cylinder(data["상판.나사.깊이"], RADIUS_HOLE_NUT_25, RADIUS_HOLE_NUT_25, $fn = $preview ? 16 : 360);
}

//	확인용 식도 (유령)
module table_top_ghost(data) {
	%chefsKnife(data["상판.유령칼.날"], data["상판.유령칼.손잡이"]);
}

//	상판 조립: 형상 모듈을 배치 래퍼로 얹는다
module table_top(thick, margin, delta, data = DEFAULT) {
	t = tableTopThick(thick, data);
	m = tableTopMargin(margin, data);
	d = tableTopDelta(delta, data);
	base = tableTopSize(t, m, d, data);	//	상판
	echo(str("상판::", parent_module(0), ".", parent_module(1), "(", t, ", ", m, ", ", d, ")"), base = base);

	difference() {
		union() {
			table_top_plate(base, t, data);

			table_top_sign_p(t, m, d, data)
			table_top_sign(data);

			table_top_handle_p(t, m, d, data)
			table_top_handle(base, t, m, d, data);

			table_top_bread_back_p(t, m, data)
			table_top_bread_back(data);
		}

		// 칼구멍: 상판과 손잡이 가이드를 함께 관통한다
		table_top_punch_p(m)
		translate([0, 0, -EPSILON])
		punch(undef, data["상판.손잡이.높이"] + EPSILON * 2, d, data);

		// 나사구멍
		for (side = [0, 1], row = [0, 1])
			table_top_hole_p(base, t, side, row)
			table_top_hole(data);
	}

	table_top_ghost_p(m, d, data)
	table_top_ghost(data);
}

table_top();

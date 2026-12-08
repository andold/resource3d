/*
	하부 지지대: 배치 래퍼 (#88, body/under#38.scad 의 조립/출력 배치 수용)
	위치/회전/대칭만 하고 형상은 두지 않는다
*/
include	<../knife-data.scad>

//	미리보기/출력판 배치 값. 부품 모양은 바뀌지 않고 놓이는 위치만 바뀐다
BOTTOM_SUPPORT_LAYOUT = object([
	["유령몸체.x",		32				],	//	bottom_support_ghost_body_p 의 유령 몸체 x 위치
	["하부.위치",		[220, 256]		],	//	하부 지지대 위치 [x, y 반경] → [x, y 반경 * sin(기초.각도.옆), 0]
	["연결대2.y",		16				],	//	연결대 2(UNDER⑪) y 위치 = ocos - thick - 이 값
	["출력.기둥틀",		[64, -6]		],	//	출력판 위치 [x, y]
	["출력.연결대1",	[-32, 16]		],	//	[x, y], z 는 다리.두께
	["출력.연결대2",	[-16, 16]		]	//	[x, y], z 는 다리.두께
]);

//	공용 계산
function bottomSupportHeight(data) = data["벽.위치.1"].y + data["벽.위치.2"].y + data["다리.두께"];	//	기둥 높이
function bottomSupportOutter(data) = data["상판.크기"].x + data["다리.두께"] * 4;	//	외경 = 내경(상판.크기.x + 두께 * 2) + 두께 * 2
function bottomSupportOcos(data) = bottomSupportOutter(data) * cos(data["기초.각도.옆"]);	//	외경 코사인
function bottomSupportTsin(data) = data["다리.두께"] * sin(data["기초.각도.옆"]);	//	두께 사인

//	─── 기둥틀 (UNDER④ = 기둥 ① + 기둥 ② + 가로대 ③) ───
//	앞 기둥 (UNDER①)
module bottom_support_post1_p(data = DEFAULT) {
	translate([0, -data["다리.두께"], 0])
	children();
}

//	뒤 기둥 (UNDER②): 앞 기둥을 y 로 뒤집어 반대편에 둔다
module bottom_support_post2_p(data = DEFAULT) {
	translate([0, data["상판.크기"].x + data["다리.두께"] * 3, 0])
	mirror([0, 1, 0])
	children();
}

//	기둥틀 가로대 (UNDER③): 아래 단 높이에 걸친다
module bottom_support_post_bar_p(data = DEFAULT) {
	translate([0, -data["다리.두께"], data["벽.위치.1"].y - data["다리.두께"]])
	children();
}

//	─── 다리틀 (UNDER⑧ = 다리 ⑤ + 다리 ⑥ + 가로대 ⑦) ───
//	가까운 다리 (UNDER⑤)
module bottom_support_leg1_p(data = DEFAULT) {
	translate([0, bottomSupportTsin(data), 0])
	children();
}

//	먼 다리 (UNDER⑥)
module bottom_support_leg2_p(data = DEFAULT) {
	translate([0, bottomSupportOcos(data) - data["다리.두께"], 0])
	children();
}

//	다리틀 가로대 (UNDER⑦): 아래 단 높이로 들어 올린다
module bottom_support_leg_bar_p(data = DEFAULT) {
	translate([0, bottomSupportTsin(data), data["벽.위치.1"].y - data["다리.두께"]])
	children();
}

//	─── 하부 지지대 전체 (UNDER⑫ = 기둥틀 + 다리틀 + 연결대 ⑩ ⑪) ───
//	기둥틀: 기초.각도.옆 만큼 돌린다
module bottom_support_post_frame_p(data = DEFAULT) {
	rotate([0, 0, data["기초.각도.옆"]])
	translate([0, data["다리.두께"], 0])
	children();
}

//	다리틀: 다리.거리 만큼 뒤로
module bottom_support_leg_frame_p(data = DEFAULT) {
	translate([-data["다리.거리"], 0, 0])
	children();
}

//	연결대 1 (UNDER⑩)
module bottom_support_link1_p(data = DEFAULT) {
	translate([-data["다리.거리"], data["다리.두께"], data["벽.위치.1"].y - data["다리.두께"] * 2])
	children();
}

//	연결대 2 (UNDER⑪)
module bottom_support_link2_p(data = DEFAULT) {
	translate([-data["다리.거리"], bottomSupportOcos(data) - data["다리.두께"] - BOTTOM_SUPPORT_LAYOUT["연결대2.y"], data["벽.위치.1"].y - data["다리.두께"] * 2])
	children();
}

//	─── 미리보기 / 출력판 ───
//	하부 지지대 전체를 몸체 아래에 둔다
module bottom_support_p(data = DEFAULT) {
	translate([BOTTOM_SUPPORT_LAYOUT["하부.위치"].x, BOTTOM_SUPPORT_LAYOUT["하부.위치"].y * sin(data["기초.각도.옆"]), 0])
	children();
}

//	유령 몸체: 기초.각도.옆 만큼 돌려 벽 높이에 둔다
module bottom_support_ghost_body_p(data = DEFAULT) {
	translate([BOTTOM_SUPPORT_LAYOUT["유령몸체.x"], 0, 0])
	rotate([0, 0, data["기초.각도.옆"]])
	translate([0, 0, data["벽.위치.1"].y + data["벽.위치.2"].y])
	children();
}

//	출력판: 틀은 옆으로 눕힌다
module bottom_support_print_post_frame_p(data = DEFAULT) {
	translate([BOTTOM_SUPPORT_LAYOUT["출력.기둥틀"].x, BOTTOM_SUPPORT_LAYOUT["출력.기둥틀"].y, 0])
	rotate([0, -90, 0])
	children();
}

module bottom_support_print_leg_frame_p(data = DEFAULT) {
	rotate([0, -90, 0])
	children();
}

//	출력판: 연결대는 뒤집어 세로로 놓는다
module bottom_support_print_link1_p(data = DEFAULT) {
	translate([BOTTOM_SUPPORT_LAYOUT["출력.연결대1"].x, BOTTOM_SUPPORT_LAYOUT["출력.연결대1"].y, data["다리.두께"]])
	rotate([180, 0, 90])
	children();
}

module bottom_support_print_link2_p(data = DEFAULT) {
	translate([BOTTOM_SUPPORT_LAYOUT["출력.연결대2"].x, BOTTOM_SUPPORT_LAYOUT["출력.연결대2"].y, data["다리.두께"]])
	rotate([180, 0, 90])
	children();
}

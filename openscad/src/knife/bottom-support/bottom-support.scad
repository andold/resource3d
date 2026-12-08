/*
	하부 지지대: 형상 (#88, body/under#38.scad 수용)
	조각(기둥, 다리, 가로대, 연결대)은 각자 로컬 좌표에 그리고,
	틀로 모으는 이동/회전/대칭과 출력판 배치는 bottom-support-place.scad 가 맡는다

	조각 대응: 기둥 = UNDER①②, 기둥틀 가로대 = UNDER③, 다리 = UNDER⑤⑥, 다리틀 가로대 = UNDER⑦,
		연결대 = UNDER⑨, 연결대 1/2 = UNDER⑩⑪
*/
include	<../../common/constants.scad>
include	<../knife-data.scad>
use <../../common/library.scad>
use <../../common/library_text.scad>
use <../../common/library_cube.scad>

use <bottom-support-place.scad>

//	연결대 길이
function bottomSupportLink1Length(data) = data["다리.거리"] + data["다리.가로대.여유"] + data["다리.두께"] * cos(data["기초.각도.옆"]);
function bottomSupportLink2Length(data) = data["다리.거리"] + data["다리.가로대.여유"] - bottomSupportOutter(data) * sin(data["기초.각도.옆"]) - data["다리.가로대.줄임"];

//	기둥: 벽 높이 + 두께. 윗부분에 y 방향 보스와 가로 나사구멍
module bottom_support_post(name, data = DEFAULT) {
	thick = data["다리.두께"];
	z = bottomSupportHeight(data);
	r = data["다리.보스.반지름"];
	echo(str("기둥::", parent_module(0), ".", parent_module(1), "(", name, ")"), size = [thick, thick, z]);

	difference() {
		union() {
			cube_type_7([thick, thick, z]);
			translate([thick / 2 + data["다리.보스.오프셋"], 0, z - thick / 2 + 0])
			rotate([-90, 0, 0])
				cylinder(thick, r, r);
		}
		note_type_2(name, [thick, thick, z]);
		translate([thick / 2 + data["다리.보스.오프셋"], 0, z - thick / 2 + 0])
			rotate([-90, 0, 0])
			casting_black_25(z, false);
	}
}

//	가로대: y 방향 length, 다리.나사.간격 마다 z 방향 나사구멍
module bottom_support_bar(name, length, data = DEFAULT) {
	thick = data["다리.두께"];
	z = bottomSupportHeight(data);
	echo(str("가로대::", parent_module(0), ".", parent_module(1), "(", name, ")"), size = [thick, length, thick]);

	difference() {
		union() {
			cube_type_7([thick, length, thick]);
			note_type_2(name, [thick, length, thick]);
		}
		for (cx = [thick:data["다리.나사.간격"]:length - thick * 3])
		translate([thick / 2, thick + cx, -thick])
		rotate([0, 0, 90])
		casting_black_25(z, false);
	}
}

//	다리: 아래 단 높이
module bottom_support_leg(name, data = DEFAULT) {
	thick = data["다리.두께"];
	height1st = data["벽.위치.1"].y;
	echo(str("다리::", parent_module(0), ".", parent_module(1), "(", name, ")"), size = [thick, thick, height1st]);

	cube_type_7([thick, thick, height1st]);
	note_type_2(name, [thick, thick, height1st]);
}

//	연결대: x 방향 length, 양 끝에 z 방향 보스와 나사구멍
module bottom_support_link(name, length, data = DEFAULT) {
	thick = data["다리.두께"];
	r = data["다리.보스.반지름"];
	v = [length, thick, thick];
	echo(str("연결대::", parent_module(0), ".", parent_module(1), "(", name, ")"), size = v);

	difference() {
		union() {
			cube_type_7(v);
			note_type_2(name, v);
			translate([v.z / 2, v.z / 2, 0])
			cylinder(v.z, r, r);
			translate([v.x - v.z / 2, v.z / 2, 0])
			cylinder(v.z, r, r);
			note_type_2("...", v);
		}
		translate([v.z / 2, v.z / 2, 0])
			casting_black_25(v.z, false);
		translate([v.x - v.z / 2, v.z / 2, 0])
			casting_black_25(v.z, false);
	}
}

//	기둥틀 (UNDER④)
module bottom_support_post_frame(data = DEFAULT) {
	bottom_support_post1_p(data)		bottom_support_post("UNDER①", data);
	bottom_support_post2_p(data)		bottom_support_post("UNDER②", data);
	bottom_support_post_bar_p(data)	bottom_support_bar("UNDER③", bottomSupportOutter(data), data);
}

//	다리틀 (UNDER⑧)
module bottom_support_leg_frame(data = DEFAULT) {
	bottom_support_leg1_p(data)		bottom_support_leg("UNDER⑤", data);
	bottom_support_leg2_p(data)		bottom_support_leg("UNDER⑥", data);
	bottom_support_leg_bar_p(data)	bottom_support_bar("UNDER⑦", bottomSupportOcos(data) - bottomSupportTsin(data), data);
}

//	하부 지지대 전체 (UNDER⑫)
module bottom_support_assembly(data = DEFAULT) {
	bottom_support_post_frame_p(data)	bottom_support_post_frame(data);
	bottom_support_link1_p(data)		bottom_support_link("UNDER⑩", bottomSupportLink1Length(data), data);
	bottom_support_link2_p(data)		bottom_support_link("UNDER⑪", bottomSupportLink2Length(data), data);
	bottom_support_leg_frame_p(data)	bottom_support_leg_frame(data);
}

//	출력판 배치
module bottom_support_print(data = DEFAULT) {
	bottom_support_print_post_frame_p(data)	bottom_support_post_frame(data);
	bottom_support_print_leg_frame_p(data)	bottom_support_leg_frame(data);
	bottom_support_print_link1_p(data)		bottom_support_link("UNDER⑩", bottomSupportLink1Length(data), data);
	bottom_support_print_link2_p(data)		bottom_support_link("UNDER⑪", bottomSupportLink2Length(data), data);
}

bottom_support_print();

/*
	중간 지지대: 형상 (#88, body/basis#37.scad 의 basis01_type_4_right 수용)
	지지대 판 한 장을 로컬 좌표(xy 평면, 두께 z)에 그린다
	세우기와 좌우 대칭은 middle-support-place.scad 가 맡는다
*/
include	<../../common/constants.scad>
include	<../knife-data.scad>
use <../../common/library.scad>
use <../../common/library_cube.scad>
use <../../common/library_text.scad>

use <../table-top/table-top.scad>
use <middle-support-place.scad>

//	지지대 판: 사각 틀(가로대 2 + 세로대 2) + 대각선 2, 꼭짓점과 대각선 끝에 나사구멍
module middle_support(data = DEFAULT) {
	tableTop = tableTopSize(undef, undef, undef, data);	//	상판 외곽 크기

	radious = data["기초.두께"];
	cut = data["기초.모따기"];

	//	외경
	x = data["기초.길이"];
	y = data["기초.중복"];
	z = data["기초.두께"] * 2;

	dy = y - tableTop.y;
	degree = 180 - atan(dy / (x - dy));
	echo(str("지지대::", parent_module(0), ".", parent_module(1)), size = [x, tableTop.y, z], dy = dy, degree = degree);

	difference() {
		union() {
			cube_type_7([x, z, z], cut);
			translate([0, tableTop.y - z, 0])
				cube_type_7([x, z, z], cut);
			translate([0, 0, 0])
				cube_type_7([z, tableTop.y, z], cut);
			translate([x - z, 0, 0])
				cube_type_7([z, tableTop.y, z], cut);

			translate([sqrt(2) * z / 2, tableTop.y - sqrt(2) * z / 2, 0])
				rotate([0, 0, 45])
				cube_type_7([sqrt(2) * dy, z, z]);
			translate([x, tableTop.y, 0])
				rotate([0, 0, degree])
				cube_type_7([sqrt(dy * dy + (x - dy) * (x - dy)), z, z]);
		}
		union() {
			translate([radious, radious, z])
				rotate([0, 180, 0])
				casting_black_25(z);
			translate([radious, tableTop.y - radious, z])
				rotate([0, 180, 0])
				casting_black_25(z);
			translate([x - radious, tableTop.y - radious, z])
				rotate([0, 180, 0])
				casting_black_25(z);
			translate([x - radious, radious, z])
				rotate([0, 180, 0])
				casting_black_25(z);
			translate([dy, y - radious * sqrt(2), z])
				rotate([0, 180, 0])
				casting_black_25(z);
		}
	}
	%note_type_2("지지대", [x, tableTop.y, z]);
}

//	몸체 조립: 지지대 두 장을 세우고, 상판(유령)을 얹는다
module middle_support_assembly(data = DEFAULT) {
	middle_support_left_p(data)
	middle_support_mirror_p(data)
	middle_support(data);

	middle_support_right_p(data)
	middle_support(data);

	%middle_support_table_top_p(data)
	table_top(undef, undef, undef, data);
}

middle_support_assembly();

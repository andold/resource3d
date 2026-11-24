/*
	칼꽂이 메인 (#88 신규 개편)

	폴더 구성
		knife-main.scad		메인 (이 파일)
		knife-data.scad		공용 수치 맵 (DEFAULT0 / DEFAULT)
		knife-place.scad	전체 배치 래퍼 (몸체 → 벽)
		top/				상판		top.scad, punch.scad / top-place.scad
		middle/				중간 지지대	middle.scad / middle-place.scad
		bottom/				하부 지지대	bottom.scad / bottom-place.scad
		wall/				공용(벽)	wall.scad / wall-place.scad

	각 폴더의 xxx.scad 는 형상, xxx-place.scad 는 위치/회전/대칭만 하는 배치 래퍼를 둔다
*/
include	<knife-data.scad>

use <knife-place.scad>
use <top/top.scad>
use <middle/middle.scad>
use <middle/middle-place.scad>
use <bottom/bottom.scad>
use <bottom/bottom-place.scad>
use <wall/wall.scad>
use <wall/wall-place.scad>

module usage() {
	echo("usage:");
	echo("	openscad --enable=object-function -o out.stl -D command=N knife-main.scad");
	echo("	-D command=0	전체 조립 (벽 + 다리 + 몸체)");
	echo("	-D command=1	상판");
	echo("	-D command=2	중간 지지대 (오른쪽)");
	echo("	-D command=3	중간 지지대 (왼쪽)");
	echo("	-D command=4	하부 지지대 조립 (유령 몸체와 함께)");
	echo("	-D command=5	하부 지지대 출력판");
	echo("	-D command=6	벽 + 다리");
}

module main(command = 0, data = DEFAULT) {
	echo(HR);
	echo(str("", parent_module(0), "(", command, ")"));
	usage();

	if (command == 0) {
		%wall_p(data)	wall(data);
		wall_p(data)	foot(data);

		body_p(data)
		middle_assembly(data);
	} else if (command == 1) {
		landscape(undef, undef, undef, data);
	} else if (command == 2) {
		middle(data);
	} else if (command == 3) {
		middle_mirror_p(data)
		middle(data);
	} else if (command == 4) {
		%bottom_ghost_body_p(data)
		middle_assembly(data);

		bottom_p(data)
		bottom_assembly(data);
	} else if (command == 5) {
		bottom_print(data);
	} else if (command == 6) {
		%wall_p(data)	wall(data);
		wall_p(data)	foot(data);
	} else {
		echo("NOT SUPPORTED");
	}

	echo(HR);
}

main(is_undef(command) ? 0 : command);

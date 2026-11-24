/*
	공용(벽): 배치 래퍼 (#88). 위치/회전만 하고 형상은 두지 않는다
	벽 로컬 좌표: xy 평면의 단면 (x 는 벽에서 멀어지는 깊이, y 는 높이), z 는 벽 길이 방향
*/
include	<../knife-data.scad>

//	xy 평면의 단면을 늘린 도형을 세운다: 로컬 y → 세계 z, 로컬 z(길이) → 세계 y (0 ~ 벽.크기.y)
module wall_p(data = DEFAULT) {
	echo(str("벽 위치 자세::", parent_module(0), ".", parent_module(1)));

	translate([0, data["벽.크기"].y, 0])
	rotate([90, 0, 0])
	children();
}

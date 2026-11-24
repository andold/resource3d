/*
	전체 배치 래퍼 (#88, knife-before.scad 의 basis0p 수용)
	부품 묶음(몸체, 벽)끼리의 위치/회전만 하고 형상은 두지 않는다
*/
include	<knife-data.scad>

//	몸체(지지대 + 상판)를 벽 단 위에 비스듬히 돌려 얹는다
//	z = 벽 높이(벽.위치.1.y + 벽.위치.2.y) + 몸체.이동.z
module body_p(data = DEFAULT) {
	translate([data["몸체.이동"].x, data["몸체.이동"].y + data["기초.두께"] * 2, data["벽.위치.1"].y + data["벽.위치.2"].y + data["몸체.이동"].z])
	rotate([0, 0, data["몸체.회전"]])
	children();
}

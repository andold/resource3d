/*
	공용(벽): 형상 (#88, body/wall.scad 의 wall_2d / foot0a / wall00 / foot0 수용)
	단면은 xy 평면, 길이는 z 방향. 세우는 것은 wall-place.scad 의 wall_p 가 맡는다
*/
include	<../knife-data.scad>
use <../../common/library_text.scad>

use <wall-place.scad>

//	벽 단면: 아래 단(벽.위치.1) 위에 턱(벽.위치.2)
module wall_2d(data = DEFAULT) {
	echo(str("벽단면::", parent_module(0), ".", parent_module(1)));

	points = [
		[0,											0],
		[data["벽.위치.1"].x,						0],
		[data["벽.위치.1"].x,						data["벽.위치.1"].y],
		[data["벽.위치.1"].x + data["벽.위치.2"].x,	data["벽.위치.1"].y],
		[data["벽.위치.1"].x + data["벽.위치.2"].x,	data["벽.위치.1"].y + data["벽.위치.2"].y],
		[0,											data["벽.위치.1"].y + data["벽.위치.2"].y],

		[0, 0]
	];
	polygon(points = points);
}

//	다리 단면: 벽 단면의 바깥 경계를 따라 다리.두께 만큼, 노즐 반지름 여유를 띄운다
module foot_2d(data = DEFAULT) {
	echo(str("다리단면::", parent_module(0), ".", parent_module(1)));

	nozzleRadius = data["노즐.지름"] / 2;
	thick = data["다리.두께"];
	points = [
		[data["벽.위치.1"].x + nozzleRadius,							nozzleRadius],
		[data["벽.위치.1"].x + nozzleRadius,							data["벽.위치.1"].y - nozzleRadius],
		[data["벽.위치.1"].x + nozzleRadius + data["벽.위치.2"].x,		data["벽.위치.1"].y - nozzleRadius],
		[data["벽.위치.1"].x + nozzleRadius + data["벽.위치.2"].x,		data["벽.위치.1"].y + data["벽.위치.2"].y + nozzleRadius],
		[data["벽.위치.1"].x + nozzleRadius - data["벽.위치.1"].x,		data["벽.위치.1"].y + data["벽.위치.2"].y + nozzleRadius],

		[data["벽.위치.1"].x + nozzleRadius - data["벽.위치.1"].x,			data["벽.위치.1"].y + data["벽.위치.2"].y + thick - nozzleRadius],
		[data["벽.위치.1"].x + thick + data["벽.위치.2"].x - nozzleRadius,	data["벽.위치.1"].y + data["벽.위치.2"].y + thick - nozzleRadius],
		[data["벽.위치.1"].x + thick + data["벽.위치.2"].x - nozzleRadius,	data["벽.위치.1"].y - thick + nozzleRadius],
		[data["벽.위치.1"].x + thick - nozzleRadius,						data["벽.위치.1"].y - thick + nozzleRadius],
		[data["벽.위치.1"].x + thick - nozzleRadius,						nozzleRadius],

		[data["벽.위치.1"].x + nozzleRadius,								nozzleRadius]
	];
	polygon(points = points);
}

//	벽: 단면을 벽.크기.y 만큼 늘리고, 끝면(z = 벽.크기.y)에 치수 라벨을 단다
module wall(data = DEFAULT) {
	myname = str("벽::", parent_module(0), ".", parent_module(1));
	echo(str(myname, "(", data, ")"));

	fontsize1 = 3;
	fontsize2 = 1;
	h1 = data["벽.위치.1"];
	h2 = data["벽.위치.2"];
	length = data["벽.크기"].y;

	linear_extrude(height = length, v = [0, 0, 1], center = false)
	wall_2d(data);

	color("yellow") {
		translate([(h1.x + h2.x) / 2, (h1.y + h2.y) / 2, length])
		note(str(myname), size = fontsize1, valign = "top", halign = "center");

		translate([(h1.x + h2.x) / 2, h1.y + h2.y, length])
		note(str(h1.x + h2.x, "mm"), size = fontsize1, valign = "top", halign = "center");

		translate([h1.x / 2, 0, length])
		note(str("벽.위치.1.x: ", h1.x, "mm"), size = fontsize1, valign = "bottom", halign = "center");

		translate([0, (h1.y + h2.y) / 2, length])
		rotate([0, 0, 90])
		note(str(h1.y + h2.y, "mm"), size = fontsize1, valign = "top", halign = "center");

		translate([h1.x, h1.y / 2, length])
		rotate([0, 0, -90])
		note(str("벽.위치.1.y: ", h1.y, "mm"), size = fontsize1, valign = "top", halign = "center");

		translate([h1.x + h2.x / 2, h1.y, length])
		note(str("벽.위치.2.x: ", h2.x, "mm"), size = fontsize2, valign = "bottom", halign = "center");

		translate([h1.x + h2.x, h1.y + h2.y / 2, length])
		rotate([0, 0, -90])
		note(str("벽.위치.2.y: ", h2.y, "mm"), size = fontsize2, valign = "top", halign = "center");
	}

	for (name = data) {
		echo(name, data[name]);
	}
}

//	다리: 다리 단면을 벽.크기.y 만큼 늘린다
module foot(data = DEFAULT) {
	echo(str("다리::벽 경계를 따라서::", parent_module(0), ".", parent_module(1)));
	assert(data, "파라미터 undefined");

	color("blue")
	linear_extrude(height = data["벽.크기"].y, v = [0, 0, 1], center = false)
	foot_2d(data);
}

module samples(data = DEFAULT) {
	%wall_p(data)	wall(data);
	wall_p(data)	foot(data);
}

samples();

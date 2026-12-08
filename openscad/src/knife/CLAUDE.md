# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 언어 규칙
- 사용자에게 응답할 때는 항상 한글(한국어)로 작성한다.
- 새로 생성하는 모든 문서(README, 커밋 메시지 본문, 설명 문서 등)도 항상 한글(한국어)로 작성한다.

## 이 프로젝트는 무엇인가

Ender-3로 3D 프린트하도록 설계된, 그릇건조대 형태의 칼꽂이(칼꽂이)를 위한 OpenSCAD 파라메트릭 모델이다. 더 큰 `resource3d` 저장소 안의 하위 프로젝트 중 하나이며(`openscad/src/knife`), 저장소 루트에는 이와 무관한 React/Three.js 뷰어 앱도 함께 있다 — 작업이 명시적으로 그쪽을 다루지 않는 한 무시한다.

`README.md`를 먼저 읽는다 — 물리적 요구사항(통풍이 잘 되어야 하고, 플라스틱 느낌이 아니어야 하며, 칼이 경사지게 꽂혀야 함)과 이 거치대가 수용해야 하는 모든 칼/가위의 실측 치수(날 두께/너비, 손잡이 두께)가 문서화되어 있다. 슬롯(거치 홈) 형상을 변경할 때는 반드시 이 수치들과 대조해서 확인해야 한다.

## 명령어

OpenSCAD를 직접 실행하는 것 외에 별도의 빌드 시스템은 없다. 자동화된 테스트도 없다 — 정확성은 `.scad` 파일을 OpenSCAD GUI에서 열어(F5로 라이브 프리뷰) 렌더링 결과를 눈으로 확인하고, STL로 내보낸 뒤 육안 확인/슬라이싱으로 검증한다.

- 맵(`object()`)을 쓰므로 OpenSCAD 개발판에서 실험 기능 `object-function`을 켜야 한다 (CLI: `--enable=object-function`).
- **파일을 대화식으로 프리뷰/편집**: OpenSCAD GUI에서 연다. 폴더별 형상 파일(`table-top/table-top.scad`, `middle-support/middle-support.scad`, `bottom-support/bottom-support.scad`, `wall/wall.scad`)은 각자 자기 자신의 샘플 호출로 끝나므로, 단독으로 열어서 렌더링할 수 있다.
- **CLI에서 내보내기**:
  ```
  openscad --enable=object-function -o out.stl -D command=<n> knife-main.scad
  ```
  각 `command` 값이 무엇을 렌더링하는지는 `knife-main.scad`의 `usage()` 모듈을 확인한다 (0 전체 조립, 1 상판, 2/3 중간 지지대 오른쪽/왼쪽, 4 하부 지지대 조립, 5 하부 지지대 출력판, 6 벽과 다리).

## 아키텍처

**하드코딩이 아닌 데이터 기반 설계.** 거의 모든 모듈이 개별 인자 대신 하나의 `data` 맵을 인자로 받는다. 이 맵은 `object([[key, value], ...])`로 만들어지고 `data["key"]`로 조회한다. 키는 물리량을 나타내는 한글 문구다(예: `"몸체.회전"` = 몸체 회전, `"기초.두께"` = 기초 두께, `"벽.위치.1"` = 벽 위치 1) — 점(`.`)으로 구분된 이름은 관련된 필드들을 느슨하게 그룹핑한다. `knife-data.scad`가 기준이 되는 `DEFAULT` 맵을 정의한다: `DEFAULT0`는 직접 작성한 기본값들을 담고, `DEFAULT`는 여기서 몇 가지 계산된 필드를 파생시킨다. 치수를 추가할 때는 `DEFAULT`가 아니라 `DEFAULT0`를 확장해야 한다. 형상과 무관한 미리보기/출력판 배치 값은 해당 배치 파일 안의 맵(예: `bottom-support/bottom-support-place.scad`의 `BOTTOM_SUPPORT_LAYOUT`)에 둔다.

**형상과 배치의 분리 (#88).** 폴더마다 `xxx.scad`는 형상만, `xxx-place.scad`는 `children()`을 위치/회전/대칭만 하는 배치 래퍼만 둔다. 형상 모듈은 부품을 자신만의 로컬 좌표계에서 그리고, 형상 모듈 안의 `translate`/`rotate`는 부품 자체를 짜는 데만 쓴다. 부품을 놓는 일은 배치 래퍼가 맡는다. `knife-main.scad`의 `main()`이 이 패턴을 보여준다: 배치 래퍼를 체이닝하고, 그 자식으로 형상 모듈(`middle_support_assembly`, `foot` 등)을 호출한다.

**파일 구조 / 의존 방향** (브랜치 `knife2`):
- `knife-main.scad` — 최상위 진입점. 아래의 모듈들을 `use`하고 `main(command)`에서 구동한다.
- `knife-data.scad` — 공유 파라미터 맵(`DEFAULT0`/`DEFAULT`). 전역 변수가 보이도록 `use`가 아니라 `include`된다.
- `knife-place.scad` — 묶음끼리의 배치 래퍼 (`body_p`: 몸체를 벽 단 위에 얹는다).
- `table-top/` — 상판(TableTop). `table-top.scad`(상판 형상과 조립 `table_top()`), `punch.scad`(README 실측 날 치수로 크기가 정해지는 칼/가위 구멍 `punch()`와 구멍 영역 크기 계산), `table-top-place.scad`.
- `middle-support/` — 중간 지지대. `middle-support.scad`(지지대 판 `middle_support()`, 몸체 조립 `middle_support_assembly()`), `middle-support-place.scad`(좌우 세우기, 좌우 대칭, 상판 얹기).
- `bottom-support/` — 하부 지지대. `bottom-support.scad`(기둥/가로대/다리/연결대 조각과 틀 조립, 출력판), `bottom-support-place.scad`.
- `wall/` — 공용(벽). `wall.scad`(벽 `wall()`, 벽 경계를 따르는 다리 `foot()`), `wall-place.scad`.
- `../../common/` (`openscad/src/common`, `openscad/src/*`의 모든 프로젝트가 공유) — `constants.scad`(`EPSILON`, `FN`, `HR`, 너트/볼트 반지름 등 전역 상수 — `include`로 사용하며 이 상수들을 로컬에서 다시 정의하지 않는다), `library_function.scad`(`object`/`get` 맵 헬퍼 — `use`로 사용), `library.scad`, `library_text.scad`(`note()` 주석 텍스트 헬퍼), `library_cube.scad` 등.

**검증.** 형상을 바꾸지 않는 수정은 수정 전후 STL을 비교한다. 상판처럼 같은 소스도 바이트가 달라지는 결과가 있으므로, 바이트가 다르면 정점 집합으로 비교한다.

**디버그용 주석은 부수적인 것이 아니라 모델링 관례의 일부다.** 모듈들은 진입 시 일관되게 자신의 이름과 파라미터를 `echo()`로 출력하고(흔히 `parent_module(0)` 문자열을 통해), `note()`/`%`(배경/투명 프리뷰 모디파이어)를 이용해 치수 라벨을 모델 안에 직접 렌더링해서, OpenSCAD 프리뷰만으로 치수를 읽을 수 있게 한다. 새 모듈을 작성할 때도 이 관례를 따른다 — 디버거 없이 치수를 검증하는 방법이 바로 이것이다.

**단위**: 모든 치수는 밀리미터이며, `README.md`에 기록된 실제 칼/판을 캘리퍼스로 측정한 값과 일치한다.

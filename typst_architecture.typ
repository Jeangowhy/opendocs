// typst_architecture.typ
// https://typst.app/universe/package/fletcher/
#import "@preview/fletcher:0.5.8": diagram, node, edge

#let s0 =".typ"
#let s1 ="Parsing"
#let s2 ="Evaluation"
#let s3 ="Layout"
#let s4 ="Export"
#let se =" PDF \n PNG \n SVG \n HTML"

#let s1o = scale("  AST \n语法树", 80%)
#let s2o = scale(" Values \n表达式值", 80%)
#let s3o = scale("Frame \n  帧", 80%)
#let s4o = scale("最终文件", 80%)

#set text(10pt)
#diagram(
	node-stroke: .05em,
	node-fill: gradient.radial(blue.lighten(80%), blue, center: (30%, 20%), radius: 80%),
	spacing: 3em,
	edge((-1,0), "r", "-|>", [#s0], label-pos: 0, label-side: center),
	node((0,0), [#s1], radius: 2.5em),
	edge([#s1o], "-|>"),
	node((1,0), [#s2], radius: 2.5em),
	edge([#s2o], "-|>"),
	node((2,0), [#s3], radius: 2.5em, extrude: (-2.5, 0)),
	edge([#s3o], "-|>"),
	node((3,0), [#s4], radius: 2.5em, extrude: (-2.5, 0)),
	edge([#se], "-|>"),
	edge((0,0), (0,0), `read()`, "--|>", bend: 130deg),
	edge((0,1), (0,2), `整个文档架构由 comemo 框架提供增量编译支持`, bend: 10deg),
)

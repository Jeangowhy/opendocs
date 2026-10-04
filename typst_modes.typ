// typst_modes.typ
// typst_architecture.typ
// https://typst.app/universe/package/fletcher/
#import "@preview/fletcher:0.5.8": diagram, node, edge

#let s0 = text("Startup", fill:red)
#let s1 = text("Markup Mode", fill:white)
#let s2 = text("Code Mode", fill:yellow)
#let s3 = text("Math Mode", fill:navy)


#let s1o = scale("#", 80%)
#let s2o = scale("$...$", 80%)
#let s3o = scale("[...]", 80%)

#set text(10pt)
#diagram(
	node-stroke: .05em,
	node-fill: gradient.radial(blue.lighten(80%), blue, center: (30%, 20%), radius: 80%),
	spacing: 3em,
	edge((-1,0), "r", "-|>", [#s0], label-pos: 0, label-side: center),
	node((0,0), [#s1], radius: 3.5em, extrude: (-3.5, 0)),
	edge([#s1o], "-|>", bend: 30deg),
	node((2,0), [#s2], radius: 3.5em, extrude: (-3.5, 0)),
	edge([#s2o], "-|>", bend: 15deg),
	node((1,1), [#s3], radius: 3.5em, extrude: (-3.5, 0)),
	edge((1,1), (0,0), [#s3o], "-|>", bend: 15deg),
)

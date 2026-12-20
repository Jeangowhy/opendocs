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

/*
/// 以下为 「Git 数据系统事故」中丢失旧版示意图实现
#import "@preview/cetz:0.5.2": canvas, draw

#canvas({
  import draw: *
  let cs = ( s: (green,0.5cm), m: (blue,1.3cm), c: (silver,1.3cm), k: (olive,1.3cm), )
  let ds = (
    s: (3cm, 0.5cm), m: (3cm, 3.25cm), c: (0cm, 0cm), k: (6cm, 0cm),
    mck: (0.5cm, 2.5cm), ckk: (3cm, -2.8cm), kmk: (5.5cm, 2.5cm),
    mcok: (0.5cm, 3.5cm), ckok: (3cm, -2.0cm), kmok: (5.5cm, 3.5cm),
    )
  rect-around(ds.m, ds.c, ds.ckk, ds.k, radius:1, padding: (bottom: 1.5cm, rest: 2cm))

  for (k,v) in ds{
    if k.len() > 2 and k.ends-with("k") {
        circle(v, name:k, radius: 0.1cm, fill: silver, stroke: none)
    } else {
        circle(v, name:k, radius: cs.at(k).at(1), fill: cs.at(k).at(0))
    }
  }

  content("m", [Math Mode]); content("c",[Code Mode]); content("k",[Markup Mode]); 
  content("s", std.rotate(15deg)[Start])
  line((name:"s", anchor:"east"), (name:"k", anchor:"west"), mark:(end:">"))

  content("kmk", move(dx:-0.5cm, dy: 0.3cm)[  `#[..]` ])
  content("mck", move(dx: 0.7cm, dy: 0.2cm)[  `[$..$]`])
  content("ckk", move(dx: 0.0cm, dy: 0.3cm)[  `[..]`  ])

  bezier-through((name:"m", anchor:"east"),  ds.kmk, (name:"k", anchor:"north"), 
    mark:(start:"<", end:">"))
  bezier-through((name:"c", anchor:"south"), ds.ckk, (name:"k", anchor:"south"),
    mark:(start:"<", end:">"))
  bezier-through((name:"c", anchor:"north"), ds.mck, (name:"m", anchor:"west"),
    mark:(start:"<", end:">"))

  content("kmok", move(dx: 1.3cm, dy: 0.3cm)[  `$..$`  ])
  content("mcok", move(dx:-0.7cm, dy: 0.2cm)[  `#{..}` ])
  content("ckok", move(dx: 0.0cm, dy:-0.6cm)[  `#{..}`  ])

  bezier-through((name:"k", anchor:"north-east"),  ds.kmok, (name:"m", anchor:"north-east"), 
    mark:(start:"<", end:">"))
  bezier-through((name:"k", anchor:"south-west"), ds.ckok, (name:"c", anchor:"south-east"),
    mark:(start:"<", end:">"))
  bezier-through((name:"m", anchor:"north-west"), ds.mcok, (name:"c", anchor:"north-west"),
    mark:(start:"<", end:">"))
})

#text[Module Test]

// expose name
#let name = "typst-modes"

*/
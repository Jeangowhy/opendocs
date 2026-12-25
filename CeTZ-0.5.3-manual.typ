#import "@preview/cetz:0.5.3"

// #import "/docs/style.typ": show-type, show-module, setup, cetz
// #import "/docs/typlodocus/extractor.typ"
// extractor.extract-doc-comments  -> extract-doc-comments
// parser.parse-function-signature -> parse-function-signature
// parser.parse-docstring          -> parse-docstring

#let colors = (
  "any": rgb("#eff0f3"),
  "content": rgb("#a6ebe6"),
  "string": rgb("#d1ffe2"),
  "str": rgb("#d1ffe2"),
  "none": rgb("#ffcbc4"),
  "auto": rgb("#ffcbc4"),
  "bool": rgb("#ffedc1"),
  "boolean": rgb("#ffedc1"),
  "integer": rgb("#e7d9ff"),
  "int": rgb("#e7d9ff"),
  "float": rgb("#e7d9ff"),
  "ratio": rgb("#e7d9ff"),
  "length": rgb("#e7d9ff"),
  "angle": rgb("#e7d9ff"),
  "relative length": rgb("#e7d9ff"),
  "relative": rgb("#e7d9ff"),
  "fraction": rgb("#e7d9ff"),
  "function": rgb("#f9dfff"),
  "color":    gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "gradient": gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "stroke":   gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "tiling":   tiling(size: (8pt, 24pt), 
              place(dx:0pt, dy: -2pt, rotate(45deg, 
              box(width: 4pt, height: 12pt, fill: red.opacify(-70%))))),
)

#let custom-types = ("context", "coordinate", "number", "style", "elements")

#let show-type(name, ref: true) = {
  if not name in custom-types {
    ref = false
  }

  box(if ref { link(label("type-" + name), raw(name)) } else { raw(name) }, inset: 2pt, baseline: 2pt, radius: 2pt,
  // box(raw(name) , inset: 2pt, baseline: 2pt, radius: 2pt,
    fill: colors.at(name, default: colors.at("any")), stroke: none)
}

#let show-docstring(comment, level) = {
  let text = comment.text
  let arguments = comment.arguments
  let result = comment.result

  // set heading(outlined: false, offset: level)

  // block([
  //   #eval(text, mode: "markup", scope: (
  //     cetz: cetz,
  //   ))
  // ])

  return text

  if arguments != () {
    heading("Parameters")
    list(..arguments.map(arg => {
      let types = arg.types
      if types == none { types = ("any",) }
      block(
        strong(raw(arg.name)) + [ ]
        + types.map(show-type).join([ ]) + [\ ]
        + eval(arg.text, mode: "markup")
      )
    }))
  }

  if result.any(r => r.text != "") {
    heading("Result")

    let show-result(r) = if r.text != "" {
      let type = r.type
      if type == none { type = "any" }
      block(
        show-type(type) + [\ ] + eval(r.text, mode: "markup")
      )
    }

    if result.len() > 1 {
      // box(fill:blue, "SHOWRESULT")
      list(..result.map(show-result))
    } else {
      show-result(result.first())
    }
  }
}

/// Show a function signature annoted with types from the docstring
#let show-annotated-signature(signature, comment) = block({
  set par(leading: 0.35em)

  let name = signature.name

  let arguments = signature.arguments.map(arg => {
    let comment-arg = comment.arguments.find(comment-arg => {
      comment-arg.name == arg.name
    })
    if comment-arg == none {
      comment-arg = (types: (), name: name)
    }

    let types = comment-arg.types
    if types == none { types = () }

    // if arg.has-default {
    //   raw(arg.name + ":") + [ ] + types.map(show-type).join([ ])
    // } else {
    //   raw(arg.name) + [ ] + types.map(show-type).join([ ])
    // }
    if arg.has-default {
      raw(arg.name + ":" + " " + types.map(r => "Type:" + r).join(" ")).text
    } else {
      raw(arg.name + " " + types.map(r => "Type:" + r).join(" ")).text
    }
  })

  // let result = if comment.result != () {
  //   [ #sym.arrow.r ] + comment.result.map(r => show-type(r.type)).join([ or ])
  // } else {
  //   []
  // }

  // text(blue, raw(name)) + raw("(") + [\ ] + arguments.map(v => h(1em) + v).join([,\ ]) + [\ ] + raw(")") + result


  let result = if comment.result != () {
    " #sym.arrow.r " + comment.result.map(r => "Type:" + r.type).join(" or ")
  } else {
    ""
  }
  raw("fn:"+name + "(" + arguments.map(v => "#h(1em)" + v).join(", \ ") + ")" + result)
})

/// Show a single module/file
#let show-module(docs, name, level: 3) = {
  for item in docs.at(name) {
    if item.at("signature", default: none) == none {
      continue
    }

    let function-name = item.signature.name
    if function-name.starts-with("_") {
      continue
    }

    // [#heading(function-name, level: level) #label(function-name)]
    ([\ ] + "=" * level) + " " + function-name + "<"+ function-name+">"
    show-annotated-signature(item.signature, item.comment)
    show-docstring(item.comment, level)
  }
}

// Root show function for manual.typ
#let setup(body) = {
  set heading(numbering: (..nums) => {
    let nums = nums.pos()
    if nums.len() <= 2 {
      return nums.map(n => [#n]).join([.])
    }
  }, hanging-indent: 0cm)

  /// Render an example side-by-side with its source code.
  let render-example(code, vertical: false) = {
    let columns = if vertical {
      (1fr,)
    } else {
      (1fr, 2fr,)
    }

    let align = if vertical {
      (x, y) => (center + top, left + top).at(y)
    } else {
      (x, y) => (center + horizon, left + top).at(x)
    }

    let stroke = 1pt + gray
    let line = if vertical { table.hline } else { table.vline }

    block(radius: 2pt, stroke: stroke, breakable: false, {
      table(columns: columns, align: align, stroke: none,
        cetz.canvas({
          let preamble = "import cetz.draw: *\n"
          eval(preamble + code, mode: "code", scope: (
            cetz: cetz,
          ))
        }),
        line(stroke: (paint: gray, thickness: 1pt, dash: "dashed")),
        raw(code, lang: "typc"),
      )
    })
  }

  show raw.where(lang: "example"): it => render-example(it.text)
  show raw.where(lang: "example-vertical"): it => render-example(it.text, vertical: true)
  show regex("type:([\w-]+)"): it => show-type(it.text.replace("type:", ""))
  show regex("fn:([\w-]+)"): it => text(blue, it.text.replace("fn:", ""))
  show regex("•(\.\.)?([\w-]+)"): it => text(color.navy, weight: "bold", {h(1em); it.text.replace("•", "")})

  body
}


#let parse-argument-list(string) = {
  let arguments = ()
  let current-arg = ""
  let current-default = ""
  let named-arg = false

  let depth = 0
  let in-str = false
  let in-content = false
  let escape-next = false

  for char in string.codepoints() {
    if in-content and not escape-next {
      if char == "]" { in-content = false }
    } else if char == "\"" and not escape-next {
      in-str = not in-str
    } else if not in-str {
      if char == "(" {
        depth += 1
      } else if char == ")" {
        depth -= 1
      } else if char == "[" {
        in-content = true
      } else if char == "," and depth == 0 {
        arguments.push((
          name: current-arg.trim(),
          default-value: current-default.trim(),
          has-default: named-arg,
        ))

        current-arg = ""
        current-default = ""
        named-arg = false
        continue
      } else if char == ":" and depth == 0 {
        named-arg = true
        continue
      }
    }

    if named-arg {
      current-default += char
    } else {
      current-arg += char
    }
  }

  if current-arg.trim() != "" {
    arguments.push((
      name: current-arg.trim(),
      default-value: current-default.trim(),
      has-default: named-arg,
    ))
  }

  return arguments
}

#let parse-function-signature(lines) = {
  let ident = lines
    .first()
    .replace(
      regex(`#let\s+([_[:alnum:]-]+).*`.text),
      match => match.captures.first(),
      count: 1,
    )

  lines.first() = lines
    .first()
    .trim(
      regex(`#let\s+[_[:alnum:]-]+\(?`.text),
      at: start,
      repeat: false,
    )

  if lines.first().starts-with(regex(`\s*=`.text)) {
    return (
      name: ident,
      arguments: (),
    )
  }

  let param-end-line = -1
  let param-end-char-pos
  let escape-hit = false
  let delim-stack = ("(",)
  let delim-lut = (
    start: (
      "\"",
      "(",
      "[",
    ),
    end: (
      "\"",
      ")",
      "]",
    ),
  )

  for line in lines {
    param-end-char-pos = -1

    for char in line.codepoints() {
      if char == "\\" {
        escape-hit = true
        continue
      }
      if escape-hit {
        escape-hit = false
        continue
      }

      let stack-top = delim-stack.last()
      if stack-top == delim-lut.start.first() {
        if char == delim-lut.end.first() { delim-stack.pop() }
      } else if stack-top == delim-lut.start.last() {
        if char == delim-lut.end.last() { delim-stack.pop() }
      } else {
        if char in delim-lut.start {
          delim-stack.push(char)
        } else if char in delim-lut.end {
          delim-stack.pop()
        }
      }

      param-end-char-pos += 1
      if delim-stack.len() == 0 { break }
    }

    param-end-line += 1
    if delim-stack.len() == 0 { break }
  }

  let param-span = lines
    .slice(0, param-end-line + 1)
    .enumerate()
    .fold("", (accum, (line-num, line)) => {
      if line-num == param-end-line {
        accum + " " + line.slice(0, param-end-char-pos)
      } else {
        accum + " " + line
      }
    })
    .trim()

  return (
    name: ident,
    arguments: parse-argument-list(param-span),
  )
}

#let parse-docstring(string) = {
  let argument-re = regex("-\s+(\.*[_a-zA-Z]+[-\w]*)\s+(\\(.*?\\))?(\s*=\s*.*?)?:(.*)")
  let result-re = regex("->\s+\(?([_a-zA-Z]+[-\w]*)\)?\s*(.*)")

  let lines = string.split("\n")

  let text = ""
  let arguments = ()
  let in-argument = false
  let result = ()
  let in-result = false

  for line in lines {
    let result-m = line.match(result-re)
    let argument-m = line.match(argument-re)

    if in-result and not line.starts-with("   ") {
      in-result = false
    }

    if in-argument and not line.starts-with("  ") {
      in-argument = false
    }

    if in-result {
      result.last().text += line
    } else if in-argument {
      arguments.last().text += line
    } else if argument-m != none {
      let name = argument-m.captures.at(0).trim()

      let type-list = argument-m.captures.at(1)
      if type-list != none {
        type-list = type-list.slice(1, -1).split(",").map(s => s.trim())
      }

      let default-value = argument-m.captures.at(2)
      if default-value != none {
        default-value = default-value.trim()
      }

      let description = argument-m.captures.last()
      if description != none {
        description = description.trim()
      }

      in-argument = true
      arguments.push((
        name: name,
        types: type-list,
        default-value: default-value,
        text: description,
      ))
    } else if result-m != none {
      in-result = true
      result.push((
        type: result-m.captures.at(0).trim(),
        text: result-m.captures.at(1).trim(),
      ))
    } else {
      text += line + "\n"
    }
  }

  return (
    raw: string,
    text: text.trim(),
    arguments: arguments,
    result: result,
  )
}



/// Extracts documentation comment blocks
/// plus the next function signature from
/// a list of lines.
///
/// - lines (array): List of lines to parse.
/// -> array Array of dictionaries of the form (comment: (raw:, text:, arguments: ((name:, types: (,), default-value:, text:),)), signature: (name:, arguments: ((name:, default-value:, has-default:),)))
#let extract-doc-comments(lines) = {
  let comments = ()

  let in-comment = false
  let current-comment = ""

  let i = 0
  while i < lines.len() {
    let line = lines.at(i).trim(at: end)

    if line.starts-with("///") {
      in-comment = true
      current-comment += line.slice(3).trim(at: end) + "\n"
    } else if in-comment {
      if line.starts-with(regex(`#let\s+`.text)) {
        let function = parse-function-signature(lines.slice(i))
        comments.push((
          comment: parse-docstring(current-comment),
          signature: function,
        ))
      }

      in-comment = false
      current-comment = ""
    }

    i += 1
  }

  return comments
}


#show: setup


#let modules = (
  [Canvas],
  "src/canvas.typ",
  [Draw Functions],
  1,
  [Shapes],
  "src/draw/shapes.typ",
  [Boolean Operations],
  "src/draw/boolean.typ",
  [Clipping],
  "src/draw/clip.typ",
  [Styling],
  "src/draw/styling.typ",
  [Grouping],
  "src/draw/grouping.typ",
  [Transformation],
  "src/draw/transformations.typ",
  [Projection],
  "src/draw/projection.typ",
  [Utility],
  "src/draw/util.typ",
  0,
  [Libraries], 
  1,
    [Angle],
    "src/lib/angle.typ",
    [Tree],
    "src/lib/tree.typ",
    [Decorations], 
    2,
      [Path],
      "src/lib/decorations/path.typ",
      [Brace],
      "src/lib/decorations/brace.typ",
    1,
    [Palette],
    "src/lib/palette.typ",
  0,
  [Internals], 
  1,
  [Complex],
  "src/complex.typ",
  [Vector],
  "src/vector.typ",
  [Matrix],
  "src/matrix.typ",
  [Coordinate],
  "src/coordinate.typ",
  [Styles],
  "src/styles.typ",
  [Process],
  "src/process.typ",
  [Drawable],
  "src/drawable.typ",
  [Anchor],
  "src/anchor.typ",
  [Mark],
  "src/mark.typ",
  [Bezier],
  "src/bezier.typ",
  [AABB],
  "src/aabb.typ",
  [Hobby],
  "src/hobby.typ",
  [Intersection],
  "src/intersection.typ",
  [Path Util],
  "src/path-util.typ",
  [Util],
  "src/util.typ",
  0,
)

// #let docs = modules.filter(item => type(item) == str).map(filename => {
//   (filename, extract-doc-comments(read(filename).split("\n")))
// }).to-dict()

// // Generate query metadata
// #metadata(docs) <metadata>

// #let heading-offset = 1
// #for item in modules {
//   if type(item) == int {
//     heading-offset = 1 + item
//   } else if type(item) != str {
//     heading(item, offset: heading-offset)
//   } else {
//     show-module(docs, item, level: 2 + heading-offset)
//   }
// }

// 这一套数组靠“数字 = 层级跳转”来表达嵌套，而不是嵌套元组/字典结构来呈现等价的文档层级。Typst 里做树形目录时常见这种拍平写法。整个 docs 字典挂成一个可查询的 metadata 元素，标签 <metadata>。后续代码（比如文档首页、侧边栏、函数列表页）可以用 context query(<metadata>) 取出来渲染。文档内容通过以上 filter -> map -> read 读取到 docs 变量中。其中，extract-doc-comments 负责调用 parse-function-signature 和 parse-docstring 解析 Typst 脚本中的函数签名与相应的注解文本。解析到的数据交由 show-docstring 和 show-annotated-signature 分别加工后作为最终 Typst 文档内容呈现。API 文档部分的处理通过 for 循环迭代 modules 列表，逐个模块提取其中的代码注解文档，用 heading-offset 跟踪当前层级，遇到 int 数据就当深度调整处理，遇到 content 就写标题，遇到 str 就渲染该文件对应的文档模块。 —— Note by Jeango

#set page(footer: context {
    let headings = query(heading.where(level: 1)
                                .or(heading.where(level: 2)))
    // let thispage = counter(page).get().first()
    let thispage = here().page()
    let hls = headings.filter(h => h.location().page() <= thispage)
    let h1s  = hls.filter(h => h.level == 1)
    let h2s  = hls.filter(h => h.level == 2)
    let parts = ()
    if h1s.len() > 0 { parts.push(link(h1s.last().location())[#h1s.last().body]) }
    if h2s.len() > 0 { parts.push(link(h2s.last().location())[#h2s.last().body]) }

    if thispage >= locate(<api>).page() {
      let h3s  = query(heading.where(level: 3))
              .filter(h => h.level == 3 and h.location().page() <= thispage)
      if h3s.len() > 0 { parts.push(link(h3s.last().location())[#h3s.last().body]) }
    }

    let breadcrumb = parts.join(" ➜ ")

    let footer = {if calc.odd(thispage) [
        #strong[第 #thispage 页] #h(1fr) #(breadcrumb)
      ] else [
        #h(1fr) #strong[第 #thispage 页] #(breadcrumb)
      ]
    }
    if thispage > 1 [#text(fill: gray)[ #footer ]]
    
    if thispage == 1 [\* 此手册已由 #link("https://space.bilibili.com/202364884")[Jeango] 整合 CeTZ 0.5.3 官网手册内容，并精简掉 API Parameters 说明内容。]
})

// Outline
#columns(2, outline(depth: 3))
#pagebreak()

= Overview
CeTZ, ein Typst Zeichenpaket, is a drawing package for Typst.
Its API is similar to Processing but with relative coordinates
and anchors from TikZ. You also won't have to worry about
accidentally drawing over other content as the canvas will
automatically resize. And remember: up is positive!

= Getting Started
== Usage
This is the minimal starting point in a `.typ` file:
```typst
#import "@preview/cetz:0.5.3"
#cetz.canvas({
  import cetz.draw: *
  ...
})
```

Note that draw functions are imported inside the scope of the canvas block.
This is recommended as some draw functions override Typst's
functions such as @line[`line`].

== Examples
From this point on only the code inside the
canvas block will be shown in examples unless specified otherwise.

```example
// Draw a circle
circle((0, 0))

// Draw a line
line((1,-1), (2,1))
```

= Basics
The following chapters are about the basic and core concepts of CeTZ.
They are recommended reading for basic usage.

== Custom Types
Many CeTZ functions expect data in certain formats which we will call types.
Note that these are actually made up of Typst primitives.

/ type\:coordinate<type-coordinate>: A position on the canvas specified by any
  coordinate system. See Coordinate Systems.
/ type\:number<type-number>: Any of type:float, type:int or type:length
/ type\:style<type-style>: Represents options passed to draw functions that
  affect how elements are drawn. They are normally taken in the form of
  named arguments to the draw functions or sometimes can be a dictionary
  for a single argument.
/ type\:elements<type-elements>: One or more elements such as `line`, `rect`
  or `group`. To pass multiple elements, you can wrap them in curly braces `{}`,
  like a normal Typst scope.
/ type\:context<type-context>: CeTZ's internal context object that holds the
  canvas' state.
// NOTE: Add new types to the custom-types list in style.typ!

== The Canvas
The @canvas[canvas] function is what handles all of the logic and
processing in order to produce drawings. It's usually called with
a code block `{ ... }` as argument. The content of the curly braces is the
body of the canvas. Import all the draw functions you need at the top of
the body:
```typst
#cetz.canvas({
  import cetz.draw: *
})
```

You can now call the draw functions within the body and they'll
produce some graphics! Typst will evaluate the code block and pass the
result to the canvas function for rendering.

The canvas does not have typical width and height parameters.
Instead its size will grow and shrink to fit the drawn graphic.

By default $1$ coordinate unit is $1 "cm"$, this can be changed by setting the
`length:` parameter.

== Styling <styling>
You can style draw elements by passing the relevant named arguments
to their draw functions. All elements that draw something have
stroke and fill styling unless said otherwise.

/ fill: type:none or type:auto or type:color or type:gradient or type:tiling (default: `none`) \
  How to fill the drawn element.
/ stroke: type:none or type:auto or type:length or type:color or type:dictionary or type:stroke (default: `black`) \
  How to stroke the border or the path of the draw element. #link("https://typst.app/docs/reference/visualize/line/#parameters-stroke")[See Typst's line documentation for more details.]
/ fill-rule: type:string (default: "non-zero")
  How to fill self-intersecting paths. Can be "non-zero" or "even-odd".
  [See Typst's path documentation for more details.](https://typst.app/docs/reference/visualize/curve/#parameters-fill-rule)


```example
// Draws a red circle with a blue border
circle((0, 0), fill: red, stroke: blue)

// Draws a green line
line((0, 0), (1, 1), stroke: green)
```

Instead of having to specify the same styling for each time you want to draw an element, you can use the [`set-style`](/api/draw-functions/styling/set-style) function to change the style for all elements after it, like a Typst `set` rule. You can still pass styling to a draw function to override what has been set with `set-style`. You can also use the [`fill`](/api/draw-functions/styling/fill) and [`stroke`](/api/draw-functions/styling/stroke) functions as a shorthand to set the fill and stroke respectively.

```example
// Draws an empty square with a black border
rect((-1, -1), (1, 1))

// Sets the global style to have a fill of red and a stroke of blue
set-style(stroke: blue, fill: red)
circle((0,0))

// Draws a green line despite the global stroke being blue
line((), (1,1), stroke: green)
```

When using a dictionary for a style, it is important to note that they update each other instead of overriding the entire option like a non-dictionary value would. For example, if the stroke is set to `(paint: red, thickness: 5pt)` and you pass `(paint: blue)`, the stroke would become `(paint: blue, thickness: 5pt)`.

```example
// Sets the stroke to red with a thickness of 5pt
set-style(stroke: (paint: red, thickness: 5pt))

// Draws a line with the global stroke
line((0,0), (1,0))

// Draws a blue line with a thickness of 5pt because dictionaries update the style
line((0,0), (1,1), stroke: (paint: blue))

// Draws a yellow line with a thickness of 1pt because other values override the style
line((0,0), (0,1), stroke: yellow)
```

You can also specify styling for each type of element. Note that dictionary values will still update with its global value, the full hierarchy is `function > element type > global`. When the value of a style is type:auto, it will become exactly its parent style.

```example
set-style(
  // Global fill and stroke
  fill: green,
  stroke: (thickness: 5pt),
  // Stroke and fill for only rectangles
  rect: (stroke: (dash: "dashed"), fill: blue),
)
rect((0,0), (1,1))
circle((2.5, 0.5))
rect((4, 0), (5, 1), stroke: (thickness: 1pt))
```

== Coordinate Systems

A type:coordinate is a position on the canvas on which the picture is drawn. They take the form of dictionaries and the following subsections define the key-value pairs for each system. Some systems have a more implicit form as an array of values and CeTZ attempts to infer the system based on the element types.

By default 1 coordinate unit is `1cm`, this can be changed by setting the `length` parameter of [`canvas`](/api/internal/canvas).

=== XYZ

Defines a point `x` units right, `y` units upward and `z` units away.

/ x: type:number (default: 0)
  The number of units in the `x` direction.


/ y: type:number (default: 0)
  The number of units in the `y` direction.


/ z: type:number (default: 0)
  The number of units in the `z` direction.


The implicit form can be given as an {{array}} of two or three type:numbers, as in `(x, y)` or `(x, y, z)`.

```example
line((0,0), (x: 1))
line((0,0), (y: 1))
line((0,0), (z: 1))

// Implicit form
line((2, 0), (3, 0))
line((2, 0), (2, 1, 0))
line((2, 0), (2, 0, 1))
```

=== Previous

Use this to reference the position of the previous coordinate passed to a draw function. It takes the form of an empty {{array}} `()` and the previous position initially will be `(0, 0, 0)`. This will never reference the position of a coordinate used to define another coordinate.

```example
line((0,0), (1, 1))

// Draws a circle at (1,1)
circle(())
```

=== Relative

Places the given coordinate relative to the previous coordinate. Or in other words, for the given coordinate, the previous coordinate will be used as the origin. Another coordinate can be given to act as the previous coordinate instead.

/ rel: type:coordinate
  The coordinate to place relative to the previous coordinate.


/ update: type:bool (default: true)
  When false, the previous position will not be updated.


/ to: type:coordinate (default: ())
  The coordinate to treat as the previous coordinate.


In the example below, the red circle is placed one unit to the right of the blue circle. If the blue circle was to be moved to a different position, the red circle would move with the blue circle to stay one unit to the right.

```example
circle((0, 0), stroke: blue)
circle((rel: (1, 0)), stroke: red)
```

=== Polar

Defines a point that is `radius` distance away from the origin at the given angle.

/ angle: type:angle
  The angle of the coordinate. A value of `0deg` is to the right, a value of `90deg` is upward.


/ radius: type:number or type:array
  The distance from the origin. An {{array}} of type:number can be given, in the form `(x, y)`, to define the `x` and `y` radii of an ellipse instead of a circle.


```example
line((0, 0), (angle: 30deg, radius: 1))
```

The implicit form is an array of the angle then the radius `(angle, radius)` or `(angle, (x, y))`.

```example
line(
  (0, 0),
  (30deg, 1),
  (60deg, 1),
  (90deg, 1),
  (120deg, 1),
  (150deg, 1),
  (180deg, 1)
)
```

=== Barycentric

In the barycentric coordinate system a point is expressed as the linear combination of multiple vectors. The idea is that you specify vectors $v_1, v_2, ..., v_n$ and numbers $alpha_1, alpha_2, ..., alpha_n$. Then the barycentric coordinate specified by these vectors and numbers is

$
frac{alpha_1 v_1 + alpha_2 v_2 + dots.c + alpha_n v_n}{alpha_1 + alpha_2 + dots.c + alpha_n}
$

/ bary: type:dictionary
  A dictionary where the key is a named element and the value is a{" "}
  type:float. The `center` anchor of the named element is used as $v$
  and the value is used as $alpha$.


```example
circle((90deg, 9), radius: 0, name: "content")
circle((210deg, 2.5), radius: 0, name: "form")
circle((-30deg, 2.5), radius: 0, name: "structure")

for (c, a) in (
  ("content", "south"),
  ("structure", "north"),
  ("form", "north")
) {
  content(c, align(center, c + [\ oriented]), padding: .1, anchor: a)
}

stroke(gray + 1.2pt)
line("content", "structure", "form", close: true)

for (c, s, f, cont) in (
  (0.50, 0.10, 1.00, "PostScript"),
  (1.00, 0.00, 0.40, "DVI"),
  (0.50, 0.50, 1.00, "PDF"),
  (0.00, 0.25, 1.00, "CSS"),
  (0.50, 1.00, 0.00, "XML"),
  (0.50, 1.00, 0.40, "HTML"),
  (1.00, 0.20, 0.80, "LaTeX"),
  (1.00, 0.60, 0.80, "TeX"),
  (0.80, 0.80, 1.00, "Word"),
  (1.00, 0.05, 0.05, "ASCII")
) {
  content(
    (bary: (
      content: c,
      structure: s,
      form: f
    )),
    cont,
    fill: rgb(50, 50, 255, 100),
    stroke: none,
    frame: "circle"
  )
}
```

=== Anchor <coor-anchor>

Defines a point relative to a named element using anchors, see @Anchors.

/ name: type:str
  The name of the element that you wish to use to specify a coordinate.


/ anchor: type:str or type:angle or type:number or type:ratio or type:none default_value="none" >
  The anchor of the element. Strings are named anchors, angles are border
  anchors and numbers and ratios are path anchors. If not given, the default
  anchor will be used, on most elements this is `center` but it can be different or not exist at all!


```example
circle((0,0), name: "circle")
// Anchor at 30 degree
content((name: "circle", anchor: 30deg), box(fill: white, $ 30 degree $))
// Anchor at 30% of the path length
content((name: "circle", anchor: 30%), box(fill: white, $ 30 % $))
// Anchor at 3.14 of the path
content((name: "circle", anchor: 3.14), box(fill: white, $ p = 3.14 $))
```

You can also use implicit syntax of a dot separated string in the form `"name.anchor"` for all anchors.

```example
line((0, 0), (4, 3), name: "line")
circle("line.75%", name: "circle")
rect("line.start", "circle.east")
```

When using named elements within a group, you can access the element's anchors outside of the group by using the implicit anchor coordinate, e.g. `"a.b.north"`.
```example
group(name: "a", {
  circle((), name: "b")
})
circle("a.b.south", radius: 0.2)
circle((name: "a", anchor: "b.north"), radius: 0.2)
```

=== Tangent

This system allows you to compute the point that lies tangent to a shape. In detail, consider an element and a point. Now draw a straight line from the point so that it "touches" the element (more formally, so that it is _tangent_ to this element). The point where the line touches the shape is the point referred to by this coordinate system.

/ element: type:str
  The name of the element on whose border the tangent should lie.


/ point: type:coordinate
  The point through which the tangent should go.


/ solution: type:int
  Which solution should be used if there are more than one.


A special algorithm is needed in order to compute the tangent for a given shape. Currently it does this by fitting an ellipse to the given center, north and east anchors (see [Anchors](/basics/anchors)), so only circles and ellipses will work correctly.

```example
grid((0,0), (3,2), help-lines: true)

circle((3,2), name: "a", radius: 2pt)
circle((1,1), name: "c", radius: 0.75)
content("c", $ c $, anchor: "north-east", padding: .1)

line(
  // The starting point or element
  "a",
  // The tangent coordinate
  (element: "c", point: "a", solution: 1),
  // The center of the circle
  "c",
  // The other tangent coordinate
  (element: "c", point: "a", solution: 2),
  "a",
  stroke: red
)
```

=== Perpendicular

Can be used to find the intersection of a vertical line going through a point $p$ and a horizontal line going through some other point $q$.

/ horizontal: type:coordinate
  The coordinate through which the horizontal line passes.


/ vertical: type:coordinate
  The coordinate through which the vertical line passes.


You can use the implicit syntax of `(horizontal, "|-", vertical)` or `(vertical, "-|", horizontal)`.

```example
set-style(content: (padding: .05))
content((30deg, 1), $ p_1 $, name: "p1")
content((75deg, 1), $ p_2 $, name: "p2")

line((-0.2, 0), (1.2, 0), name: "xline")
content("xline.end", $ q_1 $, anchor: "west")

line((2, -0.2), (2, 1.2), name: "yline")
content("yline.end", $ q_2 $, anchor: "south")

line("p1.south-east", (horizontal: (), vertical: "xline.end"))
line("p2.south-east", ((), "|-", "xline.end")) // Short form
line("p1.south-east", (vertical: (), horizontal: "yline.end"))
line("p2.south-east", ((), "-|", "yline.end")) // Short form
```

=== Interpolation

Use this to linearly interpolate between two coordinates `a` and `b` with a given distance `number`. If `number` is a type:number the position will be at the absolute distance away from `a` towards `b`, a type:ratio can be given instead to be the relative distance between `a` and `b`. An type:angle can also be given for the general meaning: "First consider the line from `a` to `b`. Then rotate this line by `angle` around point `a`. Then the two endpoints of this line will be `a` and some point `c`. Use the point `c` for the subsequent computation."

/ a: type:coordinate
  The coordinate to interpolate from.


/ b: type:coordinate
  The coordinate to interpolate to.


/ number: type:ratio or type:number
  The distance between `a` and `b`. A type:ratio will be the relative
  distance between the two points, a type:number will be the absolute
  distance between the two points.


/ angle: type:angle (default: 0deg)
  Angle between $arrow(A B)$ and $arrow(A P)$, where $P$ is the resulting
  coordinate. This can be used to get the _normal_ for a tangent between two
  points.


Can be used implicitly as an array in the form `(a, number, b)` or `(a, number, angle, b)`.

```example
grid((0,0), (3,3), help-lines: true)

line((0,0), (2,2), name: "a")
for i in (0%, 20%, 50%, 80%, 100%, 125%) { // Relative distance
  content(("a.start", i, "a.end"),
  box(fill: white, inset: 1pt, [#i]))
}

line((1,0), (3,2), name: "b")
for i in (0, 0.5, 1, 2) { // Absolute distance
  content(("b.start", i, "b.end"),
  box(fill: white, inset: 1pt, text(red, [#i])))
}
```



```example
grid((0,0), (3,3), help-lines: true)
line((1,0), (3,2))
line((1,0), ((1, 0), 1, 10deg, (3,2)))
fill(red)
stroke(none)
circle(((1, 0), 50%, 10deg, (3, 2)), radius: 2pt)
```



```example
grid((0,0), (4,4), help-lines: true)

fill(black)
stroke(none)
let n = 16
for i in range(0, n+1) {
  circle(((2,2), i / 8, i * 22.5deg, (3,2)), radius: 2pt)
}
```

You can even chain them together!

```example
grid((0,0), (3, 2), help-lines: true)
line((0,0), (3,2))
stroke(red)
line(((0,0), 0.3, (3,2)), (3,0))
fill(red)
stroke(none)
circle(
  ( // a
    (((0, 0), .3, (3, 2))),
    0.7,
    (3,0)
  ),
  radius: 2pt
)
```



```example
grid((0,0), (3, 2), help-lines: true)
line((1,0), (3,2))
for (l, c) in ((0cm, "0cm"), (1cm, "1cm"), (15mm, "15mm")) {
  content(((1,0), l, (3,2)), box(fill: white, $ #c $))
}
```

Interpolation coordinates can be used to get the _normal_ on a tangent:

```example
let (a, b) = ((0,0), (3,2))
line(a, b)
// Get normal for tangent from a to () with distance .5, at a
circle(a, radius: .1, fill: black)
line((a, .7, b), (a: (), b: a, number: .5, angle: 90deg), stroke: red)
```

=== Projection

To project a point `pt` onto a line from `a` to `b`, you can use the
`(project: pt, onto: (a, b))` or short `(pt, "_|_", a, b)` coordinate.

```exapmle
set-style(fill: black, radius: 0.1)

circle(name: "A", (0, 0))
circle(name: "B", (3, 1))
circle(name: "P", (1.9, -1.6))

line("A", "B")
line("P", (project: "P", onto: ("A", "B")))
```

=== Function

An array where the first element is a function and the rest are coordinates will cause the function to be called with the resolved coordinates. The resolved coordinates will be given as a type:vector that represents an xyz point in space.

The example below shows how to use this system to create an offset from an anchor, however this could easily be replaced with a [relative coordinate](#relative) with the `to` argument set.

```example
circle((0, 0), name: "c")
fill(red)
circle((v => cetz.vector.add(v, (0, -1)), "c.west"), radius: 0.3)
```

== Anchors <Anchors>

You can refer to a position relative to an element by using its anchors. Anchors come in three different variations but can all be used in two ways.

The first is by using the `anchor` argument on an element. When given, the element will be translated such that the given anchor will be where the given position is. This is supported by all elements that have the `anchor` argument.

```example
// Draw a circle and place its "west" anchor at the origin.
circle((0,0), anchor: "west")

// Draw a smaller red circle at the origin.
fill(red)
stroke(none)
circle((0,0), radius: 0.3)
```

The second is by using #link(<coor-anchor>)[anchor coordinates]. You must first give the element a name by passing a string to its `name` argument, you can then use its anchors to place other elements. Note that this is only available for elements that have a `name` argument.

```example
// Name the circle
circle((0,0), name: "circle")

// Draw a smaller red circle at "circle"'s east anchor
fill(red)
stroke(none)
circle("circle.east", radius: 0.3)
```

=== Named

Named anchors are normally unique to the type of element, such as a bezier curve's control points. Other border and path anchors specify their own named anchors that are available to all elements that support border or path anchors.

Elements that have an `anchor` argument also have a "default" named anchor. You can use it by just giving the element's name without an anchor.

=== Border

A border anchor refers to a point on the element's border where a ray is cast from the element's center at a given angle and hits the border.

They are given as angles where `0deg` is towards the right and `90deg` is up.

Border anchors also specify named compass directions such as "north", "north-east", etc. Border anchors also specify a "center" named anchor which is where the ray cast originates from.

```example
circle((0, 0), name: "circle", radius: 1)

set-style(content: (frame: "rect", stroke: none, fill: white, padding: .1))
content((name: "circle", anchor: 0deg), [0deg], anchor: "west")
content((name: "circle", anchor: 160deg), [160deg], anchor: "south-east")
content("circle.north", [North], anchor: "south")
content("circle.south-east", [South East], anchor: "north-west")
content("circle.south-west", [South West], anchor: "north-east")
```

=== Path

A path anchor refers to a point along the path of an element. They can be given as either a type:number for an absolute distance along the path, or a type:ratio for a relative distance along the path.

Path anchors also specify three anchors "start", "mid" and "end".

```example
line((5,0), (0, 3), name: "line")

set-style(content: (frame: "rect", stroke: none, fill: white, padding: .1))
content("line.start", [0%, 0, "start"], anchor: "east")
content("line.mid", [50%, "mid"])
content("line.end", [100%, "end"], anchor: "west")

content((name: "line", anchor: 75%), [75%])
content((name: "line", anchor: 50pt), [50pt])
```

== Marks

Marks are arrow tips that can be added to the end of path based elements that support the `mark` style key, or can be directly drawn by using the `mark` draw function. Marks are specified by giving their names (or shorthand) as strings and have several options to customise them. You can give an array of names to have multiple marks, and dictionaries can be used in the array for per mark styling.

#import "@preview/cetz:0.5.2"

#align(center, table(
  columns: 3,
  [*Name*], [*Shorthand*], [*Shape*],
  ..(for (name, item) in cetz.mark-shapes.marks {
    let name-to-mnemonic = (:)
    for (name, item) in cetz.mark-shapes.mnemonics {
      let list = name-to-mnemonic.at(item.at(0), default: ())
      list += (raw(name) + if item.at(1).at("reverse", default: false) { " (reversed)" },)
      name-to-mnemonic.insert(item.at(0), list)
    }
    (
      raw(name),
      name-to-mnemonic.at(name, default: ([],)).join([, ]),
      cetz.canvas(cetz.draw.line((), (1, 0), mark: (end: name)))
    )
  })
))


```example
let c = ((rel: (0, -1)), (rel: (2, 0), update: false)) // Coordinates to draw the line, it is not necessary to understand this for this example.

// No marks
line((), (rel: (2, 0), update: false))

// Draws a triangle mark at both ends of the line.
set-style(mark: (symbol: ">"))
line(..c)

// Overrides the end mark to be a diamond but the start is still a triangle.
set-style(mark: (end: "<>"))
line(..c)

// Draws two triangle marks at both ends but the first mark of end is still a diamond.
set-style(mark: (symbol: (">", ">")))
line(..c)

// Sets the stroke of first mark in the sequence to red but the end mark overrides it to be blue.
set-style(mark: (symbol: ((symbol: ">", stroke: red), ">"), end: (stroke: blue)))
line(..c)
```


/ symbol: type:none or type:str or type:array or type:dictionary (default: none)
  This option sets the mark to draw when using the `mark` draw function, or
  applies styling to both mark ends of path based elements. The mark's name or
  shorthand can be given. Multiple marks can be drawn by passing an array of
  names or shorthands. When `none`, no marks will be drawn. A style{" "}
  type:dictionary can be given instead of a type:str to override
  styling for that particular mark, just make sure to still give the mark name
  using the `symbol` key otherwise nothing will be drawn!


/ start: type:none or type:str or type:array or type:dictionary (default: none)
  This option sets the mark to draw at the start of a path based element. It
  will override all options of the `symbol` key and will not affect marks drawn
  using the `mark` draw function.


/ end: type:none or type:str or type:array or type:dictionary (default: none)
  Like `start` but for the mark at the end of a path.


/ length: type:number (default: 0.2cm)
  The size of the mark in the direction it is pointing.


/ width: type:number (default: 0.15cm)
  The size of the mark along the normal of its direction.


/ inset: type:number (default: 0.05cm)
  It specifies a distance by which something inside the arrow tip is set
  inwards; for the stealth arrow tip it is the distance by which the back angle
  is moved inwards.


/ scale: type:float (default: 1)
  A factor that is applied to the mark's length, width and inset.


/ sep: type:number (default: 0.1cm)
  The distance between multiple marks along their path.


/ position-samples: type:int (default: 30)
  Only applicable when marks are used on curves such as bezier and hobby. The
  maximum number of samples to use for calculating curve positions. A higher
  number gives better results but may slow down compilation


/ pos: type:number or type:ratio or type:none (default: none)
  Overrides the mark's position along a path. A number will move it an absolute
  distance, while a ratio will be a distance relative to the length of the path.
  Note that this may be removed in the future in preference of a different
  method.


/ offset: type:number or type:ratio or type:none (default: none)
  Like `pos` but it advances the position of the mark instead of overriding it.


/ anchor: type:str (default: tip)
  Anchor to position the mark at. Can be one of `base`, `center` or `tip`.


/ slant: type:ratio (default: 0%)
  How much to slant the mark relative to the axis of the arrow. 0% means no
  slant 100% slants at 45 degrees.


/ harpoon: type:bool (default: false)
  When true only the top half of the mark is drawn.


/ flip: type:bool (default: false)
  When true the mark is flipped along its axis.


/ reverse: type:bool (default: false)
  Reverses the direction of the mark.


/ xy-up: type:vector (default: (0 or type: 0 or type: 1))
  The direction which is "up" for use when drawing 2D marks.


/ z-up: type:vector (default: (0 or type: 1 or type: 0))
  The direction which is "up" for use when drawing 3D marks.


/ shorten-to: type:int or type:auto or type:none (default: auto)
  Which mark to shorten the path to when multiple marks are given. `auto` will
  shorten to the last mark, `none` will shorten to the first mark (effectively
  disabling path shortening). An integer can be given to select the mark's
  index.


/ transform-shape: type:bool (default: true)
  When `false` marks will not be stretched/affected by the current
  transformation, marks will be placed after the path is transformed.


= Libraries

CeTZ provides more specialised and focused functions in order to draw plots, charts, angles etc. They have been separated from the `draw` module into separate libraries for the sake of organisation and clarity.

== Tree

The tree library allows the drawing of diagrams with simple tree layout algorithms.

=== Nodes

A tree node is an array consisting of the node's value at index 0 followed by its child nodes. For the default `draw-node` function, the value (the first item) of a node must be of type type:content.

Example of a list of nodes:

```example
cetz.tree.tree(
  (
    [A],
    (
      [B],
      (
        [C],
        ([D],)
      )
    )
  ),
  direction: "right"
)
```

Example of a tree of nodes:

```example
cetz.tree.tree(
  (
    [A],
    (
      [B],
      [C]
    ),
    (
      [D],
      [E]
    )
  ),
  direction: "right"
)
```

=== Drawing and Styling Tree Nodes

The `tree()` function takes an optional `draw-node:` and `draw-edge:` callback function that can be used to customice node and edge drawing.

The `draw-node` function must take the current node and its parents node anchor as arguments and return one or more elements.

For drawing edges between nodes, the `draw-edge` function must take two node anchors and the target node as arguments and return one or more elements.

```example
import cetz.tree
let data = ([\*], ([A], [A.A], [A.B]), ([B], [B.A]))
tree.tree(
  data,
  direction: "right",
  draw-node: (node) => {
    circle((), radius: .35, fill: blue, stroke: none)
    content((), text(white, [#node.content]))
  },
  draw-edge: (parent, child) => {
    let (a, b) = (parent.group-name, child.group-name)
    line((a, .4, b), (b, .4, a))
  }
)
```

= Tutorials

== A Picture for Karl's New Students

This tutorial is intended for new users of CeTZ. It does not give an exhaustive account of all the features of CeTZ, just of those you are likely to use right away. This tutorial also acts as a parallel to Ti*k*Z's tutorial #link("https://tikz.dev/tutorial")[A Picture for Karl's Students].

Karl is a math and chemistry high-school teacher. He used to create the graphics in his worksheets and exams using the Ti*k*Z package with LaTeX. While the results were acceptable, Karl, for his own reasons, has started using Typst instead. He looks through the provided packages in #link("https://typst.app/universe/")[Typst: Universe] and finds CeTZ, which is supposed to stand for "CeTZ, ein Typst Zeichenpaket" and appears appropriate.

=== Problem Statement

Karl wants to put a graphic on the next worksheet for his students. He is currently teaching his students about sine and cosine. He already has the graphic drawn with Ti*k*Z and would like to keep it as close to it as possible:

*Either the example gets rendered using a block or we pre-render it I'm not sure yet.*

=== Setting up the Environment

In CeTZ, to draw a picture, two imports and a function call is all you need. Karl sets up his file as follows:

```typ
#set page(width: auto, height: auto)
#import "@preview/cetz:0.5.3"

We are working on
#cetz.canvas({
  import cetz.draw: *
  line((-1.5, 0), (1.5, 0))
  line((0, -1.5), (0, 1.5))
})
```

When compiled via the Typst web app or the Typst command line interface, the resulting output will contain something that looks like this:


```example
  line((-1.5, 0), (1.5, 0))
  line((0, -1.5), (0, 1.5))
```

Admittedly, not quite the whole picture, yet, but we do have the axes established. Well, not quite, but we have the lines that make up the axes drawn. Karl suddenly has a sinking feeling that the picture is still some way off.

Let's have a more detailed look at the code. First, the package `cetz` is imported. The `canvas` function in the `cetz` module is then called and a pair of curly braces are placed as the function's first (and only) positional argument. The braces create a scope or body, in which more functions can be called, but first must be imported from the `draw` module.

Inside the body there are two `line` functions. They are draw functions that draw straight lines between given positions. The first `line` function is given the parameters `(-1.5, 0), (1.5, 0)`, which refer to a point at position $(-1.5, 0)$ and $(1.5, 0)$. Here, the positions are specified within a special coordinate system in which, initially, one unit is 1cm.

Karl is quite pleased to note that the environment automatically reserves enough space to encompass the picture.

=== Line Construction

The basic building block of all pictures in CeTZ are draw functions. A draw function is a function that can be called inside the canvas body in order to create the graphic, such as `line`, `bezier`, `rect` and many more (not all draw functions _actually_ draw something, like `set-style`, but still effect the outcome of the picture).

In order to draw a path of straight lines, the `line` draw function can be used. You specify the coordinates of the start position by passing an array with two numbers (a type:coordinate type) to the first parameter of `line`. The second coordinate must be given as the second parameter of the function otherwise it will panic. Subsequent coordinates can be passed to the function to draw additional lines between the previous and next coordinates.

```example
line((-1.5, 0), (1.5, 0), (0, -1.5), (0, 1.5))
```

Note that the `canvas` function and import statements have been omitted from the code as they are boiler plate and don't always need to be shown. They are very much still required in order to produce the picture, so just remember they are there okay.

=== Curve Construction

The next think Karl wants to do is to draw the circle. For this, straight lines obviously will not do. Instead, we need some way to draw curves. For this, CeTZ provides several other draw functions, the most useful here would be the `bezier` function. As the name suggests, it can draw a bezier curve when a start and end coordinate is given, as well as one or two control points.

Here is an example (the control points have been added for clarity):

```example
// start and end
circle((0, 0), radius: 2pt, fill: gray)
circle((2, 0), radius: 2pt, fill: gray)
// control points
circle((1, 1), radius: 2pt, fill: gray)
circle((2, 1), radius: 2pt, fill: gray)

bezier((0, 0), (2, 0), (1, 1), (2, 1))
```

So, Karl can now add the first half circle to the picture:

```example
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))

bezier((-1, 0), (0, 1), (-1, 0.555), (-0.555, 1))
bezier((0, 1), (1, 0), (0.555, 1), (1, 0.555))
```

Karl is happy with the result, but finds specifying circles in this way to be extremely awkward. Fortunately, there is a much simpler way.

=== Circle Construction

In order to draw a circle, the `circle` draw function can be used:

```example
circle((0, 0), radius: 10pt)
```

You can also draw an ellipse with this draw function by passing an array of two numbers to the `radius` argument:

```example
circle((0, 0), radius: (20pt, 10pt))
```

To draw an ellipse whose axes are not horizontal and vertical, but point in an arbitrary direction you can use transformations, which are explained later.

So, returning to Karl's problem, he can write `circle((0, 0))` to draw the circle as, by default, the `radius` argument is `1`:

```example
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))

circle((0, 0))
```

At this point, Karl is a bit alarmed that the circle is so small when he wants the final picture to be much bigger. He is pleased to learn that CeTZ has transformation draw functions and scaling everything by a factor of three is very easy. But let us leave the size as it is for the moment to save some space.

=== Rectangle Construction

The next things we would like to have is the grid in the background. There are several ways to produce it. For example, one might draw lots of rectangles. To do so, the `rect` draw function can be used. Two coordinates should be passed as arguments, they specify the corners of the rectangle:

```example
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))

rect((0, 0), (0.5, 0.5))
rect((-0.5, -0.5), (-1, -1))
```

While this may be nice in other situations, this is not really leading anywhere with Karl's problem: First, we would need an awful lot of these rectangles and then there is the border that is not "closed".

So, Karl is about to resort to simply drawing four vertical and four horizontal lines using the nice `line` draw function, when he learns that there is a `grid` draw function.

=== Grid Construction

The `grid` draw function adds a grid to the picture. It will add lines making up a grid that fills the rectangle specified by two coordinates passed to it.

For Karl, the following code could be used:

```example
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))

grid((-1.5, -1.5), (1.5, 1.5), step: 0.5)
```

Having another look at his desired picture, karl notices that it would be nice for the grid to be more subdued. To subdue the grid, Karl adds more named arguments to the `grid` draw function. First, he uses the color `gray` for the grid lines. Second, he reduces the line width to `0.2pt` (Ti*k*Z's `very thin`). Finally, he swaps the ordering of the commands so that the grid is drawn first and everything else on top.

```example
grid((-1.5, -1.5), (1.5, 1.5), step: 0.5, stroke: gray + 0.2pt)
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))
```

=== Adding a Touch of Style

Karl notices that the thickness of the circle and axes paths are much greater than the grid's thickness. He learns that CeTZ's default stroke thickness is actually `1pt` and not Ti*k*Z's `0.4pt`. Karl decides that he would like to use the thinner lines to keep this new picture as close to the original as possible.

We can use the `set-style` draw function to apply styling to all subsequent draw functions, similar to how Typst's `set` and `show` rules work. To set the stroke's thickness he uses the named argument `stroke: 0.4pt`:

```example
set-style(stroke: 0.4pt)
grid((-1.5, -1.5), (1.5, 1.5), step: 0.5, stroke: gray + 0.2pt)
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))
```

Karl can also move the grid's styling into the same `set-style` function by passing it as a dictionary to the `grid` named argument:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
grid((-1.5, -1.5), (1.5, 1.5))
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))
```

=== Arc Construction

Our next obstacle is to draw the arc for the angle. For this, the `arc` draw function can be used, which draws part of a circle or ellipse. This function requires arguments to specify the arc. An example would be `arc((0, 0), start: 10deg, stop: 80deg, radius: 10pt)`, which creates an arc starting at $(0, 0)$ at an angle of $10°$ to $80°$ with a radius of `10pt`. Karl obviously needs an arc from $0°$ to $30°$. The radius should be something relatively small, perhaps around one third of the circle's radius.

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
grid((-1.5, -1.5), (1.5, 1.5))
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))
arc((3mm, 0), start: 0deg, stop: 30deg, radius: 3mm)
```

Karl thinks this is really a bit small and he cannot continue unless he learns how to do scaling. For this, he can use the `scale` draw function at the start of the canvas body

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(1.6)
grid((-1.5, -1.5), (1.5, 1.5))
line((-1.5, 0), (1.5, 0))
line((0, -1.5), (0, 1.5))
circle((0, 0))
arc((3mm, 0), start: 0deg, stop: 30deg, radius: 3mm)
```

As for circles, you can specify the radius as an array of two numbers to get an elliptical arc.

```example
arc((0, 0), start: 0deg, stop: 315deg, radius: (1.75, 1))
```

=== Not Really Path Clipping

In order to save space in this manual, it would be nice to clip Karl's graphics a bit so we can focus on the "interesting" parts. Unfortunately clipping is not currently possible in CeTZ. So instead we can replace the circle with an arc and modify the grid.

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(3)
grid((-0.5, -0.5), (1, 1))
line((-0.5, 0), (1, 0))
line((0, -0.5), (0, 1))
arc((0, 1), start: 90deg, delta: -120deg)
arc((3mm, 0), start: 0deg, stop: 30deg, radius: 3mm)
```

=== Filling and Drawing

Returning to the picture, Karl now wants the angle to be "filled" with a very light green. For this he uses the `fill` styling parameter. Here is what Karl does:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(3)
grid((-0.5, -0.5), (1, 1))
line((-0.5, 0), (1, 0))
line((0, -0.5), (0, 1))
arc((0, 1), start: 90deg, delta: -120deg)
arc(
  (3mm, 0),
  start: 0deg,
  stop: 30deg,
  radius: 3mm,
  mode: "PIE",
  fill: color.mix((green, 20%), white),
)
```

The color `color.mix((green, 20%), white)` means 20% green and 80% white mixed together. In fact `fill` can take any value of type type:color, you can even do shading!

By default arcs are in "OPEN" mode where only the curve is drawn and only the chord of the arc will be filled. By using `mode: "PIE"` the arc will be closed around its origin leaving you with a shape akin to a slice of pie, or in this case an angle which can be properly filled.

=== Specifying Coordinates

Karl now wants to add the sine and cosine lines. He knows already that he can use the `stroke:` styling parameter to set the lines' colors. So, what is the best way to specify the coordinates?

There are different ways of specifying coordinates. The easiest way is to say something like `(10pt, 2cm)`. This means 10pt in $x$-direction and 2cm in $y$-directions. Alternatively, you can also leave out the units as in `(1, 2)`, which means "one times the unit length in the $x$-direction and twice the unit length in the $y$-direction". The unit length defaults to 1cm in both directions.

In order to specify points in polar coordinates, use an type:array of the form `(30deg, 1cm)`, which means 1cm in direction 30 degree. This is obviously quite useful to "get to the point $( cos 30 "degree",  sin 30  "degree")$ on the circle".

You can wrap a coordinate in a type:dictionary with the key `rel` as in `(rel: (0cm, 1cm))`. Such coordinates are interpreted differently: They mean "1cm upwards from the previous specified position, making this the new specified position". You can include the key and value `update: false` in the coordinate `(rel: (2cm, 0cm), update: false)` which means "2cm to the right of the previous specified position and do not change the previous position". For example, we an draw the sine line as follows:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(3)
grid((-0.5, -0.5), (1, 1))
line((-0.5, 0), (1, 0))
line((0, -0.5), (0, 1))
arc((0, 1), start: 90deg, delta: -120deg)
arc(
  (3mm, 0),
  start: 0deg,
  stop: 30deg,
  radius: 3mm,
  mode: "PIE",
  fill: color.mix((green, 20%), white),
)
line((30deg, 1cm), (rel: (0, -0.5)), stroke: red + 1.2pt)
```

Karl used the fact $sin 30 "degree" = 1/2$. However, he very much doubts that his students know this, so it would be nice to have a way of specifying "the point straight down from `(30deg, 1cm)` that lies on the $x$-axis". This is, indeed, possible using a special coordinate: Karl can write `((30deg, 1cm), "|-", (0, 0))`. In general, the meaning of `(p, "|-", q)` is "the intersection of a vertical line through $p$ and a horizontal line through $q$".

Next, let us draw the cosine line. One way would be to use `line(((30deg, 1cm), "|-", (0, 0)), (0, 0))`. Another way is the following: we "continue" from where the sine ends:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(3)
grid((-0.5, -0.5), (1, 1))
line((-0.5, 0), (1, 0))
line((0, -0.5), (0, 1))
arc((0, 1), start: 90deg, delta: -120deg)
arc(
  (3mm, 0),
  start: 0deg,
  stop: 30deg,
  radius: 3mm,
  mode: "PIE",
  fill: color.mix((green, 20%), white),
)
line((30deg, 1cm), (rel: (0, -0.5)), stroke: red + 1.2pt)
line((), (0, 0), stroke: blue + 1.2pt)
```

Note that an empty array `()` is given as the line's starting coordinate. This value means "the previous specified coordinate", which in this case is the end of the cosine line.

=== Intersecting Paths

Karl is left with the line for $tan alpha$, which seems difficult to specify using transformations and polar coordinates. The first - and easiest - thing he can do is so simply use the coordinate `(1, calc.tan(30deg))`.

Karl can, however, also use a more elaborate, but also more "geometric" way of computing the length of the orange line: He can specify intersections of paths as coordinates. The line for $tan alpha$ starts at $(1, 0)$ and goes upward to a point that is at the intersection of a line going "up" and a line going from the origin through `(30deg, 1cm)`. Such computations are made available by the `intersections` function.

What Karl must do is to create two "invisible" paths that intersect at the position of interest. Creating lines that are not otherwise seen can be done by either setting their stroke to type:none or by wrapping them in the `hide` function. Then, Karl can add the `name` parameter to the lines for later reference. Once the lines have been constructed, Karl can use the `intersections` function to get the coordinate for later reference.

```typc
hide({
  line((1, 0), (1, 1), name: "upward line")
  line((0, 0), (30deg, 1.5cm), name: "sloped line") // a bit longer, so that there is an intersection
})

intersections("x", "upward line", "sloped line")
line((1, 0), "x.0", stroke: orange + 1.2pt)
```

=== Adding Marks

Karl now wants to add the little arrow tips at the end of the axes. He has noticed that in many plots, even in scientific journals, these arrow tips seem to be missing, presumably because the generating programs cannot produce them. Karl thinks arrow tips belong at the end of axes. His son agrees. His students do not care about arrow tips.

It turns out that adding arrow tips is pretty easy: Karl adds the `mark` styling parameter with the value `(end: ">")` to the line functions for the axes:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  )
)
scale(3)
grid((-0.5, -0.5), (1.5, 1.5))
line((-0.5, 0), (1.5, 0), mark: (end: ">"))
line((0, -0.5), (0, 1.5), mark: (end: ">"))
arc((0, 0), start: 120deg, stop: -30deg, anchor: "origin")
arc(
  (3mm, 0),
  start: 0deg,
  stop: 30deg,
  radius: 3mm,
  mode: "PIE",
  fill: color.mix((green, 20%), white),
)
line((30deg, 1cm), (rel: (0, -0.5)), stroke: red + 1.2pt)
line((), (0, 0), stroke: blue + 1.2pt)

hide({
  line((1, 0), (1, 1), name: "upward line")
  line((0, 0), (30deg, 1.5cm), name: "sloped line")
})
intersections("x", "upward line", "sloped line")
line((1, 0), "x.0", stroke: orange + 1.2pt)
```

If Karl had used the value `(start: ">")` instead of `(end: ">")`, arrow tips would have been put at the beginning of the path. The value `(start: ">", end: ">")` or `(symbol: ">")` puts the marks at both ends of the path.

Some elements do not support marks. As a rule of thumb, you can add marks only to elements that do not have a closed path.

Karl notices that the marks are unnaturally large, this is because the shape of marks are transformed by default. So the marks are three times as big. This can be resolved by setting the `transform-shape: false` styling parameter. He also wants the mark to be filled and to have a different shape. As done earlier, the `fill` styling parameter can be used to fill marks and a different shape can be obtained by referring to the table of currently [supported marks](../basics/marks).

=== Repeating Things: For-Loops

Karl's next aim is to add little ticks on the axes at positions $-1$, $-1/2$, $1/2$, and $1$. For this, it would be nice to use some kind of "loop", especially since he wishes to do the same thing at each of these positions. Thankfully Typst #link("https://typst.app/docs/reference/scripting/#loops")[has built in loops].

Karl can then use the following code:

```example
set-style(
  stroke: 0.4pt,
  grid: (
    stroke: gray + 0.2pt,
    step: 0.5
  ),
  mark: (
    transform-shape: false,
    fill: black
  )
)
scale(1.7)
grid((-1, -1), (1.5, 1.5))
line((-1, 0), (1.5, 0), mark: (end: "stealth"))
line((0, -1), (0, 1.5), mark: (end: "stealth"))
circle((0, 0))
arc(
  (3mm, 0),
  start: 0deg,
  stop: 30deg,
  radius: 3mm,
  mode: "PIE",
  fill: color.mix((green, 20%), white),
)

for x in (-1, -0.5, 1) {
  line((x, -1pt), (x, 1pt))
}
for y in (-1, -0.5, 0.5, 1) {
  line((-1pt, y), (1pt, y))
}
```

=== Adding Text

Karl is, by now, quite satisfied with the picture. However, the most important parts, namely the labels, are still missing!

CeTZ has the `content` draw function which allows you to place any content onto the canvas at a specified position.

= Advanced

== Custom Types

== type:context

A {{dictionary}} that holds the internal state of the canvas such as the element dictionary, the current transformation matrix, group and canvas unit length.
The following fields are considered stable:
- length (length): Length of one canvas unit as typst length
- transform (matrix): Current 4x4 transformation matrix
- background (none,color,gradient,tiling): The canvas' background
- debug (bool): True if the canvas' debug flag is set
- shared-state (dictionary): State that is not scoped by `group` or `scope` elements and can be used to share canvas-global state

== type:element

A function that, when called with a type:context, returns some data that effects the canvas. Can also be an type:array of this type.

#set page(columns: 2)

= API <api>

== Canvas

=== make-ctx<make-ctx>
fn:make-ctx( \
  •length: type:length, \
  •x: type:number type:vector, \ 
  •y: type:number type:vector, \
  •z: type:number type:vector)
  #sym.arrow.r type:context
Returns an empty context object usable for calling cetz internal functions
 outsides a canvas.

=== canvas<canvas>
fn:canvas( \
  •length: type:length, \
  •x: type:number type:vector, \ 
  •y: type:number type:vector, \
  •z: type:number type:vector, \ 
  •baseline: type:none type:number type:coordinate, \
  •debug: type:bool, \ 
  •background: type:none type:color, \
  •stroke: type:none type:stroke, \ 
  •padding: type:none type:number type:array type:dictionary, \
  •body type:none type:array type:element)
  #sym.arrow.r type:content
Sets up a canvas for drawing on.

== Draw Functions

=== Shapes

==== circle<circle>
fn:circle( \
  •..points-style type:coordinate type:style, \
  •name: type:none type:str, \
  •anchor: type:none type:str)
Draws a circle or ellipse.
 ```example
 // Draw a circle with center (0, 0)
 circle((0, 0))
 ```
 ```example
 // Draw an ellipse
 circle((2, 0), radius: (1, 0.5))
 ```
 ```example
 let (a, b) = ((2, 1), (1, 1))
 // Draw a circle with its center at (2, 1), going
 // through point (1, 1)
 circle(a, b)
 // Show both points
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B])
 ```

===== Styling
 *Root*: `circle`

===== Anchors
   Supports border and path anchors. The `"center"` anchor is the default.

==== circle-through<circle-through>
fn:circle-through( \
  •a type:coordinate, \
  •b type:coordinate, \
  •c type:coordinate, \
  •name: type:none type:str, \
  •anchor: type:none type:str, \
  •..style type:style)
Draws a circle through three coordinates.
 ```example
 let (a, b, c) = ((0, 0), (2, -0.5), (1, 1))
 // Draw a circle through 3 points
 circle-through(a, b, c, name: "c")
 // Show the points
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B]); content(c, [C])
 ```

===== Styling
 *Root*: `circle`
 `circle-through` has the same styling as `circle` except for
 `radius` as the circle's radius is calculated by the
 given coordinates.

===== Anchors
 Supports the same anchors as `circle` as well as:
 / a: Coordinate a
 / b: Coordinate b
 / c: Coordinate c

==== arc<arc>
fn:arc( \
  •position type:coordinate, \
  •start: type:auto type:angle, \ 
  •stop: type:auto type:angle, \
  •delta: type:auto type:angle, \ 
  •name: type:none type:str, \
  •anchor: type:none type:str, \ 
  •..style type:style)
Draws a circular segment.
 ```example
 arc((0,0), start: 45deg, stop: 135deg)
 arc((0,-0.5), start: 45deg, delta: 90deg, mode: "CLOSE")
 arc((0,-1), stop: 135deg, delta: 90deg, mode: "PIE")
 ```
 Note that two of the three angle arguments (`start`, `stop` and `delta`) must be set.
 The current position `()` gets updated to the arc's end coordinate (anchor `arc-end`).

===== Styling
 *Root*: `arc`\

===== Anchors
 Supports border and path anchors.
 / arc-start: The position at which the arc's curve starts, this is the default.
 / arc-end: The position of the arc's curve end.
 / arc-center: The midpoint of the arc's curve.
 / center: The center of the arc, this position changes depending on if the arc is closed or not.
 / chord-center: Center of chord of the arc drawn between the start and end point.
 / origin: The origin of the arc's circle.

==== arc-through<arc-through>
fn:arc-through( \
  •a type:coordinate, \
  •b type:coordinate, \
  •c type:coordinate, \
  •name: type:none type:str, \
  •..style type:style)
Draws an arc that passes through three points a, b and c.
 Note that all three points must not lie on a straight line, otherwise
 the function fails.
 ```example
 let (a, b, c) = ((0, 1), (2, 2), (2, 0))
 // Draw an arc through 3 points
 arc-through(a, b, c)
 // Show the points
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B]); content(c, [C])
 ```

===== Styling
 *Root*: `arc` \
 Uses the same styling as `arc`.

===== Anchors
 For anchors see `arc`.

==== mark<mark>
fn:mark( \
  •from type:coordinate, \
  •to type:coordinate type:angle, \ 
  •..style type:str type:style)
Draws a single mark pointing towards a target coordinate.
 ```example
 // Show a grid
 grid((-1, -1), (1, 1), stroke: gray)
 // Draw a mark with its tip at (0, 0) pointing to (1, 0)
 mark((0, 0), (1, 0), symbol: ")>", scale: 4)
 ```
 ```example
 // Show a grid
 grid((-1, -1), (1, 1), stroke: gray)
 // Draw a mark with its center at (0, 0) pointing to (1, 1)
 mark((0, 0), (1, 1), symbol: ">>", anchor: "center", scale: 5)
 ```
 Note: To place a mark centered at the first coordinate (`from`) use
 the marks `anchor: "center"` style.

===== Styling
 *Root*: `mark`
 You can directly use the styling from mark styling.

==== line<line>
fn:line( \
  •..pts-style type:coordinate type:style, \
  •close: type:bool, \ 
  •name: type:none type:str)
Draws a line, more than two points can be given to create a line-strip.
 ```example
 // Draw a line between two points
 line((0, 0), (1.5, 1))
 ```
 ```example
 // Draw a line between more than two points
 line((0, 0), (1, 0.5), (2, -0.5), (3, 0))
 ```
 ```example
 // Draw a polygon using `close: true`
 line((0, 0), (0, 1), (1, 2), (2, 1), (2,0), close: true)
 ```
 If the first or last coordinates are given as the name of an element,
 that has a `"default"` anchor, the intersection of that element's border
 and a line from the first or last two coordinates given is used as coordinate.
 This is useful to span a line between the borders of two elements. Note, that passing
 strings bypasses custom resolvers when trying to find elements!
 ```example
 circle((1,2), radius: .5, name: "a")
 rect((2,1), (rel: (1,1)), name: "b")
 line("a", "b")
 ```

===== Styling
 *Root:* `line`
 Supports mark styling.

===== Anchors
   Supports path anchors.
   / centroid: The centroid anchor is calculated for _closed non self-intersecting_ polygons if all vertices share the same z value.

==== polygon<polygon>
fn:polygon( \
  •origin type:coordinate, \
  •sides type:int, \
  •angle: type:angle, \
  •name: type:none type:str, \
  •anchor: , \
  •..style )
Draws a regular polygon.
 ```example
 set-style(polygon: (radius: 0.65))
 polygon((0,0), 3, angle: 90deg)
 polygon((0,1.5), 5)
 polygon((0,3), 7)
 ```

===== Styling
 *Root*: `polygon`

==== n-star<n-star>
fn:n-star( \
  •origin type:coordinate, \
  •sides type:int, \
  •angle: type:angle, \
  •name: type:none type:str, \
  •anchor: , \
  •..style )
Draws a n-pointed star.
 ```example
 set-style(n-star: (radius: 0.65))
 n-star((0,0), 5)
 // An 8-pointed star, rotated
 n-star((0,1.5), 8, angle: 11.25deg)
 // A 6-pointed star showing its inner hexagon
 n-star((0,3), 6, show-inner: true)
 ```

===== Styling
 Root: nstar

==== grid<grid>
fn:grid( \
  •from type:coordinate, \
  •to type:coordinate, \
  •name: type:none type:str, \
  •..style type:style)
Draws a grid between two coordinates
 ```example
 // Draw a grid
 grid((0,0), (2,2))
 // Draw a smaller blue grid
 grid((1,1), (2,2), stroke: blue, step: .25)
 ```

===== Styling
 *Root*: `grid`

===== Anchors
   Supports border anchors.

==== content<content>
fn:content( \
  •..args-style type:coordinate type:content type:style, \ 
  •angle: type:angle type:coordinate, \
  •anchor: type:none type:str, \ 
  •name: type:none type:str)
Positions Typst content in the canvas. Note that the content itself is not transformed only its position is.
 ```example
 content((0,0), [Hello World!])
 ```
 To put text on a line you can let the function calculate the angle between its position and a second coordinate by passing it to `angle`:
 ```example
 line((0, 0), (3, 1), name: "line")
 content(
   ("line.start", 50%, "line.end"),
   angle: "line.end",
   padding: .1,
   anchor: "south",
   [Text on a line]
 )
 ```
 ```example
 // Place content in a rect between two coordinates
 content(
   (0, 0),
   (2, 2),
   box(
     par(justify: false)[This is a long text.],
     stroke: 1pt,
     width: 100%,
     height: 100%,
     inset: 1em
   )
 )
 ```

===== Styling
 *Root*: `content`

===== Anchors
 Supports border anchors, the default anchor is set to *center*.
 / mid: Content center, from baseline to top bounds
 / mid-east: Content center extended to the east
 / mid-west: Content center extended to the west
 / base: Horizontally centered baseline of the content
 / base-east: Baseline height extended to the east
 / base-west: Baseline height extended to the west
 / text: Position at the content start on the baseline of the content

==== rect<rect>
fn:rect( \
  •a type:coordinate, \
  •b type:coordinate, \
  •name: type:none type:str, \
  •anchor: type:none type:str, \
  •..style type:style)
Draws a rectangle between two coordinates.
 ```example
 // Draw a rect from A(0, 0) to B(1, 1)
 rect((0, 0), (1, 1))
 // Show the points
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content((0, 0), [A]); content((1, 1), [B])
 ```
 ```example-vertical
 rect((0,0), (rel: (1,1)), radius: 0)
 rect((1*1.25,0), (rel: (1,1)), radius: 25%)
 rect((2*1.25,0), (rel: (1,1)), radius: (north: 50%))
 rect((3*1.25,0), (rel: (1,1)), radius: (north-east: 50%))
 rect((4*1.25,0), (rel: (1,1)), radius: (south-west: 0, rest: 50%))
 rect((5*1.25,0), (rel: (1,1)), radius: (rest: (20%, 50%)))
 ```

===== Styling
 *Root*: `rect`

===== Anchors
   Supports border and path anchors. It's default is the `"center"` anchor.

==== bezier<bezier>
fn:bezier( \
  •start type:coordinate, \
  •end type:coordinate, \ 
  •..ctrl-style type:coordinate type:style, \
  •name: type:none type:str)
Draws a quadratic or cubic bezier curve
 ```example
 let (a, b, c) = ((0, 0), (2, 0), (1, 1))
 bezier(a, b, c)
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B]); content(c, [C])
 ```
 ```example
 let (a, b, c, d) = ((0, 0), (2, 0), (.5, -1), (1.5, 1))
 bezier(a, b, c, d)
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B]); content(c, [C]); content(d, [D])
 ```

===== Styling
 *Root* `bezier`
 Supports marks.

===== Anchors
 Supports path anchors.
 / ctrl-n: nth control point where n is an integer starting at 0

==== bezier-through<bezier-through>
fn:bezier-through( \
  •start type:coordinate, \
  •pass-through type:coordinate, \
  •end type:coordinate, \
  •name: type:none type:str, \ 
  •..style type:style)
Draws a cubic bezier curve through a set of three points.
 See `bezier` for style and anchor details.
 ```example
 let (a, b, c) = ((0, 0), (1, 1), (2, -1))
 bezier-through(a, b, c, name: "curve")
 // Show the computed control points: 1 and 2
 set-style(content: (frame: "circle", padding: 1pt, fill: white))
 content(a, [A]); content(b, [B]); content(c, [C])
 content("curve.ctrl-1", [2]); content("curve.ctrl-0", [1])
 ```

==== catmull<catmull>
fn:catmull( \
  •..pts-style type:coordinate type:style, \
  •close: type:bool, \
  •name: type:none type:str)
Draws a Catmull-Rom curve through a set of points.
 ```example
 catmull((0,0), (1,1), (2,-1), (3,0), tension: .4, stroke: blue)
 catmull((0,0), (1,1), (2,-1), (3,0), tension: .5, stroke: red)
 ```

===== Styling
 *Root*: `catmull`
 Supports marks.

===== Anchors
 Supports path anchors.
 / pt-n: The nth given position (0 indexed so "pt-0" is equal to "start")

==== hobby<hobby>
fn:hobby( \
  •..pts-style type:coordinate type:style, \
  •ta: type:auto type:array, \
  •tb: type:auto type:array, \
  •close: type:bool, \ 
  •name: type:none type:str)
Draws a Hobby curve through a set of points.
 ```example
 hobby((0, 0), (1, 1), (2, -1), (3, 0), omega: 0, stroke: blue)
 hobby((0, 0), (1, 1), (2, -1), (3, 0), omega: 1, stroke: red)
 ```

===== Styling
 *Root* `hobby`
 Supports marks.

===== Anchors
 Supports path anchors.
 / pt-n: The nth given position (0 indexed, so "pt-0" is equal to "start")

==== compound-path<compound-path>
fn:compound-path( \
  •body type:elements, \
  •name: type:none type:str, \ 
  •..style type:style)
Create a new path with each element used as sub-paths.
 This can be used to create paths with holes.
 Unlike `merge-path`, this function groups the shapes as sub-paths
 instead of concatenating them into a single continuous path.
 ```example
 compound-path({
   rect((-1, -1), (1, 1))
   circle((0, 0), radius: .5)
 }, fill: blue, fill-rule: "even-odd")
 ```

===== Anchors
 / *centroid*: Centroid of the _closed and non self-intersecting_ shape. Only exists if `close` is true.
   Supports path anchors and shapes where all vertices share the same z-value.

==== merge-path<merge-path>
fn:merge-path( \
  •body type:elements, \
  •join: type:bool, \
  •ignore-marks: type:bool, \
  •ignore-hidden: type:bool, \
  •close: type:bool, \ 
  •name: type:none type:str, \
  •..style type:style)
Merges two or more paths by concatenating their elements. Anchors and visual styling, such as 
`stroke` and `fill`, are not preserved. When an element's path does not start at the same position the 
previous element's path ended, a straight line is drawn between them so that the final path is 
continuous. You must then pay attention to the direction in which element paths are drawn.
 ```example
 merge-path(fill: white, {
   line((0, 0), (1, 0))
   bezier((), (0, 0), (1,1), (0,1))
 })
 ```
 Elements hidden via [hide](../grouping/hide) are ignored.

===== Anchors
 / centroid: Centroid of the _closed and non self-intersecting_ shape. Only exists if `close` is true.
   Supports path anchors and shapes where all vertices share the same z-value.

==== rect-around<rect-around>
fn:rect-around( \
  •..pts-style type:coordinates type:style, \
  •ignore-marks: type:bool, \
  •ignore-hidden: type:bool, \
  •ignore-floating: type:bool, \ 
  •ignore-shapes: type:bool)
Draws an axis aligned bounding box around all given coordinates and/or elements.
 Everything else (styling, anchors) is similar to `rect`.
 Bounds of elements are calculated by computing the bounding box of their paths,
 or as a fallback, using all anchors of the element.
 ```example
 circle((1, 1), radius: 0.1, fill: blue, name: "c1")
 circle((0, 1), radius: 0.1, fill: red, name: "c2")
 rect((0, 2), (1, 2.5), name: "r1")
 rect-around("c1", "c2", "r1", stroke: yellow, padding: 0.1)
 ```

===== Styling
 The padding attribute can be used to control spacing.
 Other attributes are forwarded to the rect shape.

===== Anchors
 The same as for the rect shape.

==== svg-path<svg-path>
fn:svg-path( \
  •name: type:none type:string, \
  •anchor: type:none type:coordinate, \
  •..commands-style type:any)
Create a new path from a SVG-like list of commands.
 The following commands are supported (uppercase command names use absolute coordinates, 
lowercase use relative coordinates)
 - `("l", coordinate)` line to `coordinate`
 - `("h", number)` Horizontal line
 - `("v", number)` Vertical line
 - `("m", coordinate)` Move to `coordinate`
 - `("c", ctrl-coordinate-a, ctrl-coordinate-b, coordinate)` Cubic bezier curve to `coordinate` with two 
control points a and b
 - `("q", ctrl-coordinate, coordinate)` Quadratic bezier curve
 - `("z",)` Close the current path
 - `("anchor", "<anchor-name>", [coordinate=(0, 0)])` named anchor.
   If the anchor coordinate is unset, the default `(0, 0, 0)` is used.
   The anchor named "default" serves as origin for the `anchor:` argument.
 ```example
 svg-path(("h", 2),
          ("anchor", "here"),
          ("c", (0, 1), (0, 0), (-1, 0)),
          ("v", -0.5),
          ("h", -1),
          ("z",), name: "svg")
 circle("svg.here", fill: white, radius: 0.1cm)
 ```

=== Boolean Operations

==== boolean<boolean>
fn:boolean( \
  •a type:elements type:str, \
  •b type:elements type:str, \ 
  •op: type:string, \
  •fill-rule-a: type:auto type:string, \
  •fill-rule-b: type:auto type:string, \
  •eps: type:auto type:float, \
  •ignore-marks: type:bool, \
  •ignore-hidden: type:bool, \
  •name: type:none type:string, \
  •..style type:style)
Performs a boolean operation on the paths produced by two CeTZ bodies.
 The supported operations are `"union"`, `"intersection"`, `"difference"`,
 and `"xor"`.
 ```example
 boolean(
   { rect((-1, -1), (1, 0)) },
   { circle((0, 0), radius: 0.8) },
   op: "difference",
   fill: blue,
 )
 ```
 Each operand can either be one or more 
string).
 ```example
 rect((-1, -1), (1, 0), name: "r")
 circle((0, 0), radius: 0.8, name: "c")
 boolean("r", "c", op: "difference", fill: blue)
 ```
elements or the name of an already-defined element (a 
 All input subpaths must be closed and lie in a single z-plane. The output
 is a single path drawable in the z-plane of the first input.
 Each operand has its own fill-rule, which decides how its self-overlapping
 or nested subpaths are interpreted as a filled region *before* the
 boolean operation runs. By default (`auto`) the fill-rule is inferred
 from the operand: if every path drawable produced by the body agrees on
 one fill-rule (e.g. the body is a single `compound-path(..., fill-rule:
 "even-odd")`), that value is used; otherwise it falls back to
 `boolean`'s own resolved style.

=== Clipping

==== clip<clip>
fn:clip( \
  •clipping-region type:elements type:str, \
  •body type:elements type:str, \
  •mode: type:string, \
  •clip-fill-rule: type:auto type:string, \
  •body-fill-rule: type:auto type:string, \
  •eps: type:auto type:float, \ 
  •ignore-marks: type:bool, \
  •ignore-hidden: type:bool, \
  •name: type:none type:string)
Clips one or more path drawables by a closed clip region.
 `clipping-region` may contain multiple closed path drawables. `body` may
 resolve to one or more path drawables, each of which may contain both open
 and closed subpaths.
 With `mode: "inside"`, each path drawable in `body` is clipped independently.
 Its stroke and fill are handled separately:
 + If its `stroke` is not `none`, the result retains only the portions of all
   its subpaths inside `clipping-region`.
 + If its `fill` is not `none`:
   - Its closed subpaths define that drawable's filled area according to
     `body-fill-rule`. A Boolean intersection between that area and
     `clipping-region` produces its filled output, which is a newly generated
     path with a fill but no stroke.
   - Its open subpaths do not participate in this Boolean operation and
     produce no filled output.
 ```example
 clip(
   { circle((0, 0), radius: 1) },
   {
     circle(
       (0.6, 0.2),
       radius: 0.75,
       fill: rgb("#b7e4c7"),
       stroke: 1.5pt + green,
     )
     line((-1.5, 0), (1.5, 0), stroke: 2pt + blue)
   },
   mode: "inside",
 )
 ```
Styling

==== set-style<set-style>
fn:set-style( \
  •..style type:style)
Set current style

==== fill<fill>
fn:fill( \
  •fill type:paint)
Set current fill style
 Shorthand for `set-style(fill: <fill>)`

==== stroke<stroke>
fn:stroke( \
  •stroke type:stroke)
Set current stroke style
 Shorthand for `set-style(stroke: <fill>)`

==== register-mark<register-mark>
fn:register-mark( \
  •symbol type:str, \
  •body type:function, \ 
  •mnemonic: type:none type:str, \
  •tip: type:none type:number type:coordinate, \
  •base: type:none type:number type:coordinate, \ 
  •center: type:none type:number type:coordinate, \
  •reverse-tip: type:none type:number type:coordinate, \
  •reverse-base: type:none type:number type:coordinate, \
  •reverse-center: type:none type:number type:coordinate)
Register a custom mark to the canvas
 The mark should contain both anchors called *tip* and *base* that are used to determine the marks 
orientation. If unset both default to `(0, 0)`.
 An anchor named *center* is used as center of the mark, if present. Otherwise the mid between *tip* 
and *base* is used.
 ```example
 register-mark(":)", style => {
   circle((0,0), radius: .5, fill: yellow)
   arc((0,0), start: 180deg + 30deg, delta: 180deg - 60deg, anchor: "origin", radius: .3)
   circle((-0.15, 0.15), radius: .1, fill: white)
   circle((-0.10, 0.10), radius: .025, fill: black)
   circle(( 0.15, 0.15), radius: .1, fill: white)
   circle(( 0.20, 0.10), radius: .025, fill: black)
   anchor("tip",  ( 0.5, 0))
   anchor("base", (-0.5, 0))
 })
 line((0,0), (2,0), mark: (end: ":)"))
 ```

=== Grouping

==== hide<hide>
fn:hide( \
  •body type:element, \
  •bounds: type:bool)
Hides an element.
 Hidden elements are not drawn to the canvas, are ignored when calculating bounding boxes and 
discarded by [`merge-path`](../shapes/merge-path). All other behaviours remain the same as a non
hidden element.
 ```example
 set-style(radius: .5)
 intersections("i", {
   circle((0,0), name: "a")
   circle((1,2), name: "b")
   // Use a hidden line to find the border intersections
   hide(line("a.center", "b.center"))
 })
 line("i.0", "i.1")
 ```

==== floating<floating>
fn:floating( \
  •body type:element)
Places an element without affecting bounding boxes.
 Floating elements are drawn to the canvas but are ignored when calculating bounding boxes. All 
other behaviours remain the same.
 ```example
 group(name: "g", {
   content((1,0), [Normal])
   content((0,1), [Normal])
   floating(content((.5,1.5), [Floating]))
 })
 set-style(stroke: red)
 rect("g.north-west", "g.south-east")
 ```

==== scope<scope>
fn:scope( \
  •body type:elements type:function)
This element acts as a scope, all state changes such as transformations and styling only affect the 
elements in the scope.
 Elements after the scope are not affected by the changes inside the scope.
 In contrast to `group`, the `scope` element does not create a named element itself and "leaks" body 
elements and anchors to the outside.

==== intersections<intersections>
fn:intersections( \
  •name type:str, \
  •..elements type:elements type:str, \ 
  •samples: type:int, \
  •sort: type:none type:function, \
  •ignore-marks: type:bool, \
  •dedup: type:bool)
Calculates the intersections between multiple paths and creates one anchor per intersection point.
 All resulting anchors will be named numerically, starting at `0`. i.e., a call `intersections("a", ...)` will 
generate the anchors `"a.0"`, `"a.1"`, `"a.2"` to `"a.n"`, depending of the number of intersections.
 ```example
 intersections("i", {
   circle((0, 0))
   bezier((1,-2), (1,2), (-3,-1), (2,1))
   line((0,-1), (0,1))
   rect((0,-2),(1.2,2))
 })
 for-each-anchor("i", (name) => {
   circle("i." + name, radius: .1, fill: blue)
 })
 ```
 You can also use named elements:
 ```example
 circle((0,0), name: "a")
 rect((0,0), (1,1), name: "b")
 intersections("i", "a", "b")
 for-each-anchor("i", (name) => {
   circle("i." + name, radius: .1, fill: blue)
 })
 ```
 You can calculate intersections with hidden elements by using [`hide`](./hide).
   CeTZ provides the following sorting functions:
     - sorting.points-by-distace(points, reference: (0, 0, 0))
     - sorting.points-by-angle(points, reference: (0, 0, 0))

==== group<group>
fn:group( \
  •body type:elements type:function, \
  •name: type:none type:str, \
  •anchor: type:none type:str, \
  •..style type:style)
Groups one or more elements together. This element acts as a scope, all state changes such as 
transformations and styling only affect the elements in the group. Elements after the group are not 
affected by the changes inside the group.
 ```example
 // Create group
 group({
   stroke(5pt)
   scale(.5); rotate(45deg)
   rect((-1,-1),(1,1))
 })
 rect((-1,-1),(1,1))
 ```

===== Styling
 *Root:* `group`

===== Anchors
 Supports border and path anchors of the axis aligned bounding box of all the child elements of the 
group.
 You can add custom named anchors to the group by using the [anchor](./anchor) element while in 
the scope of said group, see [anchor](./anchor) for more details.
 The default anchor is `"center"` but this can be overridden by using [anchor](./anchor) to place a 
new anchor called `"default"`.
 When using named elements within a group, you can access the element's anchors outside of the 
group by using the implicit anchor coordinate. e.g. `"a.b.north"`
 ```example
 group(name: "a", {
   circle((), name: "b")
 })
 circle("a.b.south", radius: 0.2)
 circle((name: "a", anchor: "b.north"), radius: 0.2)
 ```

==== anchor<anchor>
fn:anchor( \
  •name type:str, \
  •position type:coordinate)
Creates a new anchor for the current group. The new anchor will be accessible from inside the 
group by using just the anchor's name as a coordinate.
 ```example
 // Inside a group
 group(name: "g", {
   circle((0,0))
   anchor("x", (.4, .1))
   circle("x", radius: .2)
 })
 circle("g.x", radius: .1)
 ```
 ```example
 // At the root scope
 anchor("x", (1, 1))
 // ...
 circle("x", radius: .1)
 ```

==== copy-anchors<copy-anchors>
fn:copy-anchors( \
  •element type:str, \
  •filter: type:auto type:array)
Copies multiple anchors from one element into the current group. Panics when used outside of a 
group. Copied anchors will be accessible in the same way anchors created by the `anchor` element 
are.

==== set-ctx<set-ctx>
fn:set-ctx( \
  •callback type:function)
An advanced element that allows you to modify the current canvas 
context.
 Note: The transformation matrix (`transform`) is rounded after calling the `callback` function and 
therefore might be not exactly the matrix specified. This is due to rounding errors and should not 
cause any problems.
 ```example-vertical
 // Setting custom shared state
 set-ctx(ctx => {
   ctx.shared-state.my-state = (
     key: 123
   )
   return ctx
 })
 // ...
 // Access the context object
 get-ctx(ctx => content((), [#repr(ctx.shared-state)]))
 ```
 You can store shared context data under a key in the `ctx.shared-state`
 dictionary. Note: the `ctx.shared-state` dictionary is not scoped by
 `group` or `scope` elements and can be used for canvas global state.

==== get-ctx<get-ctx>
fn:get-ctx( \
  •callback type:function)
An advanced element that allows you to read the current `context` through a callback and return 
`element`s based on it.
 ```example-vertical
 // Print the transformation matrix
 get-ctx(ctx => {
   content((), [#repr(ctx.transform)])
 })
 ```

==== for-each-anchor<for-each-anchor>
fn:for-each-anchor( \
  •name type:str, \
  •callback type:function, \ 
  •exclude: type:array)
Iterates through all named anchors of an element and calls a callback for each one.
 ```example-vertical
 // Label nodes anchors
 rect((0, 0), (2,2), name: "my-rect")
 for-each-anchor("my-rect", exclude: ("start", "mid", "end"), (name) => {
    content((), box(inset: 1pt, fill: white, text(8pt, [#name])), angle: -30deg)
 })
 ```

==== on-layer<on-layer>
fn:on-layer( \
  •layer type:float type:int, \
  •body type:elements type:function)
Places elements on a specific layer.
 A layer determines the position of an element in the draw queue. A lower layer is drawn before a 
higher layer.
 Layers can be used to draw behind or in front of other elements, even if the other elements were 
created before or after. An example would be drawing a background behind a text, but using the 
text's calculated bounding box for positioning the background.
 ```example
 // Draw something behind text
 set-style(stroke: none)
 content((0, 0), [*This is an example.*], angle: 65deg, name: "text")
 on-layer(-1, {
   circle("text.north-east", radius: .3, fill: red)
   circle("text.south", radius: .4, fill: green)
   circle("text.north-west", radius: .2, fill: blue)
 })
 ```

=== Transformation

==== set-transform<set-transform>
fn:set-transform( \
  •mat type:none type:matrix)
Overwrites the transformation matrix.

==== transform<transform>
fn:transform( \
  •mat type:none type:matrix)
Applies a $4 times 4$ transformation matrix to the current transformation.
 Given the current transformation $C$ and the new transformation $T$,
 the function sets the new canvas' transformation $C'$ to $C' = C T$.

==== rotate<rotate>
fn:rotate( \
  •..angles type:angle, \
  •origin: type:none type:coordinate)
Rotates the transformation matrix on the z-axis by a given angle or other axes when specified.
 ```example
 // Rotate on z-axis
 rotate(z: 45deg)
 rect((-1,-1), (1,1))
 // Rotate on y-axis
 rotate(y: 80deg)
 circle((0,0))
 ```

==== translate<translate>
fn:translate( \
  •..args type:vector type:float type:length, \
  •pre: type:bool)
Translates the transformation matrix by the given vector or dictionary.
 ```example
 // Outer rect
 rect((0, 0), (2, 2))
 // Inner rect
 translate(x: .5, y: .5)
 rect((0, 0), (1, 1))
 ```

==== scale<scale>
fn:scale( \
  •..args type:float type:ratio, \
  •origin: type:none type:coordinate)
Scales the transformation matrix by the given factor(s).
 ```example
 // Scale the y-axis
 scale(y: 50%)
 circle((0,0))
 ```
 Note that content like text does not scale automatically. See `auto-scale` styling of content for that.

==== set-origin<set-origin>
fn:set-origin( \
  •origin type:coordinate)
Sets the given position as the new origin `(0, 0, 0)`
 ```example
 // Draw some rect
 rect((0,0), (2,2), name: "r")
 // Move (0, 0) to the top edge of “r”
 set-origin("r.north")
 circle((0, 0), radius: .1, fill: white)
 ```

==== move-to<move-to>
fn:move-to( \
  •pt type:coordinate)
Sets the previous coordinate.
 The previous coordinate can be used via `()` (empty coordinate).
 It is also used as base for relative coordinates if not specified
 otherwise.
 ```example
 circle((), radius: .25)
 move-to((1,0))
 circle((), radius: .15)
 ```

==== set-viewport<set-viewport>
fn:set-viewport( \
  •from type:coordinate, \
  •to type:coordinate, \ 
  •bounds: type:vector)
Span viewport between two coordinates and set-up scaling and translation
 ```example
 rect((0,0), (2,2))
 set-viewport((0,0), (2,2), bounds: (10, 10))
 circle((5,5))
 ```

=== Projection

==== ortho<ortho>
fn:ortho( \
  •x: type:angle, \
  •y: type:angle, \
  •z: type:angle, \ 
  •sorted: type:bool, \
  •cull-face: type:none type:str, \
  •reset-transform: type:bool, \
  •flatten: type:bool, \
  •body type:element)
Set-up an orthographic projection environment.
 This is a transformation matrix that rotates elements around the x, the y and the z axis by the 
parameters given.
 By default an isometric projection (x ≈ 35.264°, y = 45°) is set.
 ```example
 ortho({
   on-xz({
     rect((-1,-1), (1,1))
   })
 })
 ```

==== on-xy<on-xy>
fn:on-xy( \
  •z: type:number, \
  •body type:element)
Draw elements on the xy-plane with optional z offset.
 All vertices of all elements will be changed in the following way: $mat(x, y, z_"argument")$, where 
$z_"argument"$ is the z-value given as argument.
 ```example
 ortho({
   on-xy({
     rect((-1, -1), (1, 1))
   })
 })
 ```

==== on-xz<on-xz>
fn:on-xz( \
  •y: type:number, \
  •body type:element)
Draw elements on the xz-plane with optional y offset.
 All vertices of all elements will be changed in the following way: $mat(x, y_"argument", y)$, where 
$y_"argument"$ is the y-value given as argument.
 ```example
 ortho({
   on-xz({
     rect((-1, -1), (1, 1))
   })
 })
 ```

==== on-zy<on-zy>
fn:on-zy( \
  •x: type:number, \
  •body type:element)
Draw elements on the zy-plane with optional x offset.
 All vertices of all elements will be changed in the following way:
 $mat(x_"argument", y, x)$, where $x_"argument"$ is the x-value given
 as argument.
 ```example
 ortho({
   on-zy({
     rect((-1, -1), (1, 1))
   })
 })
 ```

==== perspective<perspective>
fn:perspective( \
  •x: type:angle, \
  •y: type:angle, \
  •z: type:angle, \
  •distance: type:number type:auto, \
  •sorted: type:bool, \
  •cull-face: type:none type:str, \
  •reset-transform: type:bool, \
  •body type:element)
Set-up a perspective projection environment.
 Coordinates are transformed by a view matrix and then projected with
 perspective division:
 $x' = (d_"ref" * x) / w$ and $y' = (d_"ref" * y) / w$,
 where $w = max(-z, "near")$ in view space.
 By default this uses the same isometric camera angles as `ortho`, but with
 perspective foreshortening.
 ```example
 perspective({
   on-xz({
     rect((-1,-1), (1,1))
   })
 })
 ```

=== Utility

==== assert-version<assert-version>
fn:assert-version( \
  •min type:version, \
  •max: type:none type:version, \ 
  •hint: type:string)
Assert that the cetz version of the canvas matches the given version (range).

==== register-coordinate-resolver<register-coordinate-resolver>
fn:register-coordinate-resolver( \
  •resolver type:function)
Push a custom coordinate resolve function to the list of coordinate
 resolvers. This resolver is scoped to the current context scope!
 A coordinate resolver must be a function of the format `(context, coordinate) => coordinate`. And 
must _always_ return a valid coordinate or panic, in case of an error.
 If multiple resolvers are registered, coordinates get passed through all
 resolvers in reverse registering order. All coordinates get passed to cetz'
 default coordinate resolvers.
 ```example
 register-coordinate-resolver((ctx, c) => {
   if type(c) == dictionary and "log" in c {
     c = c.log.map(n => calc.log(n, base: 10))
   }
   return c
 })
 circle((log: (10, 1e-6)), radius: .25)
 circle((log: (100, 1e-6)), radius: .25)
 circle((log: (1000, 1e-6)), radius: .25)
 ```

== Libraries

=== Angle

==== angle<angle>
fn:angle( \
  •origin type:coordinate, \
  •a type:coordinate, \
  •b type:coordinate, \
  •direction: type:string, \
  •label: type:none type:content type:function, \
  •name: type:none type:str, \
  •..style type:style)
Draw an angle counter-clock-wise between `a` and `b` through origin `origin`
 ```example
 line((0, 0), (60deg, 2), name: "a")
 line((0, 0), (330deg, 2), name: "b")
 // Draw an angle between the two lines
 cetz.angle.angle("a.start", "a.end", "b.end", label: $alpha$,
   mark: (end: ">"), radius: 1.5)
 cetz.angle.angle("a.start", "b.end", "a.end", label: $beta$,
   radius: 50%, direction: "ccw")
 ```

===== Styling
 *Root:* `angle` \

===== Anchors
 / a: Point a
 / b: Point b
 / origin: Origin
 / label: Label center
 / start: Arc start
 / end: Arc end

==== right-angle<right-angle>
fn:right-angle( \
  •origin type:coordinate, \
  •a type:coordinate, \
  •b type:coordinate, \
  •label: type:none type:content, \
  •name: type:none type:str, \
  •..style type:style)
Draw a right angle between `a` and `b` through origin `origin`
 ```example
 line((0,0), (1,2), name: "a")
 line((0,0), (2,-1), name: "b")
 // Draw an angle between the two lines
 cetz.angle.right-angle(
   "a.start",
   "a.end",
   "b.end",
   radius: 1.5
 )
 ```

===== Styling
 Styling is the same as the `angle` function.

===== Anchors
 Anchors are the same as the `angle` function

=== Tree

==== default-draw-edge<default-draw-edge>
fn:default-draw-edge( \
  •parent type:node, \
  •child type:node)
Default edge draw callback

==== default-draw-node<default-draw-node>
fn:default-draw-node( \
  •node type:node)
Default node draw callback

==== tree<tree>
fn:tree( \
  •root type:array, \
  •draw-node: type:auto type:function, \ 
  •draw-edge: type:none type:auto type:function, \
  •direction: type:str, \ 
  •grow: type:float, \
  •spread: type:float, \
  •name: type:none type:str, \
  •node-layer: type:int, \
  •edge-layer: type:int, \ 
  •measure-content: , \
  •anchor: type:none type:string, \
  •group-name-prefix: type:string)
Lays out and renders tree nodes.
 For each node, the `tree` function creates an anchor of the format `"[<child-index>-]<child-index>"` 
(the root is `"0"`, its first child `"0-0"`, second `"0-1"` and so on) that can be used to query a nodes 
position on the canvas.
 ```example-vertical
 import cetz.tree
 set-style(content: (padding: .1))
 tree.tree(([Root], ([A], [A.A], [A.B]), ([B], [B.A])))
 ```
 The `node` object passed to callbacks contains the following keys:
   - `name` (str): Name of the node's anchor
   - `group-name` (str): Name of the node's group element
   - `depth` (int): Depth of the node
   - `n` (int): Sibling index of the node
   - `content` (any): Content of the node

===== Parameters

- *root* (type:array): A nested array of content that describes the structure the tree should take. Example: `([root], [child 1], ([child 2], [grandchild 1]))`
- *draw-node* (type:auto, type:function): The function to call to draw a node. The function will be passed the node to draw (a dictionary with a `content` key) and is expected to return elements (`(node) => elements`). The node must be drawn at the `(0,0)` coordinate. If `auto` is given, just the node's value will be drawn as content.
- *draw-edge* (type:none, type:auto, type:function): The function to call draw an edge between two nodes. The function will be passed the name of the starting node, the name of the ending node, the start node, the end node, and is expected to return elements (`(parent-node, child-node) => elements`). If `auto` is given, a straight line will be drawn between nodes.
- *direction* (type:str): A string describing the direction the tree should grow in ("up", "down", "left", "right")
- *grow* (type:float): Depth grow factor
- *spread* (type:float): Sibling spread factor
- *name* (type:none, type:str): The tree element's name
- *node-layer* (type:int): Layer to draw nodes on
- *edge-layer* (type:int): Layer to draw edges on
- *anchor* (type:none, type:string): Name of the anchor to align the tree to. Use the root node anchor (`"0"`) to align the tree to the root nodes position.
- *group-name-prefix* (type:string): Prefix of node group names

=== Decorations

==== Path

===== zigzag<zigzag>
fn:zigzag( \
  •target type:drawable, \
  •name: type:none type:string, \ 
  •close: type:auto type:bool, \
  •..style type:style)
Draw a zig-zag or saw-tooth wave along a path.
 The number of tooths can be controlled via the `segments` or `segment-length` style key, and the 
width via `amplitude`.
 ```example
 line((0,0), (2,1), stroke: gray)
 cetz.decorations.zigzag(line((0,0), (2,1)), amplitude: .25, start: 10%, stop: 90%)
 ```

====== Styling
 *Root*: `zigzag`

===== coil<coil>
fn:coil( \
  •target type:drawable, \
  •close: type:auto type:bool, \ 
  •name: type:none type:string, \
  •..style type:style)
Draw a stretched coil/loop spring along a path
 The number of windings can be controlled via the `segments` or `segment-length` style key, and 
the width via `amplitude`.
 ```example
 line((0,0), (2,1), stroke: gray)
 cetz.decorations.coil(line((0,0), (2,1)), amplitude: .25, start: 10%, stop: 90%)
 ```

====== Styling
 *Root*: `coil`

===== wave<wave>
fn:wave( \
  •target type:drawable, \
  •close: type:auto type:bool, \ 
  •name: type:none type:string, \
  •..style type:style)
Draw a wave along a path using a catmull-rom curve
 The number of phases can be controlled via the `segments` or `segment-length` style key, and the 
width via `amplitude`.
 ```example
 line((0,0), (2,1), stroke: gray)
 cetz.decorations.wave(line((0,0), (2,1)), amplitude: .25, start: 10%, stop: 90%)
 ```

====== Styling
 *Root*: `wave`
 - tension (float) = 0.5 Catmull-Rom curve tension, see [Catmull](/api/draw-functions/shapes/
catmull)

===== square<square>
fn:square( \
  •target type:drawable, \
  •close: type:auto type:bool, \ 
  •name: type:none type:string, \
  •..style type:style)
Draw a square-wave along a path using a line-strip
 The number of phases can be controlled via the `segments` or `segment-length` style key, and the 
width via `amplitude`.
 ```example
 line((0,0), (2,1), stroke: gray)
 cetz.decorations.square(line((0,0), (2,1)), amplitude: .25, start: 10%, stop: 90%)
 ```

====== Styling
 *Root*: `squre`
 - factor (ratio) = 50% Square-Wave midpoint
Brace

===== brace<brace>
fn:brace( \
  •start type:coordinate, \
  •end type:coordinate, \
  •..style type:style, \
  •name: type:string type:none)
Draw a curly brace between two points.
 ```example
 cetz.decorations.brace((0,1),(2,1))
 cetz.decorations.brace((0,0),(2,0), outer-inset: 0)
 ```

====== Styling
 *Root:* `brace`
 Use the `fill` style for tapered braces and set `stroke` to none.

===== Anchors
 / start: Where the brace starts, same as the `start` parameter.
 / end: Where the brace end, same as the `end` parameter.
 / spike: Point of the spike, halfway between `start` and `end` and shifted by `amplitude` towards 
the pointing direction.
 / content: Point to place content/text at, in front of the spike.
 / center: Center of the enclosing rectangle.

===== flat-brace<flat-brace>
fn:flat-brace( \
  •start type:coordinate, \
  •end type:coordinate, \ 
  •flip: type:bool, \
  •debug: type:bool, \
  •name: type:str type:none, \
  •..style type:style)
Draw a flat curly brace between two points.
 ```example
 cetz.decorations.flat-brace((0,1),(2,1))
 cetz.decorations.flat-brace((0,0),(2,0),
   curves: .2,
   aspect: 25%)
 cetz.decorations.flat-brace((0,-1),(2,-1),
   outer-curves: 0,
   aspect: 75%)
 ```
 This mimics the braces from TikZ's #link("https://github.com/pgftikz/pgf/blob/6e5fd71581ab04351a89553a259b57988bc28140/tex/generic/pgf/libraries/decorations/pgflibrarydecorations.pathreplacing.code.tex#L136-L185")[`decorations.pathreplacing` library].
 In contrast to the `brace` function, these braces use straight line segments, resulting in better looks 
for long braces with a small amplitude.

====== Styling
 *Root:* `flat-brace`
 - aspect (ratio) = 50% Determines the fraction of the total length where the spike will be placed.

====== Anchors
 / start: Where the brace starts, same as the `start` parameter.
 / end: Where the brace end, same as the `end` parameter.
 / spike: Point of the spike's top.
 / content: Point to place content/text at, in front of the spike.
 / center:  Center of the enclosing rectangle.

=== Palette

==== new<new>
fn:new( \
  •base: type:style, \
  •colors: type:none type:array, \
  •dash: type:none type:array)
  #sym.arrow.r type:function
Create a new palette based on a base style
 ```example
 let p = cetz.palette.new(colors: (red, blue, green))
 for i in range(0, p("len")) {
   set-style(..p(i, fill: false, stroke: true))
   circle((0,0), radius: .75, stroke: 1.5pt)
   set-origin((0,0.72))
 }
 ```
The functions returned by this function have the following named arguments:

- fill (bool) = true: If true, the returned fill color is one of the colors from the `colors` list, otherwise the base styles fill is used.

- stroke (bool) = false: If true, the returned stroke color is one of the colors from the `colors` list, otherwise the base styles stroke color is used.

 You can use a palette for stroking via: `red.with(stroke: true)`.

== Internals

=== Complex

==== re<re>
fn:re( \
  •V type:complex)
  #sym.arrow.r type:float
Returns the real part of a complex number.

==== im<im>
fn:im( \
  •V type:complex)
  #sym.arrow.r type:float
Returns the imaginary part of a complex number.

==== mul<mul>
fn:mul( \
  •V type:complex, \
  •W type:complex)
Multiplies two complex numbers together and returns the result $V W$.

==== conj<conj>
fn:conj( \
  •V type:complex)
  #sym.arrow.r type:complex
Calculates the conjugate of a complex number.

==== dot<dot>
fn:dot( \
  •V type:complex, \
  •W type:complex)
  #sym.arrow.r type:float
Calculates the dot product of two complex numbers in R^2 $V \cdot W$.

==== normsq<normsq>
fn:normsq( \
  •V type:complex)
  #sym.arrow.r type:float
Calculates the squared normal of a complex number.

==== norm<norm>
fn:norm( \
  •V type:complex)
  #sym.arrow.r type:float
Calculates the normal of a complex number

==== scale<scale>
fn:scale( \
  •V type:complex, \
  •t type:float)
  #sym.arrow.r type:complex
Multiplies a complex number by a scale factor.

==== unit<unit>
fn:unit( \
  •V type:complex)
  #sym.arrow.r type:vector
Returns a unit vector in the direction of a complex number.

==== inv<inv>
fn:inv( \
  •V type:complex)
  #sym.arrow.r type:complex
Inverts a complex number.

==== div<div>
fn:div( \
  •V type:complex, \
  •W type:complex)
  #sym.arrow.r type:complex
Divides two complex numbers.

==== add<add>
fn:add( \
  •V type:complex, \
  •W type:complex)
  #sym.arrow.r type:complex
Adds two complex numbers together.

==== sub<sub>
fn:sub( \
  •V type:complex, \
  •W type:complex)
  #sym.arrow.r type:complex
Subtracts two complex numbers together.

==== arg<arg>
fn:arg( \
  •V type:complex)
Calculates the argument of a complex number.

==== ang<ang>
fn:ang( \
  •V type:complex, \
  •W type:complex)
Get the signed angle of two complex numbers from V to W.

=== Vector

==== as-mat<as-mat>
fn:as-mat( \
  •v type:vector, \
  •mode: type:str)
  #sym.arrow.r type:matrix
Converts a vector to a row or column matrix.

==== as-vec<as-vec>
fn:as-vec( \
  •v type:vector, \
  •init: type:vector)
  #sym.arrow.r type:vector
Ensures a vector has an exact number of components. This is done by passing another vector `init` 
that has the required dimension. If the original vector does not have enough dimensions, the values 
from `init` will be inserted. It is recommended to use a zero vector for `init`.

==== len<len>
fn:len( \
  •v type:vector)
  #sym.arrow.r type:float
Return length/magnitude of a vector.

==== add<add>
fn:add( \
  •v1 type:vector, \
  •v2 type:vector)
  #sym.arrow.r type:vector
Adds two vectors of the same dimension

==== sub<sub>
fn:sub( \
  •v1 type:vector, \
  •v2 type:vector)
  #sym.arrow.r type:vector
Subtracts two vectors of the same dimension

==== dist<dist>
fn:dist( \
  •a type:vector, \
  •b type:vector)
  #sym.arrow.r type:float
Calculates the distance between two vectors by subtracting the length of vector `a` from vector `b`.

==== scale<scale>
fn:scale( \
  •v type:vector, \
  •x type:float)
  #sym.arrow.r type:vector
Multiplys a vector with scalar `x`

==== div<div>
fn:div( \
  •v type:vector, \
  •x type:float)
Divides a vector by scalar `x`

==== neg<neg>
fn:neg( \
  •v type:vector)
  #sym.arrow.r type:vector
Negates each value in a vector

==== norm<norm>
fn:norm( \
  •v type:vector)
  #sym.arrow.r type:vector
Normalizes a vector (divide by its length)

==== element-product<element-product>
fn:element-product( \
  •a type:vector, \
  •b type:vector)
Multiply two vectors component-wise

==== dot<dot>
fn:dot( \
  •v1 type:vector, \
  •v2 type:vector)
  #sym.arrow.r type:float
Calculates the dot product between two vectors.

==== cross<cross>
fn:cross( \
  •v1 type:vector, \
  •v2 type:vector)
  #sym.arrow.r type:vector
Calculates the cross product of two vectors with a dimension of three.

==== angle2<angle2>
fn:angle2( \
  •a type:vector, \
  •b type:vector)
  #sym.arrow.r type:angle
Calculates the angle between two vectors and the x-axis in 2d space

==== angle<angle>
fn:angle( \
  •v1 type:vector, \
  •c type:vector, \
  •v2 type:vector)
Calculates the angle between three vectors

==== lerp<lerp>
fn:lerp( \
  •v1 type:vector, \
  •v2 type:vector, \
  •t type:float)
Linear interpolation between two vectors.

=== Matrix

==== ident<ident>
fn:ident( \
  •size type:int)
  #sym.arrow.r type:matrix
Create a (square) identity matrix with dimensions $"size" times "size"$

==== diag<diag>
fn:diag( \
  •..diag type:float)
  #sym.arrow.r type:matrix
Create a square matrix with the diagonal set to the
 given values

==== dim<dim>
fn:dim( \
  •m type:matrix)
  #sym.arrow.r type:array
Returns the dimension of the given matrix as `(m, n)`

==== column<column>
fn:column( \
  •mat type:matrix, \
  •n type:int)
  #sym.arrow.r type:vector
Returns the n-th column of a matrix as a {{vector}}

==== round<round>
fn:round( \
  •mat type:matrix, \
  •precision: type:int)
  #sym.arrow.r type:matrix
Rounds each value in the matrix to a precision.

==== mul-mat<mul-mat>
fn:mul-mat( \
  •..matrices type:matrix)
  #sym.arrow.r type:matrix
Multiplies matrices on top of each other.

==== mul4x4-vec3<mul4x4-vec3>
fn:mul4x4-vec3( \
  •mat type:matrix, \
  •vec type:vector, \
  •w: type:float)
  #sym.arrow.r type:vector
Multiplies a $4 times 4$ matrix with a vector of size 3 or 4. The resulting is three dimensional

==== mul-vec<mul-vec>
fn:mul-vec( \
  •mat type:matrix, \
  •vec type:vector)
  #sym.arrow.r type:vector
Multiplies an $m times n$ matrix with an $m$th dimensional vector where $m <= 4$. Prefer the use 
of `mul4x4-vec3` when possible as it does not use loops.

==== is-identity<is-identity>
fn:is-identity( \
  •m type:matrix)
  #sym.arrow.r type:bool
Returns true if m is 1.

==== inverse<inverse>
fn:inverse( \
  •matrix type:matrix)
  #sym.arrow.r type:matrix
Calculates the inverse matrix of any size.

==== transform-translate<transform-translate>
fn:transform-translate( \
  •x type:float, \
  •y type:float, \
  •z type:float)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ translation matrix

==== transform-shear-x<transform-shear-x>
fn:transform-shear-x( \
  •factor type:float)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ x-shear matrix

==== transform-shear-z<transform-shear-z>
fn:transform-shear-z( \
  •factor type:float)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ z-shear matrix

==== transform-scale<transform-scale>
fn:transform-scale( \
  •f type:float type:array type:dictionary)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ scale matrix

==== transform-rotate-dir<transform-rotate-dir>
fn:transform-rotate-dir( \
  •dir type:vector, \
  •up type:vector)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ rotation xyz matrix for a direction and up vector

==== transform-rotate-x<transform-rotate-x>
fn:transform-rotate-x( \
  •angle type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ $x$ rotation matrix

==== transform-rotate-y<transform-rotate-y>
fn:transform-rotate-y( \
  •angle type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ $y$ rotation matrix

==== transform-rotate-z<transform-rotate-z>
fn:transform-rotate-z( \
  •angle type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ $z$ rotation matrix

==== transform-rotate-aer<transform-rotate-aer>
fn:transform-rotate-aer( \
  •azimuth type:angle, \
  •elevation type:angle, \ 
  •roll: type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ rotation matrix from azimuth/elevation/roll.
 Assumes the viewing convention where $z$ points up and $x$ points toward the viewer.

==== transform-rotate-xz<transform-rotate-xz>
fn:transform-rotate-xz( \
  •x type:angle, \
  •z type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ $x z$ rotation matrix

==== transform-rotate-ypr<transform-rotate-ypr>
fn:transform-rotate-ypr( \
  •a type:angle, \
  •b type:angle, \
  •c type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ rotation matrix - yaw-pitch-roll

==== transform-rotate-xyz<transform-rotate-xyz>
fn:transform-rotate-xyz( \
  •x type:angle, \
  •y type:angle, \
  •z type:angle)
  #sym.arrow.r type:matrix
Returns a $4 times 4$ rotation matrix - euler angles
 Calculates the product of the three rotation matrices
 $R = R_z(z) R_y(y) R_x(x)$

=== Coordinate

==== resolve<resolve>
fn:resolve( \
  •ctx type:context, \
  •..coordinates type:coordinate, \ 
  •update: type:bool)
  #sym.arrow.r type:array
Resolve a list of coordinates to absolute vectors. Returns an array of the new type:context 
then the resolved coordinate vectors.
 ```example
 line((0,0), (1,1), name: "l")
 get-ctx(ctx => {
   // Get the vector of coordinate "l.start" and "l.end"
   let (ctx, a, b) = cetz.coordinate.resolve(ctx, "l.start", "l.end")
   content("l.start", angle: -45deg, [#a], frame: "rect", stroke: none, fill: white)
   content("l.end",   angle: -45deg, [#b], frame: "rect", stroke: none, fill: white)
 })
 ```

=== Styles

==== resolve<resolve>
fn:resolve( \
  •dict type:style, \
  •root: type:none type:str type:array, \ 
  •merge: type:style, \
  •base: type:none type:style)
  #sym.arrow.r type:style
You can use this to combine the style in `ctx`, the style given by a user for a single element and an 
element's default style.
 `base` is first merged onto `dict` without overwriting existing values, and if `root` is given it is 
merged onto that key of `dict`. `merge` is then merged onto `dict` but does overwrite existing 
entries, if `root` is given it is merged onto that key of `dict`. Then entries in `dict` that are {{auto}} 
inherit values from their nearest ancestor and entries of type {{dictionary}} are merged with their 
closest ancestor.
 ```typ
 #let dict = (
   stroke: "black",
   fill: none,
   mark: (stroke: auto, fill: "blue"),
   line: (stroke: auto, mark: auto, fill: "red")
 )
 #cetz.styles.resolve(dict, merge: (mark: (stroke: "yellow")), root: "line")
 ```
 The following is a more detailed explanation of how the algorithm works to use as a reference if 
needed. It should be updated whenever changes are made.
 Remember that dictionaries are recursively merged, if an entry is any other type it is simply 
updated. (dict + dict = merged dict, value + dict = dict, dict + value = value)
 First if `base` is given, it will be merged without overwriting values onto `dict`. If `root` is given it 
will be merged onto that key of `dict`.
 Each level of `dict` is then processed with these steps. If `root` is given the level with that key will 
be the first, otherwise the whole of `dict` is processed.

+ Values on the corresponding level of `merge` are inserted into the level if the key does not exist on the level or if they are not both dictionaries. If they are both dictionaries their values will be inserted in the same stage at a lower level.

+ If an entry is `auto` or a dictionary, the tree is travelled back up until an entry with the same key is found. If the current entry is `auto` the value of the ancestor's entry is copied. Or if the current entry and ancestor entry is a dictionary, they are merged with the current entry overwriting any values in it's ancestors.

+ Each entry that is a dictionary is then resolved from step 1.
 ```example-vertical
 get-ctx(ctx => {
   // Get the current "mark" style
   content((0,0), [#cetz.styles.resolve(ctx.style, root: "circle")])
 })
 ```

==== merge<merge>
fn:merge( \
  •bottom , \
  •top )
Merge two style dictionaries by using cetz' style
 folding logic.
 - bottom (dictionary) Base style dictionary.
 - top (dictionary) New style dictionary to merge on top of `bottom`.

=== Process

==== element<element>
fn:element( \
  •ctx type:ctx, \
  •element-func type:function, \ 
  •compute-bounds: type:bool)
  #sym.arrow.r type:dictionary
Processes an element's function to get its drawables and bounds. Returns a {{dictionary}} with the 
key-values: `ctx` The modified context object, `bounds` The {{aabb}} of the element's drawables, 
`drawables` An {{array}} of the element's {{drawable}}s.

==== many<many>
fn:many( \
  •ctx type:ctx, \
  •body type:array, \
  •compute-bounds: type:bool)
  #sym.arrow.r type:dictionary
Runs the `element` function for a list of element functions and aggregates the results.

=== Drawable

==== apply-transform<apply-transform>
fn:apply-transform( \
  •transform type:matrix, \
  •drawables type:drawable) 
  #sym.arrow.r type:drawable
Applies a transform to drawables. If a single drawable is given it will be returned in a single element 
type:array.

==== apply-tags<apply-tags>
fn:apply-tags( \
  •drawables type:drawable type:array, \
  •..tags type:str) 
  #sym.arrow.r type:drawable or type:array
Adds `tags` to one or more drawables.

==== filter-tagged<filter-tagged>
fn:filter-tagged( \
  •drawables type:drawable type:array, \
  •..tags type:str) 
  #sym.arrow.r type:drawable or type:array
Filter out all drawables that have one of the given tags assigned.

==== path<path>
fn:path( \
  •fill: type:color type:none, \
  •stroke: type:stroke, \ 
  •fill-rule: type:str, \
  •tags: , \
  •path )
  #sym.arrow.r type:drawable
Creates a path drawable from path segements.

==== line-strip<line-strip>
fn:line-strip( \
  •points type:array, \
  •close: type:bool, \
  •fill: type:none type:fill, \
  •stroke: type:none type:stroke, \
  •fill-rule: type:str, \
  •tags: )
  #sym.arrow.r type:drawable
Construct a line-strip from a list of points

==== content<content>
fn:content( \
  •pos type:vector, \
  •width type:float, \
  •height type:float, \
  •border type:segment, \
  •body type:content)
  #sym.arrow.r type:drawable
Creates a content drawable.

==== ellipse<ellipse>
fn:ellipse( \
  •x type:float, \
  •y type:float, \
  •z type:float, \ 
  •rx type:float, \
  •ry type:float, \
  •fill: type:color type:none, \ 
  •stroke: type:stroke)
  #sym.arrow.r type:drawable
Creates a path drawable in the shape of an ellipse.

==== arc<arc>
fn:arc( \
  •x type:float, \
  •y type:float, \
  •z type:float, \ 
  •start type:angle, \
  •stop type:angle, \
  •rx type:float, \ 
  •ry type:float, \
  •mode: type:str, \
  •fill: type:color type:none, \ 
  •stroke: type:stroke)
  #sym.arrow.r type:drawable
Creates a path drawable in the shape of an arc.

=== Anchor

==== shape-border<shape-border>
fn:shape-border( \
  •center type:vector, \
  •x-dist type:number, \
  •y
dist type:number, \
  •drawables type:drawables, \
  •angle type:angle) 
  #sym.arrow.r type:none or type:vector
Calculates a border anchor at the given angle by testing for an intersection between a line and the 
given drawables. Returns `none` if no intersection is found for better error reporting.

==== setup<setup>
fn:setup( \
  •callback type:function type:auto, \
  •anchor-names type:array, \ 
  •default: type:str type:none, \
  •transform: type:matrix type:none, \ 
  •name: type:str type:none, \
  •offset-anchor: type:str type:none, \ 
  •border-anchors: type:bool, \
  •path-anchors: type:bool, \
  •radii: type:none type:array, \
  •path: type:none type:drawable, \
  •nested anchors: , \
  •path-anchor-callback: type:none type:function, \
  •border-anchor-callback: type:none type:function, \
  •/* (center, anchor) -> vector */ )
  #sym.arrow.r type:array
Setup an anchor calculation and handling function for an element. Unifies anchor error checking 
and calculation of the offset transform.
 A tuple of a transformation matrix and function will be returned.
 The transform is calculated by translating the given transform by the distance between the position 
of `offset-anchor` and `default`. It can then be used to correctly transform an element's drawables. If 
either are none the calculation won't happen but the transform will still be returned.
 The function can be used to get the transformed anchors of an element by passing it a string. An 
empty array can be passed to get the list of valid anchors.

=== Mark

==== check-mark<check-mark>
fn:check-mark( \
  •style type:style)
  #sym.arrow.r type:bool
Checks if a mark should be drawn according to the current style.

==== process-style<process-style>
fn:process-style( \
  •ctx type:context, \
  •style type:style, \
  •root type:str, \
  •path-length type:float)
Processes the mark styling.
 TODO: remember what is actually going on here.

==== place-mark-on-path<place-mark-on-path>
fn:place-mark-on-path( \
  •ctx type:context, \
  •styles type:style, \ 
  •segments type:drawable, \
  •is-end: type:bool)
  #sym.arrow.r type:dictionary
Places a mark on the given path. Returns a {{dictionary}} with the following keys:
 --

==== place-marks-along-path<place-marks-along-path>
fn:place-marks-along-path( \
  •ctx type:context, \
  •style type:style, \ 
  •transform type:matrix, \
  •path type:drawable, \
  •add-path: type:bool)
  #sym.arrow.r type:array
Places marks along a path. Returns them as an {{array}} of {{drawable}}.

=== Bezier

==== quadratic-point<quadratic-point>
fn:quadratic-point( \
  •a type:vector, \
  •b type:vector, \
  •c type:vector, \
  •t type:float)
  #sym.arrow.r type:vector
Get the point on quadratic bezier at position `t`.

==== quadratic-derivative<quadratic-derivative>
fn:quadratic-derivative( \
  •a type:vector, \
  •b type:vector, \
  •c type:vector, \
  •t type:float)
  #sym.arrow.r type:vector
Get the derivative (dx/dt) of a quadratic bezier at position `t`.

==== cubic-point<cubic-point>
fn:cubic-point( \
  •a type:vector, \
  •b type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •t type:float)
  #sym.arrow.r type:vector
Get the point on a cubic bezier curve at position `t`.

==== cubic-derivative<cubic-derivative>
fn:cubic-derivative( \
  •a type:vector, \
  •b type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •t type:float)
  #sym.arrow.r type:vector
Get the derivative (dx/dt) of a cubic bezier at position `t`.

==== to-abc<to-abc>
fn:to-abc( \
  •s type:vector, \
  •e type:vector, \
  •B type:vector, \ 
  •t type:float, \
  •deg: type:int)
  #sym.arrow.r type:array
Get a bezier curve's ABC coordinates. Returns them as a respective type:array of 
type:vectors.
 ```
        /A\  <-- Control point of 
       / | \     quadratic bezier
      /  |  \
     /_.-B-._\  <-- Point on curve
    ,'   |   ',
   /     |     \       Point on line 
  s------C------e  <-- between s and e
 ```

==== quadratic-through-3points<quadratic-through-3points>
fn:quadratic-through-3points( \
  •s type:vector, \
  •B type:vector, \
  •e type:vector)
  #sym.arrow.r type:bezier
Compute the control points for a quadratic bezier through 3 points.

==== quadratic-to-cubic<quadratic-to-cubic>
fn:quadratic-to-cubic( \
  •s type:vector, \
  •e type:vector, \
  •c type:vector)
  #sym.arrow.r type:bezier
Convert a quadratic bezier to a cubic bezier.

==== cubic-through-3points<cubic-through-3points>
fn:cubic-through-3points( \
  •s type:vector, \
  •B type:vector, \
  •e type:vector)
  #sym.arrow.r type:bezier
Compute the control points for a cubic bezier through 3 points.

==== split<split>
fn:split( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \ 
  •c2 type:vector, \
  •t type:float)
  #sym.arrow.r type:array
Split a cubic bezier into two cubic beziers at the point `t`. Returns an type:array of two 
type:bezier. The first holds the original curve start `s`, and the second holds the original 
curve end `e`.

==== cubic-arclen<cubic-arclen>
fn:cubic-arclen( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •samples: )
  #sym.arrow.r type:float
Get the approximate cubic curve length

==== cubic-shorten-linear<cubic-shorten-linear>
fn:cubic-shorten-linear( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •d type:float)
  #sym.arrow.r type:bezier
Shorten the curve by offsetting s and c1 or e and c2 by distance d. If d is positive the curve gets 
shortened by moving s and c1 closer to e, if d is negative, e and c2 get moved closer to s.

==== cubic-t-for-distance<cubic-t-for-distance>
fn:cubic-t-for-distance( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •d type:float, \
  •samples: ) 
  #sym.arrow.r type:float
Approximate bezier interval `t` for a given distance `d`. If `d` is positive, the functions starts from 
the curve's start `s`, if `d` is negative, it starts form the curve's end `e`.

==== cubic-shorten<cubic-shorten>
fn:cubic-shorten( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •d type:float, \
  •samples: type:int)
  #sym.arrow.r type:bezier
Shorten curve by distance `d`. This keeps the curvature of the curve by finding new values along the 
original curve. If `d` is positive the curve gets shortened by moving `s` closer to `e`, if `d` is 
negative, `e` is moved closer to `s`. The points `s` and `e` are moved along the curve, keeping the 
curve's curvature the same (the control points get recalculated).

==== cubic-extrema<cubic-extrema>
fn:cubic-extrema( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector)
  #sym.arrow.r type:array
Find cubic curve extrema by calculating the roots of the curve's first derivative. Returns an 
type:array of type:vector ordered by distance along the curve from the start to 
its end.

==== cubic-aabb<cubic-aabb>
fn:cubic-aabb( \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector)
  #sym.arrow.r type:array
Returns axis aligned bounding box coordinates `(bottom-left, top-right)` for a cubic bezier curve.

==== catmull-to-cubic<catmull-to-cubic>
fn:catmull-to-cubic( \
  •points type:array, \
  •k type:float, \
  •close: type:bool)
  #sym.arrow.r type:array
Returns an array of cubic type:bezier for a catmull curve through an array of points.

==== line-cubic-intersections<line-cubic-intersections>
fn:line-cubic-intersections( \
  •la type:vector, \
  •lb type:vector, \ 
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector, \
  •ray: type:bool, \
  •eps: )
  #sym.arrow.r type:array
Calculate the intersection points between a 2D cubic-bezier and a straight line. Returns an array of 
type:vector

=== AABB

==== aabb<aabb>
fn:aabb( \
  •pts type:array, \
  •init: type:aabb)
  #sym.arrow.r type:aabb
Compute an axis aligned bounding box (aabb) for a list of type:vectors.

==== mid<mid>
fn:mid( \
  •bounds type:aabb)
  #sym.arrow.r type:vector
Get the mid-point of an AABB as vector.

==== corner-points<corner-points>
fn:corner-points( \
  •bounds type:aabb, \
  •front: )
  #sym.arrow.r type:array
Get four corner points of the AABB as vectors.

==== size<size>
fn:size( \
  •bounds type:aabb)
  #sym.arrow.r type:vector
Get the size of an aabb as vector. This is a vector from the aabb's low to high.

==== padded<padded>
fn:padded( \
  •bounds type:aabb, \
  •padding type:none type:dictionary) 
  #sym.arrow.r type:aabb
Pad AABB with padding from dictionary with keys top, left, right and bottom.

=== Hobby

==== hobby-to-cubic-open<hobby-to-cubic-open>
fn:hobby-to-cubic-open( \
  •points type:array, \
  •ta: type:auto type:array, \ 
  •tb: type:auto type:array, \
  •rho: type:auto type:function, \ 
  •omega: type:auto type:array)
  #sym.arrow.r type:array
Calculates a bezier spline for an open Hobby curve through a list of points. Returns an {{array}} of 
{{bezier}}s

==== hobby-to-cubic-closed<hobby-to-cubic-closed>
fn:hobby-to-cubic-closed( \
  •points type:array, \
  •ta: type:auto type:array, \
  •tb: type:auto type:array, \
  •rho: type:auto type:array)
  #sym.arrow.r type:array
Calculates a bezier spline for a closed Hobby curve through a list of points. Returns an {{array}} of {{bezier}}s.

==== hobby-to-cubic<hobby-to-cubic>
fn:hobby-to-cubic( \
  •points type:array, \
  •ta: type:auto type:array, \ 
  •tb: type:auto type:array, \
  •rho: type:auto type:array, \
  •omega: type:auto type:array, \
  •close: type:bool)
  #sym.arrow.r type:array
Calculates a bezier spline for a Hobby curve through a list of points. Returns an {{array}} of {{bezier}}s.

=== Intersection

==== line-line<line-line>
fn:line-line( \
  •p1 type:vector, \
  •p2 type:vector, \
  •p3 type:vector, \
  •p4 type:vector, \
  •ray: type:bool, \
  •eps: type:float) 
  #sym.arrow.r type:vector or type:none
Checks for a line-line intersection between the given points and returns
 its position, otherwise `none`.

==== line-cubic<line-cubic>
fn:line-cubic( \
  •la type:vector, \
  •lb type:vector, \
  •s type:vector, \
  •e type:vector, \
  •c1 type:vector, \
  •c2 type:vector) 
  #sym.arrow.r type:array
Finds the intersections of a line and cubic bezier.

==== line-path<line-path>
fn:line-path( \
  •la type:vector, \
  •lb type:vector, \
  •path type:drawable)
  #sym.arrow.r type:array
Finds the intersections of a line and path in 2D. The path should be given as a {{drawable}} of type 
`path`.

==== path-path<path-path>
fn:path-path( \
  •a type:path, \
  •b type:path, \
  •samples: type:int) 
  #sym.arrow.r type:array
Finds the intersections between two path {{drawable}}s in 2D.

=== Path Util

==== make-subpath<make-subpath>
fn:make-subpath( \
  •origin type:vector, \
  •segments type:array, \ 
  •closed: type:bool)
  #sym.arrow.r type:subpath
Create a new subpath. A path is an array of subpaths.

==== first-subpath-closed<first-subpath-closed>
fn:first-subpath-closed( \
  •path )
  #sym.arrow.r type:boolean
Get if the first subpath is closed

==== first-subpath-start<first-subpath-start>
fn:first-subpath-start( \
  •path )
  #sym.arrow.r type:vector
Get the start position of the first path

==== subpath-start<subpath-start>
fn:subpath-start( \
  •subpath )
  #sym.arrow.r type:vector
Get the start point of a subpath

==== subpath-end<subpath-end>
fn:subpath-end( \
  •subpath , \
  •ignore-close-flag: )
  #sym.arrow.r type:vector
Get the end point of a subpath

==== last-subpath-end<last-subpath-end>
fn:last-subpath-end( \
  •path )
  #sym.arrow.r type:vector
Get the end position of the last path

==== same-z-plane<same-z-plane>
fn:same-z-plane( \
  •path type:path, \
  •eps: type:float)
  #sym.arrow.r type:array
Tests whether every vertex in `path` lies on the same z-plane, returning
 `(z, same-z)` where `z` is the z-coordinate of the first vertex and `same-z` is
 `true` iff every other vertex is within `tol` of that z-coordinate.

==== bounds<bounds>
fn:bounds( \
  •path type:array, \
  •transform: type:none type:matrix) 
  #sym.arrow.r type:array
Calculates the bounding points for a list of path segments

==== segment-lengths<segment-lengths>
fn:segment-lengths( \
  •path type:path, \
  •samples: type:auto type:int) 
  #sym.arrow.r type:array
Returns an array of arrays with the lengths of all path segments.
 One sub-array for each subpath and its segments.

==== length<length>
fn:length( \
  •segments type:path, \
  •samples: type:auto type:int) 
  #sym.arrow.r type:float
Returns the sum of all segment lengths of a path.

==== point-at<point-at>
fn:point-at( \
  •path type:path, \
  •distance type:ratio type:number, \ 
  •reverse: type:bool, \
  •samples: , \
  •ignore-subpaths: type:bool) 
  #sym.arrow.r type:none or type:dictionary
Get information about a point at a given distance on a path.

The type:dictionary returned with the following keys:
   - *point* (type:vector) The point on the path
   - *previous-point* (type:vector) Point previous to point
   - *direction* (type:vector) Normalized direction vector
   - *subpath-index* (type:int) Index of the subpath
   - *segment-index* (type:int) Index of the segment

None is returned, if the path is empty/of length zero.

==== shorten-to<shorten-to>
fn:shorten-to( \
  •path type:Path, \
  •distance type:number type:ratio type:array, \
  •reverse: type:boolean, \
  •mode: type:'CURVED' type:'LINEAR', \
  •samples: type:auto type:int, \
  •snap-to: type:none type:array)
Shorten a path on one or both sides

==== normalize<normalize>
fn:normalize( \
  •path type:path)
  #sym.arrow.r type:path
Normalize a path:
   - Add missing closing segments
   - Remove zero-length line segments

=== Util

==== float-epsilon<float-epsilon>
fn:float-epsilon()
Constant to be used as float rounding error

==== float-eq<float-eq>
fn:float-eq( \
  •a type:float, \
  •b type:float, \
  •epsilon: type:float) 
  #sym.arrow.r type:bool
Compare two floating point numbers

==== apply-transform<apply-transform>
fn:apply-transform( \
  •transform type:matrix type:function, \
  •..vecs type:vector)
  #sym.arrow.r type:vector or type:array
Multiplies vectors by a transformation matrix. If multiple vectors are given they are returned as an 
array, if only one vector is given only one will be returned, if a dictionary is given they will be 
returned in the dictionary with the same keys.

==== revert-transform<revert-transform>
fn:revert-transform( \
  •transform type:matrix, \
  •..vecs )
  #sym.arrow.r type:vector
Reverts the transform of the given vector

==== line-normal<line-normal>
fn:line-normal( \
  •a type:vector, \
  •b type:vector)
  #sym.arrow.r type:vector
Get orthogonal vector to line

==== calculate-circle-center-3pt<calculate-circle-center-3pt>
fn:calculate-circle-center-3pt( \
  •a type:vector, \
  •b type:vector, \ 
  •c type:vector)
  #sym.arrow.r type:vector
Calculates the center of a circle from 3 points. The z coordinate is taken from point a.

==== resolve-number<resolve-number>
fn:resolve-number( \
  •ctx type:context, \
  •num type:number)
  #sym.arrow.r type:float
Converts a length to "canvas units"

==== map-dict<map-dict>
fn:map-dict( \
  •d , \
  •fn )
  #sym.arrow.r type:dictionary
Call function `fn` for each key-value pair of `d`
 and return the transformed dictionary.
 - d (dictionary) Input dictionary
 - fn (function) Transformation function

==== resolve-radius<resolve-radius>
fn:resolve-radius( \
  •radius type:number type:array)
  #sym.arrow.r type:array
Ensures that a radius has an `x` and `y` component.

==== min<min>
fn:min( \
  •..a )
  #sym.arrow.r type:float
Finds the minimum of a set of values while ignoring `none` values.

==== max<max>
fn:max( \
  •..a type:float type:none)
  #sym.arrow.r type:float
Finds the maximum of a set of values while ignoring `none` values.

==== merge-dictionary<merge-dictionary>
fn:merge-dictionary( \
  •a type:dictionary, \
  •b type:dictionary, \ 
  •overwrite: type:bool)
  #sym.arrow.r type:dictionary
Merges dictionary `b` onto dictionary `a`. If a key does not exist in `a` but does in `b`, it is inserted 
into `a` with `b`'s value. If a key does exist in `a` and `b`, the value in `b` is only inserted into `a` if 
the `overwrite` argument is `true`. If a key does exist both in `a` and `b` and both values are of type 
{{dictionary}} they will be recursively merged with this same function.

==== measure<measure>
fn:measure( \
  •ctx type:context, \
  •cnt type:content)
  #sym.arrow.r type:vector
Measures the size of some {{content}} in canvas coordinates.

==== as-padding-dict<as-padding-dict>
fn:as-padding-dict( \
  •padding type:none type:number type:array type:dictionary) 
  #sym.arrow.r type:dictionary
Get a padding/margin dictionary with keys `(top, left, bottom, right)` from a padding value.
 Type of `padding`:
 / `none`: All sides padded by 0
 / `number`: All sides are padded by the same value
 / `array`: CSS like padding: `(y, x)`, `(top, x, bottom)` or `(top, right, bottom, left)`
 / `dictionary`: Converts a Typst padding dictionary (top, left, bottom, right, x, y, rest) to a dictionary containing top, left, bottom and right.

==== as-corner-radius-dict<as-corner-radius-dict>
fn:as-corner-radius-dict( \
  •ctx type:context, \
  •radii type:none type:number type:dictionary, \
  •size type:none type:array)
  #sym.arrow.r type:dictionary
Creates a corner-radius dictionary with keys `north-east`, `north-west`, `south-east` and `south-west` with values of a two element {{array}} of the radius in the `x` and `y` direction. Returns none if all radii are zero or none.

The radius specification (radii). A {{number}} will cause all corners to have the same radius. An {{array}} with two items will cause all corners to have the same rx and ry radius. A {{dictionary}} can be given where the key specifies the corner and the value specifies the radius. The value can be either {{number}} for a circle radius or {{array}} for an x and y radius. The keys `north`, `south`, `east` and `west` targets both corners in that cardinal direction e.g. `south` sets the south west and south east corners. The keys `north-east`, `north-west`, `south-east` and `south-west` targets the corresponding corner. The key `rest` targets all other corners that have not been target by other keys.

==== sort-points-by-distance<sort-points-by-distance>
fn:sort-points-by-distance( \
  •base type:vector, \
  •pts type:array) 
  #sym.arrow.r type:array
Sorts an array of vectors by distance to a common position.

==== resolve-stroke<resolve-stroke>
fn:resolve-stroke( \
  •stroke Type:none Type:stroke)
  #sym.arrow.r Type:dictionary
Resolves a stroke into a usable dictionary with all fields that are missing or auto set to their Typst defaults.

==== assert-body<assert-body>
fn:assert-body( \
  •body )
Asserts whether a "body" has the correct type.
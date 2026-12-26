#!/usr/bin/env -S bash
// ; pandoc --wrap=none -ttypst -rhtml https://typst.app/docs/reference/foundations/ >> $0; exit
#import "@local/jeango-book:0.1.0"
#import jeango-book: tblue, tolive, tyellow, TIP, WARN, example, example2p
#import jeango-book: hsl-box, hue-box, sat-box, val-box, hsl-stripe
#import jeango-book: state-miss, state-pass, state-fail
#let t = jeango-book // then use #t.tolive[some text]
// #jeango-book // Top-level settings
#let jeango = link("https://space.bilibili.com/202364884")[Jeango]
#let config = (title: [Typst Step by Step for Publisher (#jeango)], author: "Jeango")
#set page(..jeango-book.paging(title: config.title),)

#show heading: jeango-book.heading-block
#show raw.where(block: true): jeango-book.rawblock

#set heading(numbering: "1.")
#set page(paper: "a5", margin: ( top: 3cm, bottom: 2cm, x: 1.5cm, ))
#set text(font: "Simsun", size: 0.875em)
#set text(font: "Libertinus Serif") // or Linux Libertine
#set par(first-line-indent: 0em, 
          leading: 0.835em, // Line height
          spacing: 1.57em,  // paragraph spacing
)
// #show link: underline
#show link: set text(fill: blue, weight: 700)
#show quote: set pad(x: 2em)
#show raw: set text(font: "Consolas")

#let lb = linebreak()

////////////////////////////////////////////////////////////////////////////////
#rect(width: 100%, inset: 16pt, fill: rgb("#e1f0dd"))[
  #align(center)[#text(size: 2em)[
    给出版者的渐进式 Typst 教程 \ 
    Typst Step by Step for Publisher]]
  ]

// TOC generation
#outline(depth: 2, target: heading)
#pagebreak(weak: true)


#hide()[
= Typst Step by Step for Publisher
]

////////////////////////////////////////////////////////////////////////////////
// reset page counter and switch page numbering format
#set page(numbering:"1",)
#counter(page).update(1)

== Getting Started <started>

#let Tinymist = link("https://github.com/Myriad-Dreamin/tinymist")[Tinymist Typst]
#let VSCode   = link("https://code.visualstudio.com/")[Visual Studio Code]

现在打开电脑联网就可以免安装使用 Typst 在线版应用，支持多文件的文档工程，登录 web app 即可使用高级功能，建议使用 #VSCode + #Tinymist 扩展开始编写你的出版物。

#import "@preview/tiaoma:0.3.0"
#let let-go(url, body) = {
  tiaoma.qrcode(url, width: 5em)
  show strong: link.with(url)
  body
}

#rect(fill: aqua, inset: 12pt, columns(3, gutter: 2em, align(center, text(size: 9pt, [
  #let-go("https://typst.app/play")[随时使用免费在线版本的 *web app*。]
  #colbreak()
  #let-go("https://typst.app/signup")[通过 *sign up* 使用其它付费的高级功能。]
  #colbreak()
  #let-go("https://typst.app/open-source/#download")[Rust 语言开发，*下载*即可本地离线使用。]
]))))

付费订阅用户将升级到 Web App 专业版（Typst Pro）并获得除了基本排版功能外的多项增值服务：

+ Present and draw on slides
+ Link your projects with a GitHub or GitLab repository
+ Sync literature with Zotero and Mendeley
+ Create private packages and templates
+ Review projects with comments
+ Organize your projects within folders
+ 2GB storage and up to 1,000 files

#let iReleases = link("https://github.com/typst/typst/releases/")[Releases]
#let iRepology = link("https://repology.org/project/typst/versions")[Repology]
#let iRust = link("https://rustup.rs/")[Rust]
#let iSnap = link("https://snapcraft.io/typst")[Snap]

本地安装 Typst's CLI 有多种方式，可以直接从 Github #iReleases 页面上下载预先编译的二进制可执行文件，也可以通过 #iRust 编译器，直接编译源代码来生成 typst 可执行程序：

```sh
# the latest released Typst version with
cargo install --locked typst-cli`

#a development version with
cargo install --git https://github.com/typst/typst --locked typst-cli
```

一旦安装好 typst 命令，后续就可以通过 `typst update` 命令来更新它。如果喜欢使用软件安装管理工具方式安装，那么还可以在 Linxu 系统上使用 #iRepology 或者 #iSnap，Windows 系统上使用 `winget` 命令。

```sh
#Linux
sudo snap install typst

# macOS
brew install typst

# Windows
winget install --id Typst.Typst

# Nix users can build and run the Typst flake with
nix-shell -p typst
nix run github:typst/typst-flake -- --version

# Docker users can run a prebuilt image with
docker run ghcr.io/typst/typst:latest --help
```

#TIP([
  Nix 是一个纯粹的函数式包管理器，它用一种独特的方法来管理软件，旨在解决传统软件包管理工具（如 apt、yum）长期以来面临的一些根本性问题。#link("https://github.com/typst/typst-flake")[Typst flake] 是官方和社区为 Nix 生态中制作的构建与开发环境自动化配方，以便捷地获取、构建和运行 Typst。
])


Typst CLI 命令基本用法参考：

```sh
# Creates `file.pdf` in working directory.
typst compile file.typ

# Creates a PDF file at the desired path.
typst compile path/to/source.typ path/to/output.pdf

# Watches source files and automatically recompile incrementally on changes
typst watch file.typ

# Adds additional directories to search for fonts.
typst compile --font-path path/to/fonts file.typ

# Lists all of the discovered fonts in the system and the given directory.
typst fonts --font-path path/to/fonts

# Or via environment variable (Linux syntax).
TYPST_FONT_PATHS=path/to/fonts typst fonts

typst info  2>&1 | grep Package
Packages
  Package path       C:\Users\Name\AppData\Roaming\typst\packages
  Package cache path C:\Users\Name\AppData\Local\typst\packages
```

#let AutogenPDF = link("https://typst.app/blog/2025/automated-generation")[Automated PDF Generation with Typst]

Typst 提供的 Data Loading 标准库为用户提供了一个读取外部数据文件的能力，另外提供了一个 read 方法用来读取文件的字节数据（脚本中无外写能力）。Typst 可能处于安全性考虑，只提供了读入的函数，不提供写出的函数，而且也只支持 "utf8"	 字符集编码。另外，typst 命令行也提供了数据传入支持，Martin Haug 写的这篇博文 #AutogenPDF 介绍了这种访问外部数据的能在自动生成 PDF 文档方面的应用。

假设有一份名为 mike.json 的 JSON 数据文件，以下将使用 shell 命令将其传递给 Typst 模板中供使用，调用 typst 命令时使用 --input 标志来传递数据输入（可多次使用）。然后在模板脚本中使用 sys.inputs 来接收、使用这些从命令行传递进来的数据。请注意，CLI 输入的是以字符串形式提供的数据。如果模板中需要数值，就需要使用 calc 数学函数库或者数值类型来转换、解析它们（int、float、JSON）。

```bash
typst compile --input customer="$(cat mike.json)" main.typ
typst compile --input msg=Hi --input val=100 typst.typ
# sys.inputs => (msg: "Hi", val: "100")
```

Typst 还为 sehll 环境提供了自动补全脚本，用于为 typst 命令行工具提供命令、选项和参数的智能补全功能。比如以下可以生成 bash 的自动完成脚本，保存到 bash 脚本文件，需要使用自动完成功能就加载它。这个 Typst CLI 工具生成的 bash 脚本包含的补全函数 \_typst()，会在用户通过终端中输入 typst 及其子命令时，按 Tab 键会自动弹出可用的命令、选项或参数建议。输入 typst 命令后空一个再连按 Tab，然后 bash 自动完成脚本会判断当前输入串来提供备选项。实验性功能，可能需要使用不同的构建版本或通过 --features 标志启用（例如 typst compile --features html ...）。Typst CLI 更多用法请参考帮助命令，比如 `typst help watch` 获取关于脚本监视功能的使用文档。

```bash
# Generates shell completion scripts
typst completions bash > completions.sh
source completions.sh
typst[TAB][TAB]
-h   --color  --help     compile  watch   init    eval    update       info
-V   --cert   --version  c        w       query   fonts   completions  help
```

以下提供 bash 脚本共参考，利用 typst / sed / printf / vim 等命令分别查询当前系统的字体，生成字体名称及表格，让后可以将内容保存或粘贴到 Typst 文档中预览字体的效果：

```sh
fonts=$(typst fonts | sed -n 's/.*/[#text(font:"\0")[\0]],/p')
printf "
#grid(columns: 6, inset: (4pt), $fonts)
" | vim -
```


#WARN[版权风险提示：《著作权法》相关规定，使用字体需要获得字体所属方授权，以“微软雅黑”字体为例，如何在正版 Office 软件中使用，符合相关方公司制定的版权细则，但是当查看出版物的载体为不是微软 Office 软件时（包括纸质印刷品、电子书或电子阅读器），这就是涉及字体侵权，属于商业竞争条款。在商业项目使用商业字体，PDF、印刷物、图片等形式，都需要获得产权方公司的字体版权授权，否则商业活动中就已经涉及到字体侵权。相同的情形还包括在正版 Windows 操作系统中是“微软雅黑”是合法的，一旦你以设计作品的形式将其输出（如 PDF、印刷品），这就变成了分发行为，超出了个人使用的授权范围，因此需要额外的商用授权。版权风险的本质不在于“使用”这个动作本身，而在于分发这个行为损害版权方的商业利益。豁免情况：《著作权法》规定，出于个人学习研究的非商业行为，可以免责。选择#link("https://github.com/adobe-fonts/source-han-sans/releases")[开源的字体]总是一个好习惯，#link("https://drxie.github.io/OSFCC/")[中文开源字体集 Open Source Fonts Collection for Chinese]。]

#TIP[对于你正在进行的 Typst 出版相关工作来说，使用 Typst 自带的 Libertinus 可以免费商用的字体，你完全不必担心上面提到的版权风险。多个来源都明确证实，Libertinus 采用 SIL Open Font License (OFL) 1.1 版进行授权。Libertinus 字体家族是 Linux Libertine 字体的一个分支（Fork），它源于 2012 年。这个项目的核心目标之一，就是创建一个可以免费使用的、高质量的、Times New Roman 等商业字体的开源替代品。

+ Libertinus 是一个完整的字体家族，包含多个成员：
  - Libertinus Serif：衬线字体，有多种字重和意大利斜体，适合正文排版，是默认正文字体。
  - Libertinus Sans：无衬线字体，风格现代。
  - Libertinus Mono：等宽字体，适合代码排版。
  - Libertinus Math：OpenType 数学字体，专门为在 LuaTeX、XeTeX 等现代 TeX 引擎中排版数学公式而设计。
+ New Computer Modern：经典的计算机现代字体
+ New Computer Modern Math：配套的数学字体
+ DejaVu Sans Mono：等宽字体，适合代码排版
]

== About Typst <about_typst>

#let pmlf = link("https://laurmaedje.github.io/programmable-markup-language-fortypesetting.pdf")[Programmable Markup Language Fortypesetting]
#let ftic = link("https://github.com/qiuchuy/compiler-papers/")[Fast Typesetting with Incremental Compilation]
#let mhablog = link("https://mha.ug/post/get-my-other-thesis/")[Martin Haug's Blog]

Typst 这个开源作品的诞生的故事发生在 Laurenz 从写作其硕士论文到成立商业公司的过程中。GitHub Sponsors 页面列出的核心团队信息显示，Typst GmbH 核心团队有两人：

+ Laurenz Mädje (laurmaedje) —— 语言架构师，编译器开发、社区管理；
+ Martin Haug (reknih) —— 系统构建者，Web 应用、PDF、业务增长；

Laurenz Mädje 是 Typst GmbH 的联合创始人兼 CTO，也是对 Typst 是什么样的一门语言负责任的人。他于 2022 年 9 月在柏林理工大学提交硕士论文 #pmlf 事关一种用于排版的可编程标记语言。本质上就是 Typst 作品的设计文档。该论文阐述了核心论点：TeX 的宏系统不可预测，错误信息晦涩难懂，且整个系统难以实现自动化。他提出的替代方案是一种用纯函数代替宏、支持可组合样式和结构内省的语言，这就是 Typst 排版语言崛起的动力。

Martin Haug 是 Typst GmbH 的联合创始人兼 CEO，他于 2022 年 6 月发布的硕士论文 #ftic 事关增量编译的快速排版，论文本体依然使用 LaTeX 编写，探讨了 Typst 命题的另一半：不仅关乎语言是什么样子，更关乎如何让它快起来。Laurenz 设计了语言，而 Martin 设计了让 100 毫秒内的重新编译成为可能的编译管线。Martin 专攻全栈 Web 开发和 Rust，并撰写了四篇计算机科学论文。他在 Typst GmbH 的重心是 Web 应用、PDF 输出和业务增长。GitHub 上的用户名是 reknih，他是重要设计提案的共同作者，例如 PDF 中的自定义 XMP 元数据功能，该问题由他与 Laurenz 共同设计，Martin 发布了更新草案。Martin 还在两年及未来的博客文章（#mhablog）中明确了 Typst 的商业化发展轨迹，描述了公司如何从两位创始人成长为跨越三个国家的五人团队，以及 Typst 如何从学术工具演变为部署在 UBS 等财富 500 强公司和 IABG 等航空航天企业中的产品。

Typst World 是编译器的核心抽象，定义了编译器与外部环境交互的接口。它是编译器访问外部资源（源文件、字体、配置等）的唯一入口。根据 architecture.md 文档描述，World 抽象解决了以下问题：

+ 环境解耦：Typst 需要在不同环境运行（CLI、Web、IDE、测试），每个环境的资源访问方式不同。
+ 增量编译优化：World 实现者知道资源何时变化，可以智能缓存。
+ 可测试性：测试环境可以提供虚拟的文件系统和固定的时间。

World 的主要实现（子类）包括：SystemWorld 作为 CLI 命令行工具的主要实现，访问真实文件系统；DocWorld 作为文档生成实现，用于编译 Typst 官方文档，扩展了标准库功能；TestWorld 作为集成测试实现，为测试环境提供虚拟文件系统；ExampleWorld 作为文档示例实现，文档中的代码示例使用，不支持导入；IdeWorld  作为而 IDE 扩展实现，以运行于 VS Code 这样的开源编辑器中。IDE 功能扩展了 World trait，添加了 packages() 和 files() 方法用于代码自动完成或智能提示。

#TIP(size: 9pt)[
#link("https://deepwiki.com/typst/typst")[DeepWiki] 是由 Cognition AI 团队推出的一款 AI 驱动的代码库智能理解工具，旨在将 GitHub 上的公共代码仓库瞬间转化为结构清晰、可交互的“维基百科”式文档。当然也包括 Typst 底层代码的架构分析。Cognition AI 还开发了 Devin 这款能够自主规划、编写、运行和测试代码的 AI 软件工程师，它标志着 AI 在软件开发中的角色从“副驾驶”向“能够独立完成任务的队友”迈进了重要一步。

DeepWiki 能也相当是一位随时待命的准资深工程师，它至少能帮你自动生成结构化文档：分析代码、README 和配置文件，自动生成项目概览、架构图、核心模块说明、依赖关系图等。作为 AI 问答助手，你可以用自然语言提问，回答内容基于 RAG（检索增强生成）技术，结合代码上下文给出精准解答。为源代码阅读者进行深度研究提供辅助：面向高阶用户，它能执行代码审计、技术债务分析、跨仓库对比等复杂任务。目前，DeepWiki 已索引超过 3 万个仓库，处理了超过 40 亿行代码，这些数据都免费向公众开放。
]

根据新闻出版事业单位的岗位设置管理规定，出版单位的人员统一分为三类：

1. 管理岗位：担负领导职责或管理任务，如社长、总编辑、主编、编辑室主任等。
2. 专业技术岗位：从事专业技术工作，是出版单位的主体，一般不低于单位岗位总量的70%，其中编辑（记者、翻译、技术编辑、校对）为主体。
3. 工勤技能岗位：承担技能操作、维护和后勤保障，如印刷、发行环节的实操人员。

随着数字化与新兴市场化延伸出来多种岗位，根据行业招聘趋势显示，传统“编印发”岗位需求趋于稳定或收窄，而数字化媒体岗位需求在增加：数字出版类有数字出版产品经理、数字审读编辑、电子出版操作员；内容运营与营销类有新媒体渠道运营、短视频拍摄制作、内容运营；知识产权（IP）与文创类有文创产品设计师、版权开发；技术应用类有 AI 产品经理，以及要求具备 AI 应用能力的编辑岗位。

职业层面，掌握 Typst 这种数字排版技术也直接对应市场上已经存在的职位需求，尤其是在需要大规模、高质量文档生成的领域。比如*文档自动化工程师*：岗位要求明确包括设计可复用的 Typst 模板、开发自定义函数和宏、将 Typst CLI 集成到 CI/CD 流水线、用 JSON/CSV 等数据驱动文档生成。高复杂度排版场景需要定制服务，这些项目专门寻找 Typst 专家来处理传统排版工具难以应对的复杂需求，比如希伯来语书籍的双流脚注（源注释和评注注释分栏、跨页溢出处理），这需要深度运用 show 规则、layout、measure、state 等高级机制。

数字化排版技术是目前招聘市场上最直接、需求量最明确的对应岗位。多家 IT 服务与咨询公司（如 Tech Mahindra、DoublU、xTag Services）都在招聘这个职位，经验要求通常在 5 到 12 年。核心工作包括用 Typst 设计和维护可复用的文档模板（报告、发票、合同、技术文档），并通过 JSON、CSV、XML 或数据库驱动，自动生成 PDF。本质上是用代码替代手工排版，把文档生产变成一条可维护的流水线。技能要求除了 Typst 本身的标记和脚本能力（Show/Set 规则、上下文管理、布局函数），通常还要求掌握至少一门后端语言（Python、TypeScript、Java 或 Rust），并熟悉 REST API、CI/CD、Git 等软件工程实践。Typst 在这里是“文档领域的编程语言”，而不是一个孤立的排版工具。

#let WeasyPrint = link("https://weasyprint.org/")[WeasyPrint]
#let Scribus = link("https://www.scribus.net/")[Scribus]

更底层还有*排版引擎研发*，要求深入研究 Typst 的源码（Rust），理解其增量编译、函数式样式和布局算法，甚至参与自研排版引擎或对开源项目进行二次开发。排版引擎研发工程师这是更硬核、更偏底层的方向。国内有公司（如北京京城新安文化传媒）在招聘排版引擎研发工程师 / DTP 软件（Desktop Publishing，桌面出版/桌面排版）开发工程师，明确要求研究 Typst、#Scribus、#WeasyPrint 等开源项目的实现原理，甚至进行二次开发或自研替代。核心工作是实现自动断行、分页、字距调整、中英文混排等核心排版算法；开发 PDF 输出引擎（字体子集嵌入、色彩管理）；构建支持可编程排版的模板系统。除了需要掌握数字排版软件，还需要精通 Rust、C++ 或 Go 等任意一门系统级编程语言，理解 Knuth-Plass 断行算法、OpenType 字体技术、PDF 技术栈。Typst 在这里是作为一个用 Rust 写的、现代排版引擎的参考实现来被研究，而不是仅仅作为一个“文档编程”工具使用。

Typst 官方团队本身也在招聘 Rust 工程师，薪资约 57k 欧元（柏林），定位偏初级/中级，看重开源贡献经验和对 Rust 的熟练掌握，而非硬性的行业工作年限。这说明 Typst 生态本身还在扩张期，核心开发岗的门槛更多在语言能力与编译器/排版兴趣，而不是资历。

Scribus 是开源的桌面页面布局程序，目标是产出商业级印刷 PDF 和 PostScript。它走的是传统 DTP 路线：母版页、CMYK 分色、专色、PDF/X 导出。核心优势是基于 XML 文件格式，可以用文本编辑器读取和修复，数据控制权在用户手里。它是世界上第一个支持 PDF/X-3 的 DTP 软件，1.6.0 起还支持 PDF/X-1a 和 PDF/X-4。排版精细度和 OpenType 特性处理不如商业软件，开发节奏也被社区批评为“冰川期”。

WeasyPrint 是一个用 Python 写的 HTML/CSS 视觉渲染引擎，采用 BSD-3-Clause 许可证，专门面向打印场景导出 PDF。它不是完整的浏览器引擎，不基于 WebKit 或 Gecko。其 CSS 布局引擎只为分页设计的，依赖 cairo, Pango 和 GDK-PixBuf 软件库。它的定位很清晰：让 Web 开发者用已有的 HTML/CSS 技能生成 PDF，不需要学新的排版语言。适合生成：发票、收据和报价单；统计报告；证书、票据和信件；多页文档、书籍和打印版网页； 带页眉、页脚、页码和目录的 PDF。

综合以上，Typst 本身能产出高质量的 PDF，已经具备的印前能力。但商业印刷（尤其是胶印、大批量数字印刷）要求的是一套更严格的“交付规格”，Typst 目前覆盖了其中一部分，剩下的需要靠外部工具链或人工预检来补齐。Typst 支持的这些功能包括：

1. 出血（Bleed）与裁切框：Typst 的 page 函数原生支持 bleed 参数。设置非零出血值后，PDF 导出时会自动定义 TrimBox，印刷厂据此知道最终裁切位置。这是商业印刷的基础要求。
2. CMYK 色彩：Typst 提供了 cmyk() 色彩构造函数，可以定义印刷用的四色值。有印前参考文档建议，正文纯黑用 K-only（0,0,0,100），大面积黑底用富黑（如 40,30,20,100），并控制总墨量不超过 300%。Typst 0.14 之后的 PDF 导出管线也修复了 CMYK 图像嵌入的问题。
3. PDF/A 归档标准：Typst 支持设置 pdf.standard 为 PDF/A 系列（如 a-3b、ua-1）。PDF/A 要求所有字体嵌入、色彩不依赖外部配置文件，Typst 会在编译时强制检查，不合规的文档会直接编译失败。对于需要长期归档或公共机构交付的场景，这是现成的合规路径。
4. 书籍级排版能力：有项目用 Typst 的 preamble 实现了出版社级的书籍布局，包括双面装订（binding: left + 内外边距）、奇偶页不同的页眉、章节公式编号重置、booktabs 风格表格、首行缩进、悬挂缩进参考文献等。这些说明 Typst 的排版控制力足以覆盖长文档的出版需求。

Typst 目前缺失或需要外部补齐的出版印刷相关环节：

1. PDF/X 标准不原生支持：商业印刷最常要求的 PDF/X-1a 或 PDF/X-4，Typst 并不直接输出。有印前文档的建议是：Typst 导出 PDF/A-2b，然后确认印刷厂是否接受这种格式作为替代。如果需要严格的 PDF/X，得靠外部工具（如 Ghostscript）做后处理转换。
2. OutputIntent（输出意图）注入：PDF/A 合规和印刷色彩准确性有时需要嵌入 ICC 色彩配置文件作为 OutputIntent。Typst 本身不做这件事，但 pagemaker 这类外部工具可以调用 Ghostscript 来注入 sRGB 或其他 ICC profile。
3. 图像格式与分辨率限制：Typst 能放置 PNG、JPEG、SVG，但不能直接嵌入 PDF 页面。如果设计稿来自 Illustrator 或 InDesign，需要先导出为 300 dpi 的位图（A4 约 2480×3508）才能放进 Typst。而且 Typst 没有图像不透明度控制，只能用白色矩形覆盖来“变淡”，这在非白底上会出问题。
4. 渐变印刷的兼容性风险：有用户报告 Typst 生成的锐利渐变在屏幕显示正常，但打印时颜色会互相渗入。问题可能出在打印机对 PDF 1.7 渐变特性的处理上，临时方案是“打印为图像”或导出 SVG 再转 PDF。这说明 Typst 的 PDF 输出在某些印刷设备上还需要实测。
5. 印前预检（Preflight）需要人工或外部脚本：出血是否到位、安全边距是否留够、图像分辨率是否达标、总墨量是否超限、字体是否全部嵌入——这些检查 Typst 不做。有印前参考文档列了一份完整的预检清单，需要逐项人工核对或写脚本验证。

以下提供一个务实的 Typst 出版印刷工作流供参考：

1. 结合现有工具，Typst 到印刷品的路径大致是：
2. Typst 负责主体排版：书籍正文、报告、技术文档，利用其排版规则和脚本能力生成 PDF。
3. Scribus 补位精细/表单环节：有项目用 Typst 编译主体，用 Scribus 编辑和导出可填写的 PDF 表单，因为 Typst 对 PDF 表单的支持不完善。Scribus 还能处理 PDF/X-1a、PDF/X-3、PDF/X-4 导出。
4. 外部工具做印前后处理：用 Ghostscript 注入 OutputIntent、用 qpdf 修复或规范化 PDF、用 mutool 做 SVG/PNG 回退。
5. 人工预检：按印刷厂要求核对出血、色彩模式、分辨率、字体嵌入、PDF 版本。


== More Portable Document (PDF, HINT, ZIM)

#let pdf10 = link("https://opensource.adobe.com/dc-acrobat-sdk-docs/pdfstandards/pdfreference1.0.pdf")[PDF 1.0 Reference Manual (First Printing, June 1993)]
#let pdf11 = link("https://opensource.adobe.com/dc-acrobat-sdk-docs/pdfstandards/pdfreference1.0.pdf")[PDF 1.1 Reference Manual (November 27, 1996)]
#let pdf17 = link("https://gitcode.com/open-source-toolkit/c2390/")[PDF 1.7 Reference Manual 6th Edition (2006)]
#let pscript = link("https://www.adobe.com/jp/print/postscript/pdfs/PLRM.pdf")[PostScript® Language Reference 3rd Edition]

众多电子文档中，PDF（Portable Document Format）是最成熟功能也是最丰富的开源文档格式，是电子文档的事实标准。可以从 Adobe 公司网站上获取其开源格式文档，其中 #pdf10 是最好的入门手册，最新版 #pdf17 虽然内容更完善更能体现现代 PDF 格式特性，但是内容也更庞大，从手册页面数量就可以感受到差异：PDF 1.0 230p vs PDF 1.7 1310p（1.46MB vs 30.9MB）。PDF 1.3 / 1.4 经过大量功能更新迭代，基本趋于成熟，到了 PDF 1.6 / 1.7 则是添加了更现代的一些功能补充，包括 OpenType 字体，3D 内容，AES 加密，新颜色空间，XFA 2.4，新类型的字符串，公钥体系结构的扩展等等。现在 PDF 格式已经是 ISO 32000-1:2008 规范。

PDF 完全向后兼容（支持 PDF 1.7 的阅读器也支持 PDF 1.0）并且大部分功能向前兼容（支持 PDF 1.0 的阅读器也支持 PDF 1.7）。

#table(
  stroke: none, columns: 3,
  table.header()[PDF Version][Publish][Features],
  table.hline(),
  [1.0    ],[1993    ],[首发版本],
  [1.1    ],[1996    ],[设备无关的颜色空间，加密（40位），文章线程，命名目标和超链接。],
  [1.2    ],[1996    ],[AcroForms 交互式表单，电影和声音，更多压缩方法，Unicode 支持。],
  [1.3    ],[2000    ],[更多色彩空间，嵌入文件，数字签名，注释，蒙版图像，渐变填充，逻辑文档结构，印前支持。],
  [1.4    ],[2001    ],[透明度，128-bit 加密，更好的表单支持，XML 元数据流，标记 PDF，JBIG2 压缩。],
  [1.5    ],[2003    ],[对象流和交叉引用流，用于更紧凑的文件，JPEG 2000 支持，XFA 表单，公钥加密，自定义加密方法，可选内容组。],
  [1.6    ],[2004    ],[OpenType 字体，3D 内容，AES 加密，新颜色空间。],
  [1.7 (ISO 32000-1:2008) ],[2006   ],[XFA 2.4，新类型的字符串，公钥体系结构的扩展。],
  [1.7 Extension Level 3        ],[2008   ],[256-bit AES 加密。],
  [1.7 Extension Level 5        ],[2009   ],[XFA 3.0 动态智能表单技术，PDF 2.0 出于安全顾虑弃用。],
  [1.7 Extension Level 8        ],[2011   ],[未知],
  [2.0    ],[2017    ],[ISO 32000-2:2017: Digital signature features, 256-bit AES encryption, rich media annotations, geospatial features and PRC, a 3D format。],
)

除了以上这些标准通用 PDF 格式，还有一些衍生格式，包括 PDF/A（归档）与 PDF/UA（通用可访问性）。

PDF/A 归档格式（archive）用于长期保存电子文档，为了实现归档这个目的，PDF/A 禁用了加密、脚本、多媒体，要求字体必须全部嵌入，颜色空间必须明确定义，抛弃了 PDF 格式的功能与灵活性，换来了文件长期存储也能打开的稳定性。PDF/A 支持全部四个部分及其符合性等级，后缀分别对应 b (Basic)、u (Unicode)、a (Accessible)。

1. PDF/A-1：a-1b（基础）、a-1a（可访问）。基于 PDF 1.4，不允许透明，软阴影或半透明填充会被拒绝。
2. PDF/A-2：a-2b（基础）、a-2u（Unicode 可映射）、a-2a（可访问）。基于 PDF 1.7。
3. PDF/A-3：a-3b、a-3u、a-3a。与 A-2 的区别是允许嵌入附件（如电子发票的 XML）。
4. PDF/A-4：a-4、a-4f（允许附件）、a-4e（工程用）。基于 PDF 2.0，没有符合性等级之分。

PDF/UA（通用可访问性，Universal Accessibility）：

1. 目前仅有 PDF/UA-1，基于 PDF 1.7。PDF/UA-2（对应 PDF 2.0）尚未支持，但已在计划中。

PDF/E（电气）是专为工程、建筑和施工专业人士设计。该标准解决了共享、查看和打印动态技术文档（包括图表、绘图和 3D 图形）的需求。PDF/E 的主要特点：

1. 支持复杂图形。包括图层、透明度、3D 模型和交互元素。
2. 元数据。增强的元数据可改进文档内容的搜索和管理。
3. 精确的几何形状。用于精确再现直线、曲线和曲面等几何对象。
4. 嵌入文件。能够包含相关文件或源文件，例如规格或 CAD 数据。

PDF/X（交换）是一种专业的图形交换标准，针对一致且可预测的打印进行了优化。与可以包含任何内容（例如交互式元素和媒体文件）的常规 PDF 不同，PDF/X 仅限于某些数据类型，这使其特别适合共享可打印的文件。PDF/X主要特点：

1. 颜色模型。文档中的所有颜色都必须在已知的颜色空间中定义，通常是 CMYK 或专色。它消除了与印刷中颜色解释相关的不确定性。
2. 内置资源。所有必需的资源（例如字体和图像）都必须嵌入到文件中。它确保文档在任何硬件上看起来都相同。
3. 没有互动元素。没有评论、表单字段、视频和 JavaScript 等交互元素。
4. 指定的输出格式。该文档必须包含有关打印时如何显示的信息，这意味着对页面的位置和布局有一定的要求。

PDF/X-1a：

1. 基于 PDF 1.3 标准。
2. 颜色仅定义为 CMYK 或专色。
3. 不支持 ICC 配置文件。

PDF/X-3：

1. 支持 CMYK、专色和 ICC 配置文件。
2. 允许您在一份文档中使用不同的色彩空间。

PDF/X-4：

1. 支持 PDF 1.6 及更高版本中提供的图层、透明度和其他新功能。
2. 支持多种色彩空间


Adobe Systems 这家全球顶尖的设计行业软件公司创业的起点在施乐 PARC，当时约翰·沃诺克(John Warnock)、查尔斯·格什克(Charles Geschke) 共同开发了 Interpress 页面描述语言，该语言源于沃诺克加入施乐之前的工作。两人重写了用于超大规模集成电路设计和字体打印研究的系统，花了两年时间试图说服施乐公司实现 Interpress 的商业化，遭到高层拒绝。两人坚信 Interpress 的商业价值，相信它会成为企业标准，于是他们在 1982 年离开施乐，创立了 Adobe，第一款产品是 PostScript，这是在 Interpress 基础上进行完善的页面描述语言，用来提高计算机处理图形的能力。Adobe 采取了与施乐公司完全不同的商业模式，它直接向美国各大计算机公司销售字库和图形软件等产品，比如与苹果公司合作，改进 PostScript 使之成为驱动激光打印机的语言，这一创新使 Adobe 声名鹊起，PostScript 最终创造出一个全新的行业——桌面出版，鼓励创新也成为 Adobe 的文化基因。Adobe 的另一个伟大创新是 PDF (Portable Document Format，便携式文档格式) ，它的出现源于一个无纸化的梦想。

PDF 以 PostScript 语言图像模型为基础（#pscript），不管使用哪种打印机，都会忠实再现原稿中的字符、颜色和图象。后来，Adobe 公司又为 PDF 开发了阅读器、编辑器集于一身的 Adobe Acrobat 软件。随着电子存储的普及，PDF 的优势更加明显，在全球电子文档市场领先多年。Adobe 善收购，最成功的收购当属 Photoshop。这款产品由两个年轻人研发，Adobe 在 1989 年买断了该产品的销售权，1995 年收购了这家公司。Photoshop 堪称历史上最成功的软件，直接奠定 Adobe 设计软件的江湖地位。


免费版的 PDF 阅读器（Acrobat Reader）的历史几乎与 PDF 格式本身一样悠久，它的演变过程也标志着 PDF 从一种新兴格式成为全球标准的过程。1993 年 PDF 格式与 Acrobat 软件套装一同诞生。其中，Acrobat Reader（当时就叫这名字）被设计为免费分发的 PDF 查看器，以推广这一新格式。最初完整版 Acrobat 售价高达 695 美元，因此免费阅读器是 PDF 生态能够起步的关键。为了与更专业、需付费的 Adobe Acrobat 产品线区分，Adobe 从 2003-2014 年将免费的阅读器更名为 Adobe Reader。2015 年后推出订阅制的 Acrobat DC（Document Cloud），又将免费版的名字改回了 Acrobat Reader，强调它依然是 Acrobat 家族的一员，并与云服务紧密相连。如果你只需要打开、阅读、批注和签署 PDF，免费的 Acrobat Reader 完全足够。若需要创建、编辑或转换 PDF，则需考虑升级至付费订阅版。

PDF 伴生的软件还有 Acrobat Distiller，这是 Adobe 开发的 PostScript 文件到 PDF 文件的转换工具。可以把它理解为一个“高级 PDF 打印机驱动程序”，但它不仅仅是转换，而是提供了对生成过程的精细控制。

#let Martin = link("https://hint.userweb.mwn.de/")[Prof. Dr. Martin Ruckert]
#let HINT = link("https://github.com/ruckertm/HINT")[The HINT source]
#let HINTViwer = link("https://hint.userweb.mwn.de/hint/hintview.html")[The HINT Viewer]

The HINT Project 是 #Martin 教授的个人开源项目，名字还是 Hint Is Not TEX 这种递归方式，写作 Hint 还是 HINT 完全取决于是哪个词，如果要强调与 TeX 的差异那就是 HINT。这种格式设计目标定位就是用于屏幕阅读，它的杀手锏就是可重排（reflowable），能让文档内容像网页一样，根据显示窗口的大小自动调整布局。这听起来似乎就和 Web 浏览器一样。

此文档目标是替代 DVI (device independent) 格式。因为现有的 PDF或者 DVI 文档是固定尺寸的，HiTeX 带来的新格式则是 reflowable，即可以随时调整文档流改变布局。HINT格式存在两种形态，二进制格式（.hnt）是阅读器最终解析和显示的格式，体积小、解析速度快，适合在移动设备上使用。它包含了渲染所需的所有资源（如字体、图片）。ASCII 长格式（.hint）是直接可读的文本格式，主要用于调试、编辑或手动修改文档内容。你可以使用 histretch 工具将二进制 .hnt 文件解码成文本格式，或使用 hishrink 工具将文本格式编码回二进制格式。

阅读器（#HINTViwer） 使用 C 语言与 OpenGL 或者 OpenEGL 图形接口渲染，试用过程中发现运行非常流畅，并且文本或公式符号的渲染也非常清晰，就是软件功能上还比较简单，以及在缩放字体时渲染算法不够优化，符号会跳动。虽然是无级缩放，但是由于算法的不足，字符或者行内容会来回跳动。HINT View 2.2.2 发布后，流畅性提高了，但是软件功能性、交互性还十分欠缺。比如，一页内容太多时，软件整屏看不完也不能用鼠标滚动，只能缩小字体或使用键盘 Page Down 换页（方向键都不能用）。总体上，排版是优秀的，软件生态欠缺，交互性不足。

HiTeX 或者 HiLaTeX 是与 TeX Live 一起发布的新引擎，TeX Live 2023 + HiTeX 2.0。HiTeX 是一个基于 TeX 的新排版引擎，它不生成 PDF 或 DVI，而是生成全新的 HINT (Hypermedia INterchange format) 文件。HiTeX 引擎、#HINT 文件格式支持以及 hintview 阅读器的核心源码仓库里面包含了 hilatex 目录（LaTeX 支持文件）、hintview 目录（阅读器源码）以及相关二进制文件。HiTeX 目前已经作为 TeX Live 的一部分被正式收录，与 hitex（对应 plain TeX）和 hilatex（对应 LaTeX）两个引擎一同发布。

Martin 网站上提供了《野性的呼唤》和《钦定版圣经》电子书的 HINT 格式：Jack London: The Call of the Wild, The King James Bible。


#let TypstDocsOffline = link("https://typst-community.github.io/extra-docs/zim/index.html")[Typst Extra Docs]
#let OpenZIM = link("https://github.com/openzim/")[OpenZIM]
#let KiwixReader = link("https://wiki.openzim.org/wiki/Readers")[Kiwix Reader]
#let VIM = link("https://www.vim.org/")[VIM = VI Improved]
#let GoldenDict = link("https://github.com/xiaoyifang/goldendict-ng")[The Next Generation GoldenDict]
#let ZIMFormat =link("https://wiki.openzim.org/wiki/ZIM_file_format")[ZIM file format specification]
#let ZIMMetadata =link("https://wiki.openzim.org/wiki/Metadata")[ZIM file Metadata specifications]
#let KiwixLibrary = link("https://library.kiwix.org")[Kiwix Library]
#let FileTree = link("https://download.kiwix.org")[File Tree]
#let KiwixServer = link("https://get.kiwix.org/en/solutions/applications/kiwix-server/")[Easy to use]

#TypstDocsOffline 这里提供了 Typst 文档的离线版，使用的是 ZIM 格式，这是一种专门为离线存储和浏览 Wiki 类网站内容而设计的开放文件格式。ZIM (Zeno IMproved) 也就是改进的 Zeno 格式，这种命名风格和 #VIM 开源编辑器的命名完全一致。ZIM 是为了克服其前身——Zeno 文件格式的局限性而设计的优化格式，Zeno 主要的局限性在于压缩效率低下和技术生态的落后。ZIM 关键改进包括引入集群数据结构，将多个小文件合并压缩，主要使用 Zstandard 和 LZMA2 进行压缩，大大提升了压缩率和访问效率，且不考虑向后兼容以最求极致性能。从这些基本信息来看，ZIM 都是 PDF 的潜在且有实力的对手，在大数据知识库离线访问这个细分领域 ZIM 完胜 PDF。一个典型的应用就是电子词典，#GoldenDict 通过 libzim 程序库实现对 ZIM 格式的支持，这种格式是非常适合作为词典格式使用。link("https://zimit.kiwix.org/")[Zimit] 是一个在线服务，可以帮你把任何网站打包成一个 .zim 文件，供离线阅读。#KiwixServer 是专用的 Web 服务程序，没有 #KiwixReader 那样自带图形界面。不过服务程序也不麻烦，执行以下命令即可从浏览器访问，根据自己的 ZIP 文件存放目录修改参数，IP 地址：

```sh
❯ kiwix-serve -p 80 D:\books\*.zim
❯ kiwix-serve.exe --library D:\books\library.xml
Loading the library from the following files:
        D:\books\library.xml
The library was successfully loaded.
The Kiwix server is running and can be accessed in the local network at: http://192.168.3.11:80

❯ kiwix-manage "D:\books\library.xml" add "D:\books\*.zim"
❯ kiwix-manage.exe 'd:\books\library.xml' show
id:             1d839237-3cdf-c7d7-f38d-afb3bef4325e
path:           d:\books\typst.app_docs_v0.15.1_017ca619_2026-07-20_patched.zim

# Powershell
$ Start-Process -FilePath kiwix-serve.exe -ArgumentList --library,-d,"D:\books\library.xml" -WindowStyle Hidden
```

直接加载 ZIM 文档是最简单用法，另一种是按规范 XML (Kiwix library XML) 加载图书库，使用 --library 参数的跟着一个有有 XML 配置文件的目录路径。图书库管理程序（kiwix-manage）需要管理员账户来执行读写操作，否则可能遇到 *Cannot read the library* 或者 *Unable to add the ZIM file 'xxx.zim' to the internal library.* 问题。注意自己的操作系统，Windows 下只能使用反斜杠作为文件路径分割符号，否则会因为路径问题出错。注意检查报错信息中的路径是否正确无误。成功运行后会提示 Web 服务地址，浏览器打开即可。非常建议使用 Web 服务版，毕竟 Kiwi Reader 桌面程序基于 Electron 实现太占地方，直接用浏览器使用同样的 UI 是更好的选择。

#let ZIMWriterFS = link("https://download.openzim.org/release/zimwriterfs/")[ZIM Writer FS]
#let KiwixBuild = link("https://github.com/kiwix/kiwix-build/blob/main/kiwixbuild/dependencies/zim_tools.py")[Kiwix Build]
#let ZIMTools = link("https://download.openzim.org/release/zim-tools/")[ZIM Tools]
#TIP[ZIM 应用案例——本地电子图书馆。假设磁盘中有一个 books 目录存放了大量 PDF 之类的电子书，可以通过一个 HTML 页面来建立这些电子书的书库目录，再用 #ZIMTools 工具集中的 zimwriterfs 将 HTML 页面写入 ZIM 文件，并将这个页面作为 ZIM 文档的欢迎页，然后再用 kiwix-manage 工具将 ZIM 文档加入到本地的图书库中即可。]

#ZIMTools 工具集合中包含多个 ZIM 格式的处理工具，其中 zimrecreate 是一个处理现有 ZIM 文件的工具，它主要用途是修复破损的 ZIM 文件、更新元数据等等，不一定缩减文件大小，不直接参与打包（删除文件内容），而是用于读取一个已有的 .zim 文件并重新生成一份新的副本，过程中可以应用一些优化或修复。zimwriterfs 是用来创建 ZIM 文档的工具，但是 Windows 平台的预构建程序中没有前者（MSYS2 也没有相应的预构建版本），只有 Linux 等平台有。根据 #KiwixBuild 构建脚本注解，zimwriterfs 依赖 libmagic 识别文件的 MIME 类型而不兼容 Windows，“We don't build zimwriterfs on win32, and so we don't have magic”，不过这理由太牵强了，肯定是人手不足。事实上 OpenZIM 有人手的话，提供一个 ZIP to ZIM 这类的工具更实用。ZIP 作为一种通用的文件压缩包，需要考虑压缩率和读取效率的平衡，ZIM 作为高效离线浏览而生的智能文档数据库，考虑的主要是极限压缩或随机读取效率，这些设计上的考量直接决定了它们适用场景。有人曾用一份包含 125,342 个页面的简单英文维基百科做过测试，结果非常能说明问题。原始内容为 1.4GB，打包成 ZIP 后为 331MB，而 ZIM 只有 93MB。访问速度的差异更大，随机访问一篇文章，ZIM 仅需 0.012 秒，ZIP 需要 0.035 秒。当文件数量增多时，ZIP 的访问时间可能会成倍增加，而 ZIM 依然能保持极快的速度，如果将文件整体加载到内存中，ZIM 将获得空间和时间上的双重优势，代价就是可修改性极差。

ZIM 目前由 #OpenZIM 项目组维护，并得到维基媒体基金会支持，#KiwixReader 是这种格式最知名的阅读器（支持 Windows, macOS, Linux, iOS, Android），阅读器可以像浏览网站一样打开本地的 ZIM 文件。另外一种使用 #KiwixReader 自带功能自托管为网站 (Kiwix Serve) 也就是在本地主机上开 Web 服务在局域网内分享。还可以使用 Python Zimpy 模块自定义 Web 服务器，通过程序解析 ZIM 文件并构建成一个自己完全控制的 Wikipedia 网站 。ZIM 格式的相关文档都可以在 #link("https://hub.kiwix.org/")[Kiwix Hub] 上找到，包括：#ZIMFormat 与 #ZIMMetadata，#KiwixLibrary -- 在线预览可以下载的百科，#FileTree -- ZIM 文档资源目录树等等。搜索 ZIM 文件库时，主要筛选条件的设置，会影响筛选结果，不相关的语言、分类是不会被搜索的。可以重置筛选条件，比如 link("https://browse.library.kiwix.org/#lang=&q=Mathematics")[不限语言的数学知识库]。

有了 ZIM 技术的支持，Wikipedia，Project Gutenberg 或 TED Talks 等等信息站点都可以打包到一个 ZIM 格式的文件供离线环境使用。Wikipedia ZIM 文件会高达 100GB 的容量，初学者最直观的反应通常是：“把它解压出来，然后像处理文件夹一样处理它”。如果将 ZIM 解压，会得到数百万个微小的 HTML 和图片文件。这不仅会耗尽文件系统的 Inode 配额，导致磁盘 IO 彻底瘫痪，还会让后续的数据清洗工作变得慢如蜗牛。

ZIM 本质上不是一个压缩包，而是一个高度优化的、只读的、且支持随机访问的文件系统（Virtual File System）。特别是最后一点，随机访问特性使得它可以将大量零碎文件封装在一个单一的大文件中。它设计的目的就是为了纯读取环境，不需要多考虑写入的情形，所有在读取方面优化更好效率更高。ZIM 格式的存储结构（Header, Directory, Cluster）和逻辑索引机制（Namespace, URL, Title）能够支撑高吞吐量离线索引和低延迟在线随机读取，使得它在大数据和人工智能方面可以发挥特长。ZIM 文件在格式设计上极度追求空间效率和检索速度，格式结构可高度概括为三层结构：

+ 管理层（Header & Indexes）指示 ZIM 文件内有什么以及在哪里。
+ 元数据层（Directory Entries）指示每一篇文章（HTML 页面）或图片文件的身份证。
+ 数据层（Clusters & Blobs）存储实际数据的内容仓库集群，采用分块压缩。

ZIM 文件开头是一个固定 80 字节的头部，随后是多个指针列表和实际的数据块。文件头 (Header)	包含幻数 (0x44D495A)、版本、文章/集群数量及各个关键结构的偏移指针（如 URL 指针列表位置、MIME 列表位置）。位于头部和数据之间的指针列表相当于书籍中的目录，是一系列偏移量，提供了通过 URL 或标题快速定位目录项的能力，实现了 O(1) 级别的随机访问。

存储在文件头部附近（数据部之前）的 MIME 类型列表记录了所有用到的 MIME 类型，供目录项引用，避免重复存储。MIME (Multipurpose Internet Mail Extensions) 愿意是多用途互联网邮件扩展，源自电子邮件诞生的时代。这里的“扩展”一词是对旧邮件协议的扩展，以及电子邮件技术内部预留的 “X-Extensions” 扩展机制以实现自我演进。MIME 诞生的直接目的，就是为了扩展当时只能传输纯 ASCII 文本的电子邮件标准（RFC 822），赋予其传输多媒体内容的能力。也就是 "text/html" / "image/png" 这类 MIME 信息在识别文件类型的意义。原有的电子邮件标准 RFC 822 只能处理基本的ASCII码文本信息，这无法满足包含非英语文字、图片或附件等需求。MIME 的出现填补了这一空白，它在不改变原有邮件传输机制的前提下，为邮件格式增加了新的规范和编码方式。


== Introduction <intro>

说来是巧合，认识和接触到 Typst 再到开始写这本入门教材也不到一个星期时间。缘自几天前通过 Z-lib 图书馆下载了 DK 出版社的 Gem: The Definitive Visual Guide 一书，排版简直太精美了，于是搜索看它用什么软件排版。只是得到 The Definitive Visual Guide 系列，包括 Gem 这本书在内，其排版工作的核心工具是 Adobe InDesign。又搜索了“开源排版软件”，结果给出了专业出版机构使用的 Adobe InDesign 的潜在竞争者，目前开源社区已经有的非常成熟且功能强大的排版软件，可以满足从专业印刷到技术文档等多种需求。其中，Scribus 是最接近 InDesign 的开源替代品，Scribus 桌面出版 (DTP) 功能支持 CMYK、专色、ICC 色彩管理等专业印刷特性，同时还基于 XML 的文件格式，便于恢复和编辑。另一个是 LibreOffice Draw，多功能办公组件，Office 类软件也不能吸引我，是图形化操作已经不吸引我了，

而 Typst 则代表了一个更现代、更高效的排版新方向——标记文本流控制的排版系统，与古董级别的 TeX 渊源深厚，这立即引起我的兴趣。Typst 现代标记语言排版系统，语法比 LaTeX 更简洁；支持实时预览；编译速度快；开源且免费。无论学术论文、技术文档、报告的排版工作，都可胜任，只需要敲代码就可以看见效果的排版体验，尤其适合希望获得 LaTeX 排版质量但不想面对复杂语法的用户。

Typst 是一个开源排版工具，同时它是一个文档编程工具。Typst 一词本身的内涵就是指这种编程语言——一种在文档中用于程序化排版的计算机语言。有了 Typst 就再需要 Word 这样的老古董了，也可以不要 Adobe InDesign 这样的商业排版软件，还可以不需要古董级别的 LaTeX 排版工具。掌握开源的 Typst 排版工具只需学会一些基本的排版知识。

#TIP(size: 8pt)[
  Dorling Kindersley（DK）是全球顶尖的视觉百科与知识图解类出版品牌，取名自两位创始人的名字首字母，主打以非虚构类视觉参考书，以可视化信息视角拆解复杂世界。DK 标志性产品线包括：Definitive Visual Guide 系列，大开本、全彩、系统性的权威百科；Eyewitness 系列，博物馆式导览，图文并茂，适合入门和青少年；Big Ideas Simply Explained 系列，用极简图解和信息流解释思想史，面向低龄读者群体的科普读物；Atlas 系列，结合卫星影像、3D 地图和实拍照片的地理视觉指南；Visual Encyclopedia 系列，The Visual Encyclopedia 为面向大众的综合视觉百科。

  DK 发展史上曾因一次致命的营销失误导致被收购的命运，1998 年，在创始人寻求接班人时，一位绰号“营销王”（The Marketing Man）的新执行官入主公司，他推崇“营销胜于一切”，在主导《星球大战》系列图书项目时，在市场预估销量约为 500 万册的情况下，独断专行决策一次性印刷了高达 1800 万册。最终销量远不及预期，导致约 1300 万册图书滞销，巨额库存瞬间压垮了公司的现金流，使其濒临破产。

  2000 年培生集团（Pearson PLC）以约 4.96 亿美元收购了 DK，并将其纳入旗下的企鹅出版集团（Penguin Group）。2013 年培生集团与贝塔斯曼将各自的出版业务（企鹅与兰登书屋）合并为企鹅兰登书屋（Penguin Random House），DK 转至贝塔斯曼旗下，为企鹅的子品牌也随之并入。此后，培生逐步出售其持有的企鹅兰登书屋股份，至 2019 年，DK 已成为贝塔斯曼的全资间接子公司。

  多元文化间的翻译有难度，某些翻译并不能完整传递原本意思。The Visual Encyclopedia  Nature · Culture · Science · History 一书中关于中国传统五行相生相克的思想粗暴地翻译为“五种元素理论”，THEORY OF FIVE ELEMENTS (Metal Wood Water Fire Earth)。就算翻译成“五类元素理论”也比书上的翻译好。
]

LaTeX 是过时排版技术，Knuth 老爷子做了一个开源排版软件（TeX），后人做宏库增补形成 LaTeX，但是这是上个世纪的技术了，学习曲线陡峭，使用也比较繁琐，一般在专业或特定领域应用比较多。Typst 作者 Laurenz 也不忘发文调侃 LaTeX——#link("https://laurmaedje.github.io/posts/comemo")[What If LaTeX Had Instant Preview?]，言外之意就是有了 Comemo 增量编译的加持，Typst 就相当支持实时预览的 LaTeX。在一般文档处理工作中有更轻便的 Markdown、AsciiDoc 等等开软格式。而在这两者之间还需要一个专业排版与功能便利性兼备的工具，这个空缺很好地被 Typst 填补上了，它抛弃了 LaTeX 历史包袱，重新基于 Rust 实现 Typst 排版语言，这点非常好，AsciiDoc 在“文档编程”这一点上未来也许与 Typst 有得一拼。

Typst 的主要特性：

+ 标记语法，类似 Markdown 的轻量级的标记语法，极大方便了文档中处理标题、列表、表格、强调等风格化文本；
+ 脚本编程，Typst 通过 \# 符号进入代码模式（Code mode），接近同样语言的编程能力——支持变量、函数、条件判断、循环等基本功能，还支持模块、程序包，直接实现 Knuth 老爷子设想的“文档编程语言”；
+ Set + Show 双规则触达文档排版的全流程风格化控制，set 命令规则以声明式的方式配置元素属性（如页面大小、标题编号等），show 命令能够配合像 CSS 选择器一样的原理对目标元素进行彻底的样式风格自定义。
+ 数学公式，Typst 原生支持公式编写，仅需使用 \$ 符号包裹数学公式，且无需像 LaTeX 那样使用反斜杠转义数学函数，还支持在数学公式模式中调用 Typst 函数，比如自动生成矩阵，像这个：
  $ #text(`$ mat(..#range(1,9).chunks(4)) $`) -->  mat(..#range(1,9).chunks(4)) $
+ 增量编译，由 #link("https://github.com/typst/comemo")[comemo] 模块驱动的增量编译，极大提升了文档实时预览能力，正真做到所见即所得的排版。
+ 交叉引用，内置的内省机制（introspection），内部状态审查机制可自动解析页码、计数器及状态。

Typst 官方文档是很好的阅读材料，主要有以下 4 个部分：

- #link("https://typst.app/docs/tutorial/")[Tutorial] 提供简短的 Typst 使用示范；
- #link("https://typst.app/docs/reference/")[Guides] 基础知识指南，包括 LaTeX 用户的快速能力迁移；
- #link("https://typst.app/docs/web-app/")[Web App] 介绍在线程序的使用；
- #link("https://typst.app/docs/guides/")[Reference] 语言语法参考手册，可以查询各种命令的用法；

参考手册部分可以细分为 Language (Syntax / Styling / Context) 和 Library（代码库），前面的部分解释 Type 编程语言的基本语法构成、如何对文档内容进行程序化排版（风格化，主要是 Set rules 和 Show rules 两类规则）、以及在排版过程中上下文的使用。

#let Model         = link("https://typst.app/docs/reference/model/")[Model]
#let Text          = link("https://typst.app/docs/reference/text/")[Text]
#let Math          = link("https://typst.app/docs/reference/math/")[Math]
#let Symbols       = link("https://typst.app/docs/reference/symbols/")[Symbols]
#let Layout        = link("https://typst.app/docs/reference/layout/")[Layout]
#let Visualize     = link("https://typst.app/docs/reference/visualize/")[Visualize]
#let Introspection = link("https://typst.app/docs/reference/introspection/")[Introspection]
#let DataLoading   = link("https://typst.app/docs/reference/data-loading/")[Data Loading]
#let SublimeSyntax = link("https://www.sublimetext.com/docs/syntax.html")[sublime-syntax file format]

+ #Model 解释了文档各种模块结构（Document structuring），这些结构是组成一个文档（一本书籍）的基本构件，比如 Figure / Footnote / Heading / Link / Table / Paragraph 等等，其中 Outline 即大纲，用来构造书籍中的目录、图表列表等等，可以根据其 target 等参数选择不同类型的大纲数据；
+ #Text 解析了文本风格化（Text styling），最主要的就是 text 和 raw 函数的使用，前者处理文本样式有关的一切属性（配合 Model $->$ Paragraph 使用），后者提供了一个原样输出（Verbatim）文本和代码的功能，支持代码语法高亮。因为 Raw Text / Code Line 表达需要太常见，Typst 提供了专用语法来调用 raw 函数，即使用一个或三个以上的反引号包裹文本，单个反引号不能使用语言类型标记。可以在文本段落中内联高亮除理的代码文本，也可以将反引号拆分成单独行包裹代码文本以按 block 方式呈现，比如 #raw("```rust fn main()```") $-->$ ```rust fn main()``` 就是合法的 Rust 语言高亮代码块。除了内置的多种语法高亮规则，还可以通过 syntaxes 属性指定语法规则定义文件，规则格式和 #SublimeSyntax 兼容。文本内容和高亮处理的内容可以分别通过 text 和 body 属性获取，它们的类型分别是 `str` 和 `content`。
+ #Math 数学公式，这个库提供了类似 LaTeX 数学表达能力，可以通过 \$ 进入 Math Mode 编辑数学公式。内联或块公式都是使用 \$ 符号包裹，差别在于使用空格间隔开公式文本就是 block 方式呈现。比如 `$-->$` 就会按预定义符号组合渲染文本段落中内联的一个箭头（$-->$）。
+ #Symbols 符号库提供两大类符号：通用符号和表情符号（emoji）。前者包含了用于数学语言的各种符号，希腊字母等等。根据文本所处的模式不同，符号还分成 Shorthands / Markup Mode / Math Mode 三种形式。比如 \~ 波浪线在标记模式下代表一个不间断空格（&nbsp; non-breaking space），`-?` 代表一个“软连字符”（Soft Hyphen，Unicode U+00AD），它是一个隐形字符，作用是告诉排版引擎：“如果单词太长需要换行，你可以在这里断开，并显示一个连字符（-）”。比如 `dis-?able` 这个表达中，如果当前行空间不足以容纳 disable 这个单词，那么排版引擎就可以选择在软连字符处断开，将 dis- 在行尾显示出来，换行再显示 able。速记（Shorthands）是特殊符号的便捷输入功能，一种用简短字符序列快速输入特殊符号的语法，并且可以在不同模式（标记和数学）下使用。速记是一系列预先定义的、能唤起特定符号的简短字符序列。比如，在公式模式下输入 `->` 这个约定符号组合就会自动变成箭头 $->$。主流操作系统的最新版本中，内置的默认表情符号字体，比如 Windows 的 Segoe UI Emoji、苹果的 Apple Color Emoji。如果字符不能正确显示，那么就需要寻找合适字体。使用社区开发者从 Google 的 #link("https://github.com/googlefonts/noto-emoji")[Noto Color Emoji] 字体中提取对应的 SVG 图片来替代表情符号也是一个解决办法。
+ #Layout 布局处理是调整排版效果的核心库，通过 align/ block/ box/ grid ... 等等布局命令对文档各种元素进行微调；
+ #Visualize 图形视觉处理、矢量图形绘制、位图嵌入（\#image）等等；
+ #Introspection 文档自省能力，感知并查询文档自身结构（counter / here / query ...），从而创建出动态、智能的排版元素；
+ #DataLoading 外部数据文件嵌入，支持 cbor / csv / json / toml / xml / yaml 等格式，另外提供了一个 read 方法用来读取文件的字节数据。Typst 可能处于安全性考虑，只提供了读入的函数，不提供写出的函数，而且也只支持 "utf8"	 字符集编码。

#link("https://typst.app/docs/reference/foundations/")[Library Foundations] 小节的内容其实可以和 Language Scripting 部分放在一起，它提供的内容关于代码库的基本使用方式，包括了基本的数据类型、函数结构、参数传递等等基本编程知识。

Typst 本身的文档就是一个复杂的文档项目，文档中的内容以 Rust 代码的注解内容的形式嵌入的 \*.rs 代码文件内部。这种文档组织形式的好处是，文档内容可以随代码内容的修改而更新（随手的事），这样在构建 Rust 项目时，一并通过构建脚本提取。Rust 生态中，有现成的 rustdoc 或 cargo doc 工具来提取文档注释（Annotations）并生成文档。这些核心、标准的方法是 Rust 官方提供的文档生成工具，它负责解析代码和其中的文档注释，并输出格式化的网页文档。为了便于处理注解内容，Rust 代码的注释需要按格式编写，使用 `///`（为紧随其后的项生成文档）和 `//!`（为包含它的模块生成文档）两种形式。执行 rustdoc 命令行工具就可以从源代码中提取这些注释，并将其与对应的函数、结构体、模块等代码项关联起来。理解 Rust 工程文档的组织结构，就可以直接通过源代码文件来获取文档信息，比如 Layout 代码库中的 grid 布局命令对应的源代码就是 `typst-library\src\layout\grid\mod.rs`，这是 Rust 模块的入口文件，这里就包含的这个布局命令的详细文档。 

Typst 目前提供良好的 #link("https://typst.app/docs/reference/pdf/")[PDF] 格式导出支持，但是将文档编译为 HTML 格式还是实验性阶段，可以在命令行中添加 --format html 选项来开启 HTML 特性。

```bash
typst compile input.typ --format html --features html

typst compile input.typ --format html  out.html
# error: html export is only available when `--features html` is passed
#  = hint: html export is under active development and incomplete
#  = hint: see https://github.com/typst/typst/issues/5512 for more information
```

当使用 typst watch 命令时，Typst 还会自动启动一个带有实时重载功能的本地服务器，方便预览。HTML 导出特性仍在积极开发中，当前仅输出单个 HTML 文件，且本身不生成任何 CSS，需要自己编写样式表。导出机制侧重于语义化的 HTML 结构，而不是像素级的视觉还原。Typst 的 Web App 也提供了 HTML 预览和导出功能。你需要在项目设置中，通过用户喜好面板激活 Settings ➜ Experimental compiler features ➜ HTML export。此外还有  Accessiblity extras 特性，这是 Typst 的无障碍（Accessibility）功能，为生理障碍用户提供协作功能，让生成的 PDF 文档支持屏幕阅读器等辅助技术。这些功能在 Typst 0.14 版本中得到了显著的增强，并默认开启，目标是帮助用户开箱即用地制作符合国际无障碍标准（如 PDF/UA-1）的文档，以满足欧洲无障碍法案（EAA）和美国 ADA 等法规要求。生成带标签的 PDF (Tagged PDF) 从 Typst 0.14 开始支持，可生成包含丰富的标签和语义信息（如标题、段落、列表等）的文档，这是实现无障碍访问的技术基础。实验性无障碍扩展 (a11y-extras)	 是一个可选功能，主要用于为复杂的表格提供增强的无障碍支持。它包含一些实验性的函数，如 pdf.header-cell 和 pdf.data-cell，其最终接口可能会在未来的版本中变化或被整合。


== Basics <basics>

Typst 文档中有三种模式切换来表达不同的内容（脚本、标记文本、数学公式）：

```typ
Mode     Syntax                        Example
________________________________________________________________________________
Code     Prefix the code with #        Number: #(1 + 2)
Math     Surround equation with $..$   $-x$ is the opposite of $x$
Markup   Surround markup with [..]     #let name = [*Typst!*]
```

#TIP[可以将这些功能符号看作是开关，或者是一扇门。`$` 是配对出现的，首个就是开门动作（打开公式语言这扇门），后续一个就是关门（回到标记模式）。标记模式使用 `[...]` 也同理，而代码模式是 `#` 单个符号控制的开门动作，关门动作在检测到语句结束后自动完成。又或者是 `#{...}` 这样的语句块结束。这三个模型可以互相嵌套，就像一个迷宫，拥有无限门在它们之间穿行。] <Typst_Modes>

#figure(
  caption: "Typst Modes Switch", 
  scale(95%)[#include "typst_modes.typ"]
)          <Typst_Modes_Switch>

#TIP[示意图对应脚本：

```typ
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
```
]

比如 `#{$a^2 text([#strong("bold")])$}`，这是一个合法的 Typst 表达，它表示在 Markup 模式中通过 `#` 符号进入代码模式，再使用 `$` 符号嵌套进入数学模式，并继续在数学模式中通过方括号回到 Markup 模式。特别地，数学模式中可直接调用 text 这样的函数——它用来在数学公式内渲染文本。而代码模式中可以使用花括号或圆括号，它们分别表示一个作用域空间和一个代码分组。总结来说，Typst 三种模式符号配对形式分别是 `[...]`、`$...$` 和 `#{...}`、`#(...)`。

既然，Typst 文档作为一种程序代码文件，那么它的内容就有典型的代码文本特点。比如，可以像 C 语言那样在行内使用 `//` 来注解此符号即其后面的内容，也可以使用 `/* ... */` 来注解多段文字。

#TIP[Typst 数学计算函式库名为 Calculation (calc)，对应其它语言中的 Math 数学函数库。]

标记模式 (Markup)，用方括号 [..] 包裹中的内容就处于这种模式，可以将带格式的文本内容(如标题、强调、列表)保存为变量或参数。这是 Typst 默认模式，所以文档开始就处于标记模式。然后可以使用 *`#`* 或 *`$`* 分别开启代码模式 (Code) 和数学模式 (Math)，文档中使用这些功能符号作为文本输出时，需要使用反斜杠 *`\`* 对其转义，或者使用反引号（Verbatim）进行处理。以 \# 为前缀符号表示进入代码模式，使用 `#(1 + 2)` 这样的表达是执行数值计算、调用函数、控制逻辑，将编程能力引入文档。数学模式 (Math) 就是用 \$ 符号包裹公式符号，使用空格分隔表示公式块。例如 $-x$ 是 $x$ 的相反数 排版数学公式,支持符号、上下标、分数等。

#example(`
#{
  set text(fill: silver)
  text([Outer code mode \ ])
  [
    try to set page(flipped: true) \
    #set text(fill: blue)
    Markup mode inside \
    #{
      [$#[code $->$ markup $->$ math]$]
      [$#[math $->$ code $->$ markup]$]
      set text(fill: green)
      text[Code mode more deeper \ ]
    }
    Return from deeper mode \
  ]
  text([Return to outer code mode ])
}
`, fontsize: (9pt, 9pt), size: (60%, 30%))

从以上代码片段中标记文本输出的文字颜色可以看到，花括号包裹的每个代码块、方括号包裹没个标记块都有属于自己的作用域。外层标记模式设置了蓝色字体，而最内层代码块设置了绿色字体，但是超出作用域后就失效了，只在当前作用域生效，这也是样式属性的特点。外层作用域的设置影响内层，反过来不行。另外，set page 规则属于布局，会影响到后续的内容的页面布局，可以导致同一块内容被打断分成多页。同样，set page 也是受作用域约束的，离开定义时的作用域，后续内容的页面布局就会恢复。与作用域相关的一个重要概念就是上下文（@state_machine），它是 Typst 系统的状态数据管家。这里给出一个简单的例子，展示上下文在供应状态数据方面的作用。代码中使用 context 前缀，这种形式称为上下文表达式（context expression），其内部就可以使用那些用来查询状态数据的脚本，比如获取页码计数、获取当前位置对象等等：

#example(`
#context [
  I am located at #here().position() \
  Current page number is #counter(page).get() \
  #let mayempty = (1,2,3,4).filter(h => h > 2)
  #if mayempty.len() == 0{
      [Array is empty] 
    } else { 
      [Array is #mayempty \ ] 
      [All is above 3? #mayempty.all(h => h > 3) \ ]
      [Any one is above 3? #mayempty.any(h => h > 3) \ ]
    }
]
`, fontsize: (9pt, 9pt), size: (70%, 35%), dx: 3em)

Typst 是文档默认模式是标记编程语言，_markup language_，直接用下划线包裹文字（文字可以含有空格）就可以添加斜体效果，本质是在调用 *`#emph`* 函数，让当前文字变为斜体。这里特地给 emph 前缀了 `#` 符号就是强调这是一个可以执行的代码。这个语义标记对英文等拉丁字母很自然，有英文字体对应的原生斜体。但对汉字会直接应用“倾斜变形”来达到斜体效果，也就是 skew 倾斜变形，这一点与英文原生斜体不同。

中文字体通常不会自带斜体字形，这和汉字与西文的底层设计逻辑有关。拉丁文符号简单，字符集极小，而中日韩字库符号数量庞大，不适宜对各个符号单独设计斜体。更重要的是方块字本身无斜体的概念，汉字从篆书、隶书、楷书到行书，整体上重心线是垂直的，平正是结构的基础。设计难度极大，简单粗暴地让汉字倾斜，会导致结构松散甚至坍塌。因为很多汉字左右空间不对称，强行倾斜很难保持美观。Typst 默认为方块字生成的是伪斜体。在西文中，斜体（Italic）是一种独立设计的字体风格，有专门的 timesi.ttf 等字体文件来支持。由一种字体衍生出来的这些差异化形式，统称为变形字体（Variant Fonts）。

对于排版中的方块字斜体需求，应该考虑用其他字体代替，使用楷体等字体来体现强调。这在中文书籍排版中非常常见，既避免了生硬的倾斜，又保留了视觉区分度。如果接受变形，坚持要倾斜效果，可以用 *\#skew(ax: -12deg)[...]* 命令手动控制变形角度，圆括号向命令提供参数，方括号填文字内容（本身 content 也是参数的一种）。比如使用正角#box(skew(ax: 12deg)[*反向倾斜*])。需要注意的是，*\#skew* 属于 block 内容，默认会换行显示内容，可以使用 _\#box(skew)_ 包裹避免换行。

同理，粗体 *`Bold`* 使用星号包裹文字，对应调用的是 *\#strong* 函数，`*Bold*` 等价于 \#strong[Bold]。这个规则同样适用于汉字：方块字（汉字）也会被加粗，但和斜体一样，大多数中文字体并没有原生设计的粗体字形文件，因此 Typst 默认会使用伪粗体来实现效果。具体效果取决于当前设置的字体，Microsoft YaHei 字体会对中文提供较好的粗体效果，应为它提供完整的衍生字体文件。

以下表格是 LaTeX 到 Typst 的功能对照：

#table(
  columns: 3, stroke: none,
  table.header[Element][LaTeX][Typst],//[See],
  table.hline(),
  [Strong emphasis], [`\textbf{strong}`],         [`[*strong*]`],
  [Emphasis],        [`\emph{emphasis}`],         [`[_emphasis_]`],
  [Link],            [`\url{https://typst.app}`], [`[https://typst.app/]`],
  [Label],           [`\label{intro}`],           [`[<intro>]`],
  [Reference],       [`\ref{intro}`],             [`[@intro]`],
  [Citation],        [`\cite{intro}`],            [`[@intro]`],
  [Monospace],       [`\texttt{mono}`],           [`text` or `mono` functions],
  [Code],            [`lstlisting` env.],         [``` [`print(f"{x}")`]```],
  [Verbatim],        [`verbatim` env.],           [``` [`#typst-code()`]```],
  [Bullet list],     [`itemize` env.],            [`[- List]`],
  [Numbered list],   [`enumerate` env.],          [`[+ List]`],
  [Term list],       [`description` env.],        [`[/ Term: List]`],
  [Figure],          [`figure` env.],             [`figure` function],
  [Table],           [`table` env.],              [`table` function],
  [Equation],        [`$x$`, `align` / `equation` env.], [`[$x$]`, `[$ x = y $]`],
)

Typst 支持三种列表，无序列表（Bullet list）和编号列表（Numbered list） 和 Markdump 兼容，分别使用符号、加号作为前缀。第三种是术语列表（Term list），使用斜杠开头，配合使用冒号作为术语与解释文本的分割符号：`/ term: description`，描述内容可以同行编写，也可以跨行。渲染效果类等价 HTML 的 `<dl><dt><dd>`。术语定义列表适合在文档里解释参数、术语、符号含义，也是 CeTZ 这类 API 文档里常用的列表格式。

Verbatim 即“原样显示”功能，使用反引号包裹那些带有命令（`#`）的内容，可以避免命令被解析，而是按字符原样输出，内容可以包含空格。而反引号本身需要使用三连反引号包裹（内插空格），比如 ``` `#link("url")[text]` ```。三连反引号 #raw("```") 可以使用 \#raw 命令输出，这个命令类似于 AsciiDoc 中的 pass:[] 或者三连的 +++ 直通宏符号。但是 raw 本身还意味着“使用等宽字体”，对比以下文本与渲染效果，可以看到第二行是等宽字体效果：

#table(
  columns: 3, stroke: none,
  table.header[Element][][Typst render],//[See],
  table.hline(),
  [`#link("https://typst.app/")[https://typst.app/]`], [➜], [#link("https://typst.app/")[https://typst.app/]],
  [`#link("https://typst.app/", raw("https://typst.app/"))`], [➜], [#link("https://typst.app/", raw("https://typst.app/"))]
)

在 Typst 中，硬空格（Non-breaking Space）用于防止该位置发生换行。通常指的是不间断空格，与普通空格（会被视为允许换行的位置）不同，Typst 提供了几种方式来插入这种不间断的空格。

+ 使用 ~ 符号（最常用），这是 Typst 里最简洁、最标准的写法，它表示一个不间断空格。
+ 使用 \#h(0pt) 函数，插入一个宽度为 0pt 的水平间距来实现粘合效果，这其实是一个更底层的技巧。
+ 使用 \#set text (spacing: ...) 进行全局控制，这会改变所有默认空格的换行行为，请谨慎使用。

一个弹性水平间距（flexible horizontal space）使用 \#h(1fr) 表示，它的核心作用是将当前行中剩余的水平空间，按照 1fr 的比例进行分配。1fr 表示“1 份可用空间”。fr 是分数（fraction）的缩写，是 Typst 中用于弹性布局的单位。它表示“占可用空间的比例”，而不是一个固定的长度（如 pt 或 cm）。还有 \#h(auto) 表示最小可用空间，只占据确保内容不重叠的最小空间。

与硬空格对应的硬断行，强制换行符（Line Break）通过 \（反斜杠）或 \#linebreak() 函数来实现。与 \#colbreak() 用于分栏不同，它们控制的是行级别的断行。为了更清晰地理解各种 break 功能，以下罗列了 Typst 中几个相关的命令：

```
  命令                作用效果
  __________________________________________________________
  #break              强制打断循环结构（for, while）
  #linebreak() or \   强制换行，在段落内手动分行，依然在同一段落
  #parbreak()         开始新段落，相当于输入一个空行，有段落间距
  #pagebreak()        强制分页，开始新的一页
  #colbreak()         强制分栏，在多栏布局中将后续内容移到下一栏
```

与强制断行、断栏、断页相反的需求是避免元素出现自动处理的这些情形，Typst 里的 table、grid 的单元格和 block 都支持 breakable 属性，设置布尔值来控制是否允许被断开。默认 table 元素允许跨页断开，设置 \#block(breakable: false) 这样的配置来避免。把任何不想要被打断的内容放在这个 block 里可以强制保持为一个整体，避免被切割到两页。

分页函数提供多种功能，弱分页 `#pagebreak(weak: true)` 用来避免多余空白页，仅当当前不在页面开头时才插入分页符，默认 false。奇偶分页 `#pagebreak(to: "odd" | "even")` 通常用来给书籍章节设置规整的页码，不符合的页码会插入一个空白奇数或偶数页，然后再跳转到下一个符合的奇偶数页码。这在双面打印中很重要，跳到下一个奇偶数页，通常用于每章的开始。

Typst 不是 LaTeX 的完全替代品，它是抛弃历史包袱开拓者，那么数学语言表达是如何实现的呢？这意味着它处理数学的方式，不是去兼容 LaTeX 的宏，而是建立了一套更现代、更简洁、且与自身脚本语言深度融合的数学表达体系。比如 \\LaTeX 宏在 TeX 环境中会被渲染成 Logo 图案，但是 Typst 中没有此功能。命令语法也不像 LaTeX 那样需要写成 \\frac{1 + (a+b)}{5} 这样带斜杠开头的格式。Typst 数学语言使用 \$ 符号包裹，\$frac(1 + (a+b), 5)\$ 这里 frac 就是一个数学函数调用，不需要斜杠前缀。如果首尾各加一个空格则表示块级公式，这是 Typst 用来区分行内公式和块级公式的唯一方式（#raw("\$...\$ vs. \$ ... \$")）。这种方式的好处是简洁统一，不需要像 LaTeX 那样额外记忆的块公式环境命令 \\[ ... \\]，只需要在公式前后加一个空格，就能控制其显示方式。为了获得对分数更精细的控制，你也可以使用 \#math.equation 命令，通常不需要直接使用它。公式对齐方式则和 LaTeX 类似，使用 & 符号。

以下两种写法等价，无论使用哪种方式生成公式，你都可以在公式后添加一个标签 \<label>，以便在正文中引用它，使用 \@label 语法引用标签（@eq_a），就像其它标签的交叉引用一样 (Reference & Citation)。使用 numbering: none 复位公式编号。

#example(`
#math.equation(block: true, numbering: "(1)", $a^2 + b^2 = c^2$)

#set math.equation(numbering: "(1)")
$ a^2 + b^2 = c^2 $           <eq_a>
`, fontsize: (9pt, 9pt), size: (79%, 25%))

Typst 中使用的同一个名词，它可以因为在文档中不同上下文的而指代不同的东西。就以“标签”一词为例，一个是关于标签位置信息（打标签和引用标签），另一个是关于标签内容或样式。以上公式这里打的标签是目的是用于来关联其所在位置，可以用 \@ 引用那些在尖括号中定义的标签，`@label` ➜ `<label>`，这样就会在引用位置插入一个超链接，用户点击链接就可以直接跳转到标签所在位置。“标签”的另一层意思是类似 HTML 中的标签元素概念，是文档中的一个结构，是元素统称之中的一种。可以使用 \#show 规则配合 label 函数来给打标签的内容设置样式。这种形式成为 show rule，也就是样式规则，这里的规则就 label，它也是选择器的一个种形式。在表达式上来看，这是两个等价的标签：`<a>` 和  `#label("a")`，前者是 Markup Mode 的形式，后者是 Code Mode 的形式。以下代码片段中通过 \#show label 设置文本样式，就是给打了标签的内容设置样式。

#example(```
#show        <a>: set text(blue)
#show label("b"): set text(red)

To be blue <a>

*To be red* #label("b")

// Equivalent to `#heading[To be blue] <a>`.
To be blue <a>

// Equivalent to `#heading[To be red #label("b")]`.
To be red #label("b")
```, size:(60%, 30%))

后续的 Typst State Machine 一章节中还有更细致的 set / show 讲解，可以直接跳转查看 #ref(<set_show_rules>, form:"page")。


Typst 提供了一个 `std` 全局命名空间（Standard Library），用于访问文档中一切有效对象。它可以解决符号遮蔽（shadowed）问题，那些在顶层被同名符号掩盖的全局对象，只能通过 `std` 来访问。

#example(`
  #let text = text("shadowed text")
  #text \
  #std.text("never shadowed text")
`, fontsize: (9pt, 9pt), size: (60%, 30%))

#let syntax = link("https://typst.app/docs/reference/syntax/")[Typst Scripting Syntax]

#syntax 文档给出了 Typst 三种模式的功能参考表，包括了常用的 Markup 表达式、数学公式基本用法和基本的脚本表达形式。这里重新整理放在一起，并对 Code snippet 部分添加了 `#{}` 代码块包裹，以便可以正确高亮渲染。 <Scripting_Syntax>

#[
#set text(size: 9.15pt)
````typ
Markup snippet     example                Math snippet            example
_________________  _____________________  ______________________  ___________________
Paragraph break    Blank line             Inline math             $x^2$
Strong emphasis    *strong*               Block-level math        $ x^2 $
Emphasis           _emphasis_             Bottom attachment       $x_1$
Raw text           ``` [`print(1)`]```    Top attachment          $x^2$
Link               https://typst.app/     Fraction                $1 + (a+b)/5$
Label              <intro>                Line break              $x \ y$
Reference          @intro                 Alignment point         $x &= 2 \ &= 3$
Heading            = Heading              Variable access         $#x$, $pi$
Bullet list        - item                 Field access            $arrow.r.long$
Numbered list      + item                 Implied multiplication  $x y$
Term list          / Term: description    Symbol shorthand        $->$, $!=$
Math               $x^2$                  Text/string in math     $a "is natural"$
Line break         \                      Math function call      $floor(x)$
Smart quote        'single' or "double"   Code expression         $#rect(width: 1cm)$
Symbol shorthand   ~, ---                 Character escape        $x\^2$
Character escape   Tweet at us \#ad       Comment                 $/* comment */$
Code expression    #rect(width: 1cm)
Code block         #{rect(width: 1cm)}
Comment            /* block */,  // line

Code snippet        example            Code snippet              example
__________________  _________________  ________________________  ______________________
None                none               Code block                #{ let x = 1; x + 2 }
Auto                auto               Parenthesized expression  #{(1 + 2)}
Boolean             false, true        Function call             #{min(x, y)}
Integer             10, 0xff           Argument spreading        #{min(..nums)}
Floating-point num  3.14, 1e5          Unnamed function          #{(x, y) => x + y}
Length              2pt, 3mm, 1em, ..  Let binding               #{let x = 1}
Angle               90deg, 1rad        Named function            #{let f(x) = 2 * x}
Fraction            2fr                Set rule                  #{set text(14pt)}
Ratio               50%                Set-if rule               #{set text(..) if ..}
String              "hello"            Show-set rule           #{show heading: set block(..)}
Label               <intro>            Show rule with function   #{show raw: it => {..}}
Math                $x^2$              Show-everything rule      #{show: template}
Raw text            `print(1)`         Context expression        #{context text.lang}
Variable access     x                  Conditional               #{if x == 1 {..} else {..}}
Content block       [*Hello*]          For loop                  #{for x in (1, 2, 3) {..}}
Array               (1, 2, 3)          While loop                #{while x < 10 {..}}
Dictionary          (a: "hi", b: 2)    Loop control flow         #{break, continue}
Unary operator      -x                 Return from function      #{return x}
Binary operator     x + y              Include module            #{include "bar.typ"}
Assignment          x = 1              Import module             #{import "bar.typ"}
Field access        x.y                Import items from module  #{import "bar.typ": a, b, c}
Method call         x.flatten()        Comment                   #{/* block */, // line}
````
]

#WARN[本小节配图曾因 Git 数据仓库管理缺陷导致的数据灾难而丢失，以上是重新制作的 Typst 示意图，与原始的版本完全不一样了。

2026/10/4 - 将此文档放置数个星期后（这段时间在玩缺氧 U59 版本），再因为数学函数分类内容需要修改 Teach-Myself-The-Math.typ 文档，发现它竟然从 Git 数据系统中丢失了！这是我使用 Git 以来从未有过的现象。是什么原因导致 Git stage 或工作区内容丢失的呢？是磁盘损坏吗？似乎不是，因为 Git log 还可以看到以往提交的数据。难道“被”执行过 git unstage？尝试用 git fsck --lost-found 恢复遗失文件，竟然在 lost-found 数据目录中的碎片文件中找到了丢失的部分文档，还包括其它未被我察觉的文档丢失，其中有 `The C# Programming Language`（转换自 CHM 格式）、`C#_12_in_a_Nutshell.adoc`、Design_Patterns.adoc、The_Timeless_Way_of_Building.adoc 以及正在处理中的 General-Summary-of-Interplanetary-Navigation.typ《星际航行概论》等等重要的编程语言或其它教材。其中还包括一部分以及更新过的旧版文档（并非丢失）。总之，丢失数据均是近期 stage 内容，是否还有其它数据损失暂且未知。不过，想必，那一批 staged 的修改必然是以及损失掉了，比如配图脚本 typst_modes.typ 和 typst_architecture.typ 就是其中丢失文件。

通过 git add 暂存起来的文档即使后来 unstage 或删除了，Git 的底层对象数据库里通常还留着它的副本（默认保留约两周）。Git 扫描所有这些悬空（dangling）的对象并转存到 .git/lost-found/other/ 目录，很可能就能包含丢失的那些文件 。Git 有一个后台自动运行的 git gc --auto 机制。它的设计初衷是清理仓库里的“垃圾”，但它有一个很隐蔽的风险：只被 git add 到暂存区、但从未被提交（commit）过的文件，如果长时间没有新操作，可能会被当作“悬空对象”清理掉。Git 默认会保护新对象约 2 周（14天）。如果文档是在 stage 后放置了数个星期，刚好超过了保护期，gc 就可能在一次自动运行中把它们清除了。让人不理解的是为何工作区对应的文件也丢失了！有几个命令会同时清理工作区文件，而你未必意识到它们被触发了，也有可能被恶意代码调用：

- `git clean -f / -fd` 会递归删除所有未被 Git 追踪的文件（包括 stage 中没 commit 的文档，一旦被 unstage 或 gc 清理了索引，它们在工作区就变成了“未追踪”状态）。如果某个脚本或 IDE 插件后台执行了 git clean，工作区文件就会直接消失。
- `git reset --hard` 这个命令会同时重置暂存区和工作区。如果执行时当前分支的 HEAD 没有你新 add 的文件，工作区的那些文件就会被直接删除。
- `git stash` 的副作用：旧版本的 git stash 在某些情况下会执行 reset --hard，而且默认不会保存未追踪的文件。如果你的文件在 stash 之前就已经处于未追踪状态，stash 过程可能会把它顺带删掉。
]


== Page Setup

对于出版物的排版，首先是需要设置页面信息和基本的字体，这些基本配置包括：

+ 指定纸张类型和边距调整 (Customize Margins)
+ 设置页眉与页脚 (Headers And Footers)
+ 设置页码编号 (Page Numbering)
+ 整个文档或局部设置页面分栏 (Columns)，使用 \#colbreak() 手动分栏调整。

// #pagebreak(weak: true)

// #[#columns(2)[ ]]

#{
  figure(
  rect(inset: 8pt, fill: rgb("#ff6136"),
    rect(inset: 8pt, fill: rgb("#2ecc40"),
      rect(width: 140pt, height: 220pt, fill: white, 
        align(center+horizon)[
          Paper Content Legend:
          #place(top)[#rect(fill: color.silver, width: 100%)]
          #place(bottom)[#rect(fill:blue, width: 100%)]
          #move(dx:-5em)[
          #rect(fill: rgb("#ff6136"), place(dx: 1em, dy:-0.5em)[ bleeding area (unvisible)]) 
          #rect(fill: rgb("#2ecc40"), place(dx: 1em, dy:-0.5em)[ margin area ]) 
          #rect(fill: color.silver, place(dx: 1em, dy:-0.5em)[ Header of page ]) 
          #rect(fill: blue, place(dx: 1em, dy:-0.5em)[ Footer of page ]) 
          ]])
    )
  ),
  caption: [Simple Paper Model]
  )
}

纸张类型定义是每个分页文档的首要配置，然后是边距调整 (Customize Margins)，这两者通过 page 函数的 paper 和 margin 属性来设置。纸张只需要将按需要指定纸张尺寸规格名称即可，如果 Typst 内置的大量标准格式都不合式，那么就自定义纸张尺寸，直接设置 width 和 height 属性。

在书籍排版中还有几个概念和边距控制是密切关联的，包括：binding 装订，flipped (翻转)，margin (边距)，bleed (出血)。页面翻转决定了纸张本身的物理方向，flipped: true | *false* 对应两种朝向：横向（Landscape）和竖向（Portrait）。边距定义了页面内容的安全区域，确保文字和重要图形不会被裁切或装订时遮挡。边距的控制通过 margin 属性，其可以的数据类型可以是：auto / relative / dictionary。默认值是自动边距，具体值为 2.5/21 的纸张大小，对于 A4 纸张来说，就是 2.5cm 边距。第二种是使用单个长度值，10% 或者 10pt 这样的值都可以。最后，通过字典对象来精细设置边距，可用属性如下，与出血可用字段同样。

#table(
  columns: 2, stroke: none,
  table.header()[Fields][Notes],
  table.hline(),
  [top],     [控制顶部边距],
  [right],   [控制右边距],
  [bottom],  [控制底部边距],
  [left],    [控制左边距],
  [inside],  [控制装订轴内部边距（inner side）],
  [outside], [控制装订轴外部边距（outer side）],
  [x],       [同时控制左右边距（horizontal margins）],
  [y],       [同时控制顶部、底部边距（vertical margins）],
  [rest],    [控制其它所有未在字典中显式设置的边距属性，不包括内外边距属性],
)

装订中通常称 inner 内侧为装订侧，outer 外侧为翻口侧。在 Typst 中，通过 page 函数的 margin / binding 参数配合设置。装订属性是一个逻辑开关，主要影响 margin 中 inside 和 outside 的解释。装订设置 binding: "left" | "right" 来确定页面内容的朝向和对称轴，默认值 auto 会根据文字阅读方向自动选择这两者其中之一。默认的从左到右的文字布局，装订轴就是左侧，就是 page 设置后一个页面的左侧（再下一个页面就是右侧）。出血属于专业印刷品的设置，定义了页面内容的延伸区域，确保印刷品在裁切后，背景或图像能够覆盖到页面边缘，不留白边。这是额外提供的可被裁剪的余量区域，目的为了保证纸张经过裁剪工序后，页码内容能正确地与纸张边缘对齐。换句话说，出血设置就是为了保证非打印内容出血在最终装订好的书籍页面中。出血区就是裁床刀刃下落的区域，这个区域在 Typst 预览图中不可见，因为是超出页面纸张尺寸的区域，编辑书籍内容时需要保证内容铺满出血区，如果未铺满，那么裁床就可能因为误差刚好落到出血区外侧，而导致出血设置失效。根据印刷厂要求，一般 bleed 设置在 2-5mm 范围。

此外，还可对段落、文字做默认统一设置，比如段落间距、文字行距、首行缩进（首段落特别处理），这是附加的页面布局配置内容。

  ```typ
  #set page(paper: "a5")
  #set page(margin: ( top: 3cm, bottom: 2cm, x: 1.5cm, ))
  #set text(font: "Microsoft YaHei")
  #set text(font: "Simsun", size: 0.875em)
  #set par( first-line-indent: 0em, 
            leading: 0.835em, // Line height
            spacing: 1.57em,  // paragraph spacing
            first-line-indent: ( amount: 1.5em, all: true ),
  )
  ```

#TIP[注意了，em 是相对单位，相对于正文字体 100% = 1em。也就是说，多条 `#set text(size: 0.875em)` 指令的效果可以叠加，每次叠加将导致字号按照比例调整。]

设置页眉与页脚 (Headers And Footers) 也一样需要通过 page 函数，分别对应 header 和 footer 属性，根据需要来选择需要在页面什么位置来添加内容。以下代码片段自动在页眉上添加当前页面归属的标题和固定的文档名称（书籍标题等）。其中的逻辑是：使用 `here()` 在当前上下文中查询当前页眉的位置，这个 Location 对象包含了页码信息，通过与 `query()` 查询到的标题（二级标题）对象的页码进行比较，就可以找到当前页眉最近的一个二级标题（往前面的页面找），让后将这个标题的文本（heading body）打印在页眉上。其中的 `counter(page)` 是一个状态对象——一个对页面计数的计数器。计数通过 `get()` 方法获取一个包含目标值的数组，对于页面计数器就是一个包含页码的数组（尽管，只有一个页码）。

  ```typ
  #set page(header: context {
    let headings = query(heading.where(level: 2))
    let pos = here()
    if counter(page).get().first() < 2 { return }
    let current-heading = headings
      .filter(h => h.location().page() <= pos.page())
      .last()
    let title = current-heading.body
    [
      _ #title _
      #h(1fr)
      Typst Step by Step for Publisher
    ]
    })
  ```

这里有个小问题，就是编辑文档内容时，可能在文档开头添加内容，而且没有相应的二级标题。代码逻辑中的 `counter(page).get().first()` 这个条件引发问题：当前页面的前面没有二级标题，所以 `filter` 方法过滤到 0 个对象，导致后续的 `last` 出错，错误提示会是：array is empty。

以下改进的页眉页脚处理程序，避免因为当前页码到文档开头之间缺失标题而导致 headings 过滤不到有效的标题元素，进而导致后续的函数调用（last / first）失败。通过给正式内容的首个标题添加标签（`<started>`），并且依此标签作为参照系，此标签标记“前面无二级标题”。还可以使用数组提供的 any / all 预先判断其中的标题对象是否有有一个或者所有都符合条件，然后再作处理。

  ```typ
  #set page(header: context {
    let headings = query(heading.where(level: 2))
    if counter(page).get().first() < 2 { return }
    let thispage = here().page()
    let started  = locate(<started>).page()
    if thispage < started { return [Table of Contents]}
    let current-heading = headings
      .filter(h => h.location().page() <= thispage)
      .last()
    let title = current-heading.body
    [
      _ #title _ #h(1fr) Typst Step by Step for Publisher
    ]
  })
  ```

对于 PDF 等格式的电子文档，还可以往页眉、页脚加注更丰富的功能，包括方便读者查询内容的目录跳转功能。以下这个页脚配置就可以设置具有两级跳转功能的“面包屑”导航，点击相应。如果需要对文档局部进行细调，可以配合标签作为区间标记，比如在某个标签（假设为 `<api>` ）后，更改页脚的内容结构，那么就可以使用 `locate(<api>).page()` 这样的表达式获取目标页码信息，再来区分处理。

```typ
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
    let breadcrumb = parts.join(" ➜ ")

    let footer = {if calc.odd(thispage) [
        #(breadcrumb) #strong[第 #thispage 页] #h(1fr) 
      ] else [
        #h(1fr) #strong[第 #thispage 页] #(breadcrumb)
      ]
    }
    if thispage > 1 [#text(fill: gray)[ #footer ]]
    
    if thispage == 1 [此页脚面包屑由 #link("https://space.bilibili.com/202364884")[Jeango] 烘焙炉产出]
})
```

设置页码编号 (Page Numbering) 本身就是确定页码信息通过何种编码呈现出来，通常在页媚页脚中显示。这里选择将页码放到页脚中显示，并且根据页码左右对称地放置。页码编号（numbering）设置格式，一般非正文内容，多数书籍都采用非阿拉伯数字的形式编号，比如使用罗马数编号，`numbering: "I."` 这样就可让目录、前言、导读、作者信息等等附加内容的页码就按罗马数字呈现。为目录和正文分别使用两套页码编号，目录部分使用罗马数字编号（如 i, ii, iii），正文部分使用阿拉伯数字编号（如 1, 2, 3）。因为 Typst 默认的页码计数器 counter(page) 不会因为页码布局或页码编号格式变换而改变，它依然会按记录到的页码序数对应编号格式来计算出相应的页码符号（数字的或者字母都可以的）。为了对正文的页码重新计算，就需要在正文开始处对 page 计数器调用 update 方重置页码计数。

  ```typ
  #set page(
    numbering: "I",
    footer: context {
      let p = counter(page).get().first()
      let footer = {if calc.odd(p) [
          #strong[第 #p 页] #h(1fr)
        ] else [
          #h(1fr) #strong[第 #p 页]
        ]
      }
      if p > 1 [#text(size: 10pt, fill: gray)[ #footer ]]
    }
  )

  // reset page counter and switch page numbering format
  #set page(numbering:"1",)
  #counter(page).update(1)
  ```

在页眉、页脚中设置页码时，需要通过 `numbering` 函数来格式化页码，配合 context 读取页码编号设置。编号规则具体如下，它不仅适用与页码（单个编号），还适用与标题（多级编号）。设置 numbering 规则，可以传入一个函数用于自定义编号生成，也可以使用 Typst 预定义的计数符号：

1. 计数规则符号，可用：1, a, A, i, I, α, Α, 一, 壹, あ, い, ア, イ, א, 가, ㄱ, \*, ١, ۱, १, ১, ক, ①, ⓵。这些符号会在具体页码中替换为相应序号的值。
2. 给计数符号添加额外的前缀、后缀符号，只能使用非计数符号，会按原样呈现。
3. 其中 `*` 计数规则按固定顺序循环使用 6 个传统脚注符号（`* † ‡ § ¶ ‖`）。编号前 6 个条目依次用这 6 个符号标号，从第 7 个开始重复这些符号——通常是重复第一个符号 `*`，或按某种叠加、循环规则继续。不同排版系统实现有差异；Typst 的 numbering 对符号模式通常是循环使用这组符号，超过 6 个后重复或双写。这种符号编号通常用于脚注、列表、标记。经典排版里，同一页超过 3–4 个脚注时，用这些符号代替数字，避免和正文数字混淆。

#example2p(```
#set page(numbering: "i",)
#set heading(numbering: "I.A",)
#context { numbering(page.numbering, here().page()) }
#numbering((..nums) => nums.pos()
                      .map(str).join("."), 1, 2, 3,)

= Title 
== Subtitle 
```
)[
iv    \
1.2.3 \

I Title \
I.A Subtitle \
]

```typ
#let unary(..head, last) = "*" * last
#set heading(numbering: unary)
```

整个文档或局部设置页面分栏 (Columns)，使用 \#colbreak() 手动调整。

#rect(
  width: 100%, height: 3.85cm, fill: rgb("#e8f7e5"),
  columns(2, gutter: 4pt)[
  ```typ
  #set page(columns: 2)
  #set columns(gutter: 12pt)
  ```

  In the dimly lit gas station, a solitary taxi stood silently, its yellow paint fading with time. Its windows were dark, its engine idle, and its #colbreak() tires rested on the cold concrete.

  ```typ
  #rect(
    width: 6cm, height: 3.85cm, 
    fill: rgb("#e8f7e5"),
    columns(2, gutter: 12pt){[
      ....
    ] )
  ```
  ]
)

Typst 中实现分栏布局，主要通过 columns 和 grid 这两个核心的布局元素来完成，它们各自适用于不同的场景。使用 columns 实现文字分栏，如文字、段落等等分割为多个等宽的列，并让内容在列间流动。只需要在容器元素中设置 columns 属性，或直接使用 columns 函数，并将内容放在其 body 参数中，文字内容会自动依次填满各列，前面的填满后再流向下一列，或者通过 \#colbreak 主动打断当前列。支持分栏的布局容器包括 page / table / grid 三种，其它容器中对内容分栏就需要调用 columns 函数。Grid 是网格布局，将矩形区域按 columns 属性指定划分列，内容可以直接通过数组扩展（Spreading）为网格提供填充内容，也可以显示使用 \#grid.cell 命令创建自定义格子，这样可以通过设置 colspan / rowspan 参数来实现多格子跨越的定制内容。

将这些配置命令放在文档开头，作为默认值。在编写文档内容时，还可以使用 *\#show* 对特定元素应用不同字体，可以精准地为特定元素（如标题、引用、代码块）指定字体。Set 和 show 是一对配合使用的用于修改样式规则的命令 (#link("https://typst.app/docs/reference/styling/")[Set rules, Show rules])。比如在 AsciiArt 图案处理中，需要设置等宽字体，就可以像以下这样是 \#show raw 命令给代码块指定字体。注意 \#set text设置的字体不会对代码块生效，代码块有自己的字体设置机制，它使用的是 raw 元素的 font 参数，而不是全局的 text 设置。

```
#show raw: set text(font: "Consolas")
▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
▒                              ┌───┬───┐      ┌───┬───┐            ▒
▒                            ┌─┤ a │ b │~~~~~>│ A │ B ├~~~~>  ...  ▒
▒                            │ └───┴───┘      └───┴───┘            ▒
▒                            │         Thread 1                    ▒
▒ ┌───┬───┬───┬───┬───┬───┐  │ ┌───┬───┐      ┌───┬───┐            ▒
▒ │ a │ b │ c │ d │ e │ f ├──┼─┤ c │ d │~~~~~>│ C │ D ├~~~~>  ...  ▒
▒ └───┴───┴───┴───┴───┴───┘^ │ └───┴───┘      └───┴───┘            ▒
▒                          │ │         Thread 2                    ▒
▒                          │ │ ┌───┬───┐      ┌───┬───┐            ▒
▒                          │ └─┤ e │ f │~~~~~>│ E │ F ├~~~~>  ...  ▒
▒                          │   └───┴───┘      └───┴───┘            ▒
▒                          │           Thread 3                    ▒
▒ "abcdef" .AsParallel().Select (c => char.ToUpper(c)).ForAll(...) ▒
▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒
```

类似的，还可以通过 \#show 修改其它对象显示属性，比如所有三级标题使用黑体：

```typ
#show heading.where(level: 3): set text(font: "Noto Sans SC", weight: "bold")
```

另外，show 规则比 set 更为强大，它其中有一条是处理所有元素，可以完全重写所有元素的呈现方式的规则，也就是不提供选择器的情形。它可以用来给文档设置模板，甚至可以用其他元素来替换原始元素。

#example(`
#let template(body) = {
  set text(fill: color.blue)
  [#body]
}

Show rule 比 set rule 规则更为强大，它可以完全风格化所有元素，
甚至可以用其他元素来替换它，这里仅仅用来#show : template
套一层文字变色模板。参考这里 #link(<set_show_rules>)[
⟨#ref(<set_show_rules>, form: "page")⟩]。
`, fontsize: (9pt, 8.8pt), size: (71%, 28%))

Typst 的编号是自动的，可以通过修改 heading / enum 的 numbering 参数来影响全局的标题、有序列表编号，这两个属性设置的是编号的格式，可以提供序数和分隔符的组合。Typst 会根据传入的格式字符串，解析出其中对应各级标题或列表项目适用的序数符号，同时处理的各级编号附带的分隔符。定义一级标题时使用 = 符号作为行首个字符，后跟用空格分隔的标题名称，每增加一个 = 表示标题级别（深度）增加一级。

#example(`
#set heading(numbering: "一、1.a.i")

=== Level 3
==== Level 4

#set enum(numbering: "I、1.a.i")

+ Level 1
 + Level 2
  + Level 3
   + Level 4
`, fontsize: (9pt, 9pt), size: (70%, 25%))


Typst 按照上下文对象（Context）来管理状态数据，可以用来获取文档中依赖当前位置的信息，比如当前页码、总页数、标题编号，或者某个元素在页面上的确切位置。比如查询文本使用的字体 `#context text.font`。

“一次性修改” (One-off modifications) 是一个重要的 \#page 作为函数的排版技巧，它的作用是：在当前位置创建一个新的页面（或一系列页面），并仅在这些页面上应用你指定的临时设置，而不影响文档其他部分的页面设置。\#page 在这里被作为函数（而非设置规则）使用。调用结束后，排版引擎会自动恢复到 \#set page 定义的全局设置。这种方法非常适合处理以下情况：

+ 横向（Landscape）插入大表格：\#page(flipped: true)[省略参数保持页面为竖向]
+ 修改特定页标题页的边距：\#page(margin: (top: 2cm, bottom: 2cm))[临时变更边距]
+ 为特定页面增加分栏：\#page(columns: 2)[两栏布局中的内容]
+ 去除临时页的页眉/页脚：\#page(header: none, footer: none)[页面不含页眉页脚]

```typ
#page(flipped: true)[
  = Multiplication table

  #table(
    columns: 5 * (1fr,),
    ..for x in range(1, 10) {
      for y in range(1, 6) {
        (str(x*y),)
      }
    }
  )
]
```

最后，介绍标准库 Layout 中提供的两个与布局尺寸计算相关的函数。其中，布局函数 `layout` 用来获取当前位置的父容器的尺寸。测量函数 `measure` 是在上下文内部使用，测量具体内容的实际尺寸的函数，它不是用来测量页面尺寸的。测量逻辑是在一个默认为无限空间中测量，当你写 block(width: 100%, height: 100%) 时，看起来它好像也会成为一个无限大的尺寸，但是 100% 的宽度会被解析为尽可能宽尽可能高，而但实际上它没有参考系，所以宽度为 0 或无限。代码片段中使用相对长度的那一行最后将得到为 0 尺寸。

#example(```typ
#context measure(      lorem(100), width: 400pt  ) \
#context measure(block(lorem(100), width: 400pt) ) \
#context measure(block(lorem(100), width: 1%, height: 1%)) 
```, fontsize: (9pt, 8pt), size: (auto, auto), dx:3.5em,)

标准库源代码 /layout/page.rs 定义了完整的纸张尺寸数据。包括 page.margin == auto 时具体取值为 2.5/21 倍的比例关系。一些代码以简化的过程来计算纸张类型，页面大小的关系简略为 pagesize = margin + layoutsize。忽略一些影响因素，比如页眉和页脚占据的空间并不算在内容区域 (layoutsize)，而是位于页面的上、下边距之中。因此在精确计算页面内部可用高度时需要额外考虑。Typst 的源码实现来看，页面尺寸的构成比简单的加减更复杂，更像是一个组合模型。页面总尺寸 (pagesize) 由 PageElem 的 width 和 height 字段决定，则默认为 Paper::A4 的尺寸。内容区域 (layoutsize) 为页面总尺寸减去四周边距 (margin) 后剩余的区域，是页面主体内容（如正文、标题等）放置的空间。边距 (margin) 定义内容区域距页面边缘的距离，当设置为 auto 时，会通过计算 $(2.5 / 21.0) * min("page_width", "page_height")$ 自动生成默认边距，这也是 A4 纸得到 2.5cm 边距的由来。

以下用 Layout 库提供的布局函数 `layout` 与测量函数 `measure` 来实现一个测算纸张名称的函数：

#example(```typ
// #set page(margin: 0pt) or calculate margin
#let papername = layout(size => {
  let (width:w, height:h) = size
  let ISO-216-A-Series = (
    A0: (841.0mm, 1189.0mm, "a0"), A1: (594.0mm,  841.0mm, "a1"),
    A2: (420.0mm,  594.0mm, "a2"), A3: (297.0mm,  420.0mm, "a3"),
    A4: (210.0mm,  297.0mm, "a4"), A5: (148.0mm,  210.0mm, "a5"),
    A6: (105.0mm,  148.0mm, "a6"), A7: ( 74.0mm,  105.0mm, "a7"),
    A8: ( 52.0mm,   74.0mm, "a8"), A9: ( 37.0mm,   52.0mm, "a9"),
    A10:( 26.0mm,   37.0mm, "a10"),A11:( 18.0mm,   26.0mm, "a11"),
  )

  let rate = 2.5/21 * 2
  let error = 5.7%

  let margin = if page.margin == auto {
    (width:size.width * rate, height: size.height * rate, )
  } else {
    let dim = (top:0pt, right:0pt, bottom:0pt, left:0pt )
    for (key, va) in page.margin {
      let tv = if key in ("left","right"){ w } else { h }
      dim.at(key) = if type(va) == relative { 
        va.length + va.ratio * tv } else { va }
    }
    let (top:t, bottom:b, left:l, right:r) = dim
    (x:l+r, y: t+b, ..dim)
  }
  let (x:mw, y:mh) = margin

  for (paper, value) in ISO-216-A-Series {
    [#paper #value \ ]
    if calc.abs(w + mw - value.at(0)) < error * value.at(0) { 
       return (name: paper, margin: margin, ..size)
       // or paper; break;
    }
  }
  "Unknown Paper Dimension"
})

#papername
```, fontsize: (10pt, 8pt), size: (100%, 35%), alignment: horizon+right, dy: 0em, dx: 5.1em)


== Visualiz and Figures

使用 \#figure(image("path/to/image")) 为文档添加配图，但是不能通过 image() 函数加载网络图片（URL），当前的 Typst 编译器环境不支持网络访问。使用 caption 属性设置图片标题，对于 HTML 导出，还可以设置 alt 属性（在图片丢失时的替代文本）。

#figure(
  alt: "Star with a blue outline",
  image("./pictures/CNN_Math_Model_Mimics_Neuron.drawio.svg",  width: 80%),
  caption: "CNN_Math_Model_Mimics_Neuron"
)

```typ
#figure(
  alt: "Star with a blue outline",
  image("./pictures/CNN_Math_Model_Mimics_Neuron.drawio.svg",  width: 80%),
  caption: "CNN_Math_Model_Mimics_Neuron"
)
```

图像格式目前支持 "png", "jpg", "gif", "svg", "pdf", "webp"，通过 source 属性指定路径，并且可以使用 read 函数读取原始二进制字节数据，当然也可以通过解码 base64 编码得到的字节数据作为图形数据源。Typst 会自动尝试识别图像格式，但是不见得总是正确。这是就需要正确设置 format 属性来解决。通过原始字节（raw pixel data）数据作为 source 属性值，需要给 format 属性设置一个包含以下字段的字典对象，以解决不能识别图像格式的问题：

- encoding (str) 设置编码以下其中一种图像格式：
+ "rgb8" 不带透明通道的 RGB 全彩色。(red, green, blue) 各个通道 8-bit 深度。
+ "rgba8" 带透明通道的 RGB 全彩色。(red, green, blue, alpha) 各个通道 8-bit 深度。
+ "luma8" 仅存储 8-bit 亮度（Luma）通道，灰度色值范围：0 = 黑色，255 = 白色。
+ "lumaa8" 亮度、透明度双通道格式，[luma, alpha] 每两个值组成一个像素，$2 * 8$-bit。
- width (int): 图像的宽度像素数量。
- height (int): 图像的高度像素数量。

#example(```
#import "@preview/based:0.2.0": base64

// "data:image/gif;base64," + `base64 -w 0 fast-forward.gif` (10x10)
#let b64 = "R0lGODlhCgAKAIABAIAAAP8A/yH5BAEAAAEALAAAAAAKAAoAAAIRjI+pAdcIXoQzPiYvc6t7XwAAOw=="
#import "@preview/based:0.2.0": base64, base32, base16

#let ff(scale : 100%) = box(fill: silver, 
  std.scale(origin: top, scale, image(
  // bytes(range(16).map(x => x * 16)),
  // format: ( encoding: "luma8", width: 4, height: 4, ),
  bytes(base64.decode(b64)),
  format: "gif",
  width: 20pt, height: 20pt,
)))
#ff()
```, fontsize: (10pt, 8pt), size: (100%, 10%))

#let AccessiblePDF = link("https://typst.app/blog/2025/accessible-pdf")[Accessible PDF]

使用 PDF 作为图像时有几点限制，因为 PDF 格式向下兼容，所以导出时的格式版本不能高于导出目标格式。其次，PDF 文件不能设置有密码保护。多页的 PDF 文件只会读取第一页作为图像显示出来。Typst 还不能支持 PDF/A-3 或者 PDF/UA-1 等最新特性的情况下导出多的 PDF 格式作为图像使用，可以通过工具转换到 SVG 格式来解决。PDF Tags 这些用于屏幕阅读器等辅助技术的信息会被丢弃。这些标签构成如同 HTML DOM 层级化标签树，通常以 `<Document>` 标签为根。这些标记数据可以为障碍人士提供明确界定标题、段落、表格、图片等各类内容的信息，并确保它们能被正确理解。Martin Haug 写了一篇 #AccessiblePDF 短文，简单谈了谈文档的可访问性问题。

由于 Typst 本身尚未原生支持文字环绕图片的功能，需要使用 Layout 代码库提供的函数来调整图文排版。当然，社区包是现成的选择，自己实现专用模板也不是很难。其中，wrap-it 和 meander 是两个主流选择。wrap-it 包设计直观，适合快速将图片嵌入文字流中。总的来说，Typst 中不能实现完全的文字环绕图片编排，通过 columns / place / float / grid 和 block 等等布局命令组合来实现布局调整。

#example(`
#import "@preview/wrap-it:0.1.1": wrap-content

#let fig = figure(
  alt: "Star with a blue outline",
  curve(
    stroke: blue,
    curve.move((25pt, 0pt)),
    curve.line((10pt, 50pt)),
    curve.line((50pt, 20pt)),
    curve.line((0pt, 20pt)),
    curve.line((40pt, 50pt)),
    curve.close(),
  ),
)

#let body = lorem(50)
#wrap-content(fig, body)
`, fontsize: (9pt, 9pt), size: (58%, 40%))


社区提供的 pdf-decorating 是一个为 Typst 设计的视觉美化包，它让你可以用更接近 Web 设计的简洁方式来装饰 PDF 文档。它的核心理念是“简洁、灵活、通用”，无需额外图片或图标，就能实现丰富的视觉效果。可以给引用块设置全局装饰风格，提升文档视觉体验，例如让所有引用块左侧带灰色竖线并缩进：

```typ
#import "@preview/pdf-decorating:0.1.0": *
#show: common-mark.with()
#quote(attribution:[来源])[引用内容]

#gm-alert(0)[Prefer Embedded Fonts of Typst CLI]
#gm-alert(1)[to be Fast and Universal]
#gm-alert(2)[and Font Fallback available]
#gm-alert(3)[Symbols by DejaVu Sans Mono]
#gm-alert(4)[so Different from GitHub's]
```

#import "@preview/pdf-decorating:0.1.0": *
#rect(width: 100%, fill: rgb("#ccc3"), columns(5, text(size: 9pt, [
#gm-alert(0)[Prefer Embedded Fonts of Typst CLI] #colbreak()
#gm-alert(1)[to be Fast and Universal]           #colbreak()
#gm-alert(2)[and Font Fallback available]        #colbreak()
#gm-alert(3)[Symbols by DejaVu Sans Mono]        #colbreak()
#gm-alert(4)[so Different from GitHub's]         #colbreak()
])))

#example(`
#import "@preview/pdf-decorating:0.1.0": *
#gm-alert-diy(c:rgb("#2ecc40"), 
  s:text(size:24pt, emoji.apple), 
  k:text(size:1.6em, baseline: -0.5em, "#gm-alert-diy?"))[\
  Prefer Embedded Fonts of Typst CLI to be Fast and Universal and Font Fallback available Symbols by DejaVu Sans Mono so Different from GitHub's Markdown.
  ]
`, fontsize: (9pt, 8pt), size: (60%, 40%))


#link("https://typst.app/docs/reference/visualize/")[Visualize] 图形库提供了多种作图命令：

+ \#*circle*     #h(2.2em) A circle with optional content.
+ \#*color*      #h(2.3em) A color in a specific color space.
+ \#*curve*      #h(2.2em) A curve consisting of movements, lines, and Bézier segments.
+ \#*ellipse*    #h(1.9em) An ellipse with optional content.
+ \#*gradient*   #h(1.1em) A color gradient.
+ \#*image*      #h(2.0em) A raster or vector graphic.
+ \#*line*       #h(2.9em) A line from one point to another.
+ \#*polygon*    #h(1.1em) A closed polygon.
+ \#*rect*       #h(2.9em) A rectangle with optional content.
+ \#*square*     #h(1.8em) A square with optional content.
+ \#*stroke*     #h(1.9em) Defines how to draw a line.
+ \#*tiling*     #h(2.2em) A repeating tiling fill.

使用矩形绘图函数制作美化的图形界面：

#example(`
#let alert(title, body, fill: red) = {
  set text(white)
  set align(center)
  set rect( fill: fill, inset: 8pt, radius: 4pt)
  rect( [*#title:\ #body*], )
}
#let Warning(body) = alert[Warning][ #body ]
#let Info(body) = alert(fill: blue)[Info][ #body ]

#Warning[ Danger is imminent! ]
#Info[ KEEP OFF TRACKS ]
`, fontsize: (9pt, 9pt), size: (65%, 30%), )

使用 \#rect 命令绘制一个铺面页面的矩形，为了恢复页面边距，需要将边距预设绑定到一个变量中以便重复使用：

```typ
#set rect( width: 100%, height: 100%, inset: 4pt, )
#set page(margin: ( top: 0cm, bottom: 0cm, x: 0cm, ))
#rect(fill: aqua.lighten(40%))
```

虽然，可以通过 \#context 查询布局信息，但是不能单独将页面边距等设置作为值赋给全局变量（绑定到变量名称上），变量在离开作用域后就失效了。Typst 中，page 本身不是一个可以访问其 .margin 属性的对象。页边距是通过 \#set page(margin: ...) 设置的，并不存储在可读取的字段中。\#context page.margin 之所以能输出边距信息，是因为它并不是在读取一个存储的变量，而是在查询当前页面上下文的布局信息。

#example(```typ
#context {
  let m = page.margin
  [page maring: #m]
}
```, fontsize: (10pt, 8pt), size: (60%, 30%))

即使没有先设置 \#set rect 矩形边界，\#rect 命令还是会填充一个色块，这是因为 、#rect 在没有指定宽高的情况下，默认会填充其父容器的整个可用空间。因为它是一个块级元素，它仍然会生成一个高度（通常为 0pt，但在某些上下文中可能有一个最小高度），而它的宽度则完全填满了父容器。

#let cetz = link("https://cetz-package.github.io/docs/")[CeTZ]

社区提供有绘图包，比如 #cetz（CeTZ, ein Typst Zeichenpaket）就是一个不错的绘图库，它的 API 设计仿照了 Processing 绘图工具，但是座标系统（coordinates）和锚点（anchors）又仿照了 LaTeX 平台中的 TikZ 绘图库。这是社区目前最主流且更新活跃的绘图库是。它可以说是 Typst 生态里功能最全面、社区最活跃的绘图工具。以下代码片段展示了 CeTZ 的 mark 箭头表达，座标字面量，命名元素座标，锚点座标（可以按线条的百分比定位）等等的功能展示。

#example(```
#import "@preview/cetz:0.5.1"
#cetz.canvas({
  import cetz.draw: *

  set-style(fill: none, stroke: 1.2pt)

  let pts = (a:(-1, -1), b:(2, 1), c:(5, -1), d:(-0.815,1))
  circle(pts.a, radius: .5, name: "a")
  rect(pts.c.map(it => it - 0.5), (rel: (1,1)), name: "b")
  line("a", "b", mark: (start:"<", end:"<"))
  bezier-through(pts.a, pts.b, pts.c, name: "curveth")
  bezier(pts.a, pts.b, pts.c, pts.d, stroke: 1pt+blue, name:"curve")

  for (k, p) in pts {
    circle(p, radius: 0.1, stroke: aqua, fill: blue, name: k)
  }

  line((name:"curve", anchor:"50%"), "c", stroke: 1pt+aqua, mark:(end:">"))
  line((name:"curve", anchor:"79%"), "d", stroke: 1pt+aqua, mark:(end:">"))
  
})
```, size: (100%, 50%), dy: -10.9em)

#let TikZiT = link("https://tikzit.github.io")[TikZiT]
#let Drawio = link("https://www.drawio.com/")[draw.io]
#let BoxySVG = link("https://boxy-svg.com")[Boxy SVG Editor]

介绍完了 Typst 图形支持的基本功能，对于制图来说，虽然可以完全靠代码来绘制图形，但是这不最自然的方式。接下来还需要补充一些图形界面操作的绘图工具，其中包括：#TikZiT，#BoxySVG 和 #Drawio。

#TikZiT 是一款超级简约的辅助矢量绘图工具，它基于 LaTeX 平台的 PGF/TikZ 图形库制图，输出的也是 LaTeX 脚本。但是这不碍于用它来为 Typst 辅助制图，简单来说，TikZiT 作图的步骤就是：打点 ➜ 连线 ➜ 添加样式。回到 Typst 环境，可以直接利用 TikZiT 输出的矢量图，但是还有另一种选择：利用打好的顶点座标数据，再用 Typst 绘图程序完成后续的工作。这也算是数据驱动制图的一种形式了，只要构思好图形结构，通过 #TikZiT 打好锚点座标，再将座标数据迁移到 Typst 脚本中，这个工作可以通过脚本工具来完成。

#example(```typ
#import "@preview/cetz:0.5.2": canvas, draw
#canvas({
  import draw: *
  let points = (
    p0: (0, 2.75),
    p1: (1.75, -2.25),
    p2: (-2, 0.5),
    p3: (2.5, 1),
    p4: (-2, -2.25),
  )
  for (p, v) in points {
    circle(name: p, v, radius: 5pt, fill: silver)
  }
  let keys = points.keys()
  bezier-through(..keys.slice(0,3), stroke: 2pt + red)
  bezier-through(..keys.slice(1,4), stroke: 2pt + red)
  bezier-through(..keys.slice(2,5), stroke: 2pt + red)
  bezier-through(..keys.slice(3,5), keys.first(), stroke: 2pt + red)
})
```, fontsize: (10pt, 8pt), size: (60%, 30%))

#BoxySVG 也是一款简约的 SVG 矢量图形制作工具，提供了基本 SVG 动画支持，它提供图形化操作的同时还提供直接修改 SVG 节点源文本数据来制图，随你喜欢用文本制图还是用图形界面操作。#BoxySVG 本身没有开源，作者提供两种选择："Free" plan 是免费使用的基础功能；"Plus" plan 提供更多高级特性。这可以是老派开源的 Inkscape 的替代方案，这也是一个非常强大且功能丰富的开源矢量图形编辑器，被广泛视为 Adobe Illustrator 的替代品，但是由于 Windows 系统优化始终不能够流畅运行，导致部分 Windows 用户无法喜欢它。BoxySVG 作者是波兰人 #link("https://github.com/jarek-foksa")[Jarosław Foksa]，最初于 2013 年 3 月 15 日发布。Jarosław 运营着 Boxy SVG 博客，在其中宣布他向应用添加的新功能。这位开发者是 Chromium 的 Project Fugu 的坚定支持者，甚至在该应用的想法跟踪器上设置了 Fugu 标记。Project Fugu 旨在弥补 Web 功能的不足，让新类的应用可以在 Web 上运行。Boxy SVG 特色功能：Bolb 支持路径合并，可以将多个笔触绘制的路径合并到一个 path 对象中，自带橡皮擦模式 (Erase Tool)，可以精确计算笔记几何与笔迹相交的矢量座标并擦除重叠区域。基于现代浏览器，还提供了基本的压感笔支持。文本不能直接与质量图形进行集合运算，不过支持 Text 到路径的转换，需要在 Shape Panel -> Shape to Path 菜单操作。支持 SVG 动画（基于属性值的动画）：选择一个 SVG 节点，并通过 Animation 面板添加需要动画效果的属性。比如 Move along path 可以让 SVG 节点沿者动画路径运动 (`<animateMotion path="..." />`)，可以直接拖动路径、或者双击路径添加控制点来改变动画路径。或者设置颜色插值模型 (`<animate attributeName="color-interpolation" />`)，可以观察 linearRGB 与 sRGB 两种色彩模型的差别。

SVG 中有多种座标系统，其中最常用的有图形边界盒 (objectBoundingBox) 和画布空间 (userSpaceOnUse)，可以通过修改以下 SVG 图形中的 `<rect>` 的 xy 座标来观察这两种的座标系统的最大差别：使用 userSpaceOnUse 座标系统的图案就会想钉在画布上一样。边界盒使用规范化 0.0 ~ 1.0 的值，适用于需要随元素大小完美等比缩放的场合。Boxy SVG 软件中则是默认使用用户空间模式 (gradientUnits="userSpaceOnUse") 计算渐变的坐标，这是使用绝对坐标（与图形所在的画布坐标系相同），只能通过 Elements 面板手动切换。在使用填充色时，比如径向渐变 `<radialGradient />`，SVG 本身默认的模式 (gradientUnits="objectBoundingBox") 按照各个图形自身边界框的规范化尺寸 (0.0 ~ 1.0) 计算渐变的坐标，这种模式下 Pettern 本身 width 和 height 属性也应该使用 0.0 ~ 1.0 规范化尺寸，大于 1.0 将等效于 clamp(1.0, N)。假设 Pattern 设置为 100% 长宽度 (width, height)，如果容纳 Pattern 的容器（图形）如果有足够空间容纳 100% 尺寸则会完整显示一个 Pattern 图案，如果空间不足，则会按差值进行裁剪。Pattern 中的座标系统默认使用 patternUnits="objectBoundingBox" 和 patternContentUnits="userSpaceOnUse" 分别控制 Pattern 自身以及其内部内容的几何属性。

#Drawio 是一款基于开源交互式绘图框架 mxGraph 开发的图表设计软件，它本身也是开源软件，基于浏览器运行，桌面版本基于 Electron 技术开发。mxGraph 交互式绘图库有多种语言实现，包括 JavaScript 和 Java。早在 2002 年发布了基于 Java 实现的 JGraph，2005 年升级到 JGraph 5.x 后开始使用 JavaScript 实现，并且将项目命名名为 mxGraph，原版本更名为 JGraphX，并且版本与 mxGraph 保持一致。mxGraph 源代码中包含了大量示范案例供学习 mxGraph 框架之用。


== Color: Fill & Stroke

#let tgriadient = box.with(height: 0.7em, outset: 0.22em, radius: 0.5em, 
  fill: gradient.linear(..color.map.turbo.slice(60,-80)))
#let tstroke = box.with(height: 0.7em, outset: 0.32em, radius: 0.5em, 
  stroke: 1pt + gradient.linear(..color.map.turbo.slice(60,-80)))

Typst 程序画绘图有两种着色方式，对应 Typst 各种可视化元素的两个属性：fill 与 stroke 属性。同时与这两个属性对应的是两个最基础的色彩类型：#tgriadient[gradient] 渐变和 #tstroke[stroke] 笔触描边。这两个属性唯一区别就是：#tstroke[stroke] = color + length，#tgriadient[fill] = color，颜色可以是纯色，也可以 gradient（一种渐变处理方式）。这种细小差别使得 #tgriadient[griadient] 几乎等价于 color 类型，也就是说所有 #tstroke[stroke] 类型可以使用的地方，渐变色也一样可以。

接下来就是两种使用颜色的基本属性，颜色类型（包括渐变）可用于 fill 和 stroke 属性，这两种属性的差别在于，stroke 属性则可以搭配长度使用，这也就决定 #tstroke[stroke] 类型不能用于 fill 属性。所有支持这两个属性的元素都可以它们来丰富视觉外观的材料，或者说它们就是画师手中那支沾了颜料的画笔。Typst 大多数元素其实都支持 fill 和 stroke 两个属性。特别的，fill / stroke 属性通常分别指图形内部的填充和边线的描绘。但是对于 `text` 类型来说有点反直觉，直觉的理解是不是认为 fill 应该填充字体占据的那个格子的空间，stroke 应该给这个格子描边？特别是方块字用户，有这种想法是契合 fill 属性的。但是深入到字体内部，每个字符，它的形状是矢量描绘的一个封闭区，也就看到的字符外观，就是因为字体的矢量封闭区填充了颜色（通常是黑色）。而字体的描边就是字体轮廓部分，它才是通过 stroke 属性控制的部分。

对于 #tstroke[stroke] 类型，这是 Typst 中最重要的和视觉效果呈现相关的类型，它直接决定了 line 和 path 等绘图函数呈现的线条效果。通过 paint / thickness 属性设置色彩和线宽。其次还有用于控制线条外观的 cap / join / dash 参数，在其它绘图类软件中，这些参数通常作为绘图函数或对象的属性存在。Typst 中它们作为 #tstroke[stroke] 类型的属性存在。其中 cap / join 俩个控制条线段的端点（Endings）和拐角（Corners）的形状，俗称线条的盖帽和关节。而虚线（dash）控制的是线条本身的模式（Pattern），比如虚线、打点线，或者组合这些模式。

以下使用同样尺寸（7em）的线条展示 cap 属性的作用，可以看到截头式（butt）方形端点，边缘与线段终点平齐（默认），比 square 短了一个“方块”的长度，方形端点则会向外延伸超出终点半个线宽。圆盖帽（"round"）的圆形端点则以线段终点为中心画圆包裹两端点。

#let out = example(seprate: true, ```typ
#let brush(..opts) = stroke(thickness:0.578em, paint: aqua, ..opts)
#let ops = (curve.move((0em,0em)),curve.line((6.7em,1em)),curve.line((6em,0em)))
#table(
  columns: 4, stroke: none, column-gutter: 0.51em,
  [cap: "butt"],
  [cap: "round"],
  [cap: "square"],
  [dash: (8pt, 16pt)],
  [#line(length: 6.7em, stroke: brush(cap: "butt"))],
  [#line(length: 6.7em, stroke: brush(cap: "round"))],
  [#line(length: 6.7em, stroke: brush(cap: "square"))],
  [#line(length: 6.7em, stroke: brush(thickness: 3pt, dash: (4pt, 8pt)))],

  [join: "miter"],
  [join: "round"],
  [join: "bevel"],
  [dash: (2pt, 4pt, 8pt)],
  [#curve(..ops, stroke: brush(join: "miter"))],
  [#curve(..ops, stroke: brush(join: "round"))],
  [#curve(..ops, stroke: brush(join: "bevel"))],
  [#line(length: 6.7em, stroke: brush(thickness: 3pt, dash: (2pt, 4pt, 8pt)))],
)
```, fontsize: (9pt, 1em), size:(auto, auto))
#out.at(0)
#out.at(1)

折线（join）控制折线或路径的拐角处的连接，默认的是 "miter" 斜角（尖角）连接，在较小角度时仍然会像倒角（"bevel"）一样处理，切掉尖角变成倒角连接，默认设置条件下（miter-limit: 4.0），触发截断的角度大概在 30° 以下时。因为角度越小尖角伸展就越长，最终超出物理边界，只能采取截断处理（倒角）。设置的 miter-limit 值表示触发截断的长度值，值越大，角可以越尖锐。圆弧角（"round"）连接，则是给线条关节套上皮套，不管什么角度都让关节处平滑。

虚线模式（dash）同数组的值控制线条是按什么方式绘制（"dot" 点、"solid" 实线、空白间隔），Typst 提供了一套默认的模式配置，以下是这是配置名称与对于的模式数组设置。通过数组自定义虚实长度，每两个值对应：先画线，再空间隔，如此循环。如果数组有三个值，那么没一轮循环都会反转线或间隔的长度。还可以通过字典来控制，这是可以增加相位（phase）控制起始位置的偏移量，比如 (array: (5pt, 3pt), phase: 2pt) 表示偏移 2pt 位置开始画 5pt 线段再空 3pt，如此循环往复。

#table(
  columns: 2, stroke: none,
  align: (right, right),
  table.header[*Variant*][*Details*],
  table.hline(),
  ["solid"],                [()],
  ["dotted"],               [("dot", 2pt)],
  ["densely-dotted"],       [("dot", 1pt)],
  ["loosely-dotted"],       [("dot", 4pt)],
  ["dashed"],               [(3pt, 3pt)],
  ["densely-dashed"],       [(3pt, 2pt)],
  ["loosely-dashed"],       [(3pt, 6pt)],
  ["dash-dotted"],          [(3pt, 2pt, "dot", 2pt)],
  ["densely-dash-dotted"],  [(3pt, 1pt, "dot", 1pt)],
  ["loosely-dash-dotted"],  [(3pt, 4pt, "dot", 4pt)],
)

为了配合 gradient 渐变色的使用，更多是为了不同用途（数据可视化、装饰等等），Typst 内置一系列色图，也就是一组组的颜色。比如彩虹色 `color.map.rainbow` (#color.map.rainbow.len() 个颜色) 就是一组基本覆盖了可见光的全彩色放到一起。渐变效果需要插值，这个过程通过 space 参数指定的色彩空间控制，不同的色彩空间使用的数学转换关系不同。需要给 space 参数传递代表各种颜色空间模型的颜色构造函数，包括 `rgb`, `luma`, `cmyk`, `oklab`, `oklch`, `color.linear-rgb`, `color.hsl`, `color.hsv`, 或者专色（spot colorant）

#let map-rect(colors) = rect.with(width: 5em, height: 5em, stroke: none, 
  fill: gradient.radial(..colors, focal-center: (10%, 40%), focal-radius: 7%,) )()
#let map-circle(colors) = circle.with(radius: 2.5em, fill: gradient.radial( ..colors, ))()
#let map-stripe(colors) = place(top + center, float: true,
  rect(stroke: none, width:100%, height: 1em, 
  fill: gradient.linear( ..colors, )))

#table(
  columns: 4, stroke: none,
  table.header[Map][Details],
  table.hline(stroke: gradient.linear( ..color.map.rainbow, )),

  [`rainbow`],   table.cell(colspan: 3)[彩虹色图是全光谱循环：红，橙、黄、绿、蓝、紫，再回到红色，形成一个色环的循环。适合装饰，由于颜色丰富且变化明显，它能很好地用于需要视觉吸引的装饰元素，如背景、标题或艺术图形。但是，彩虹色不适合数据可视化，因为它在感知上不是均匀的（比如绿色区域可能看起来比蓝色区域更宽），会导致数据中的数值差异在视觉上被扭曲，让读者难以准确理解。这是最关键的一点。
   #map-stripe(color.map.rainbow)],

  [`turbo`],     table.cell(colspan: 3)[Google 开发的彩虹色图的替代品，比传统彩虹更均匀，但仍需谨慎使用。 #map-stripe(color.map.turbo)],

  [`cividis`],   table.cell(colspan: 3)[设计上是感知均匀的，人眼能感知到色值上的均匀变化（blue > gray > yellow），非常适合于科学数据的准确呈现。同时是色觉障碍友好色图，为改善色觉障碍可读性的设计。它的蓝-灰-黄颜色方案，能确保在大多数类型的色觉缺陷下，颜色之间的差异依然清晰可辨。#link("https://bids.github.io/colormap/")[参考文章] #map-stripe(color.map.cividis)],

  [`spectral`], [Red → yellow → blue 传统彩虹（光谱），仅适合装饰。#map-stripe(color.map.spectral)], 
  [`viridis`],  [purple → teal → yellow 从紫色到黄色，感知均匀，是目前最推荐的科学绘图色图之一。科学绘图首选，通用性极强。#map-stripe(color.map.viridis)], 
  [`inferno`],  [black → red → yellow 深色背景或强调高值区域。#map-stripe(color.map.inferno)], 
  [`magma`],    [black → purple → yellow 类似 inferno，紫色调更突出。#map-stripe(color.map.magma)], 
  [`plasma`],   [purple → pink → yellow 类似 viridis，但色调变化更丰富，也具有良好的感知均匀性。 #map-stripe(color.map.plasma)], 
  [`rocket`],   [black → red → white 从深色到浅色的连续数据。#map-stripe(color.map.rocket)], 
  [`mako`],     [black → teal → white 类似 rocket，冷色调版本。#map-stripe(color.map.mako)], 
  [`coolwarm`], [blue → white → red 发散数据（有正负或高低点）。#map-stripe(color.map.coolwarm)], 
  [`vlag`],     [light blue → white → red 类似 coolwarm 的另一种发散方案。#map-stripe(color.map.vlag)], 
  [`icefire`],  [light teal → black → orange 发散数据，颜色过渡强烈。#map-stripe(color.map.icefire)], 
  [`flare`],    [orange → purple 特定场景的暖色渐变。#map-stripe(color.map.flare)], 
  [`crest`],    [light green → blue 特定场景的温和渐变。#map-stripe(color.map.crest)], 
)

Typst 只提供三种渐变形式，线性 (linear)、径向 (radial)，圆锥 (conic)，以下按照 oklab、cmyk、hsl、oklch 等色彩空间呈现这三种渐变效果，以便比较不同模型的色彩处理效果差异。

#let out = example(seprate: true,
```typ
#let colors = color.map.viridis
#let map-rect(..opts) = rect(width: 8.2em, ..opts)
#let ds = ((10%, 50%), ())
#grid( columns: 4, column-gutter: 8.5em, row-gutter: 0.5em, 
  [oklab], [cmyk], [hsl], [oklch],
  map-rect(fill: gradient.linear(..colors, space: color.oklab)),
  map-rect(fill: gradient.linear(..colors, space: color.cmyk)),
  map-rect(fill: gradient.linear(..colors, space: color.hsl)),
  map-rect(fill: gradient.linear(..colors, space: color.oklch)),
  map-rect(fill: gradient.radial(..colors, space: color.oklab)),
  map-rect(fill: gradient.radial(..colors, space: color.cmyk)),
  map-rect(fill: gradient.radial(..colors, space: color.hsl)),
  map-rect(fill: gradient.radial(..colors, space: color.oklch)),
  map-rect(fill: gradient.conic(..colors, space: color.oklab, angle: 0deg)),
  map-rect(fill: gradient.conic(..colors, space: color.cmyk, angle: -45deg)),
  map-rect(fill: gradient.conic(..colors, space: color.hsl, angle: -90deg)),
  map-rect(fill: gradient.conic(..colors, space: color.oklch, angle: 180deg)),
)
```, size: (auto, 30%))
#out.at(0)    #out.at(1)

除了 #tgriadient[gradient] 渐变和 #tstroke[stroke] 描边之外，Typst 支持铺陈 "tilling" 绘图，这种方式就像瓷砖图案，一块一块铺陈开来。定义一个 tilling 类型就是在定义一个模式图案，然后将这个图案当作颜色（其实是图案）应用于 fill 或者 stroke 属性。这个图案就会在填充区域铺陈开，就像一个地板被瓷砖图案铺满。以下例子展示了使用这些绘图功能来装饰文本中出现的各种 Typst 的数据类型，就像 Typst 官方文档中那样渲染多彩文本内容。

#example(```typ
#let colors = (
  "any":            rgb("#eff0f3"),
  "content":        rgb("#a6ebe6"),
  "str":            rgb("#d1ffe2"),
  "none":           rgb("#ffcbc4"),
  "auto":           rgb("#c0fbc4"),
  "boolean":        rgb("#ffedc1"),
  "int":            rgb("#e7e9af"),
  "float":          rgb("#e7d9af"),
  "ratio":          rgb("#f7e9ff"),
  "length":         rgb("#e7e9af"),
  "angle":          rgb("#a7d9af"),
  "relative":       rgb("#e7f9ff"),
  "fraction":       rgb("#e7a9af"),
  "function":       rgb("#f9dfff"),
  "color":    gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "gradient": gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "stroke":   gradient.linear(..color.map.rainbow.slice(80, 220)),       
  "tiling":   tiling(size: (8pt, 24pt), 
              place(dx:0pt, dy: -2pt, rotate(45deg, 
              box(width: 4pt, height: 12pt, fill: red.opacify(-70%))))),
)

#let show-type(name) = {
  box(raw(name), inset: 2pt, baseline: 0pt, radius: 2pt,
    fill: colors.at(name, default: colors.at("any")), stroke: none)
}

#show regex("type:([\w-]+)"): it => show-type(it.text.replace("type:", ""))

#colors.pairs().map((it) => "type:"+it.at(0)).join("\n")
```, fontsize: (8pt, 10pt), size: (80%, 16%))



== Table vs Grid Layout

本小节标题为“表格与网格”，但是主题其实是布局（Layout），所谓布局，就是对内容版式的编排。当谈论“布局”一词时，它可能的含义是有多个层面的，除了其基本的编排内容的含义之外，还可以表示一种布局类型，对应的是 Typst 布局引擎暴露给用户使用的一个布局函数。根据 Typst 的架构概览图 ⟨@architecture⟩ 可知，布局引擎工作在后端，它包含了 typst-realize / typst-layout 代码模块，然后根据上下文中的 target 指示将布局好的内容对应输出到 PDF / SVG / HTML 等等格式。这个过程就像是通用编程语言中，编译器将解析过的代码生成相应的机器指令，只不过 Typst 是排版语言，输出的不是针对具体 CPU 架构的机器指令（Instructions），而是不同的文档格式。

*行内元素* (inline-level) 与 *块级元素* (block-level) 是排版中的两个核心概念， CSS 或其它排版技术中通用概念。内联内容在同一行内连续排列，可与其他行内元素共存而不强行断行。而每个块内容自身占据一整行，强制换行，后续内容从新行开始。需要注意的是 Typst 本身通过空白行（Blank line）表示段落结束，所以，即使是内联文本，使用空行隔空后，形成两个段落也相当于块元素。

#example(`
#set par(spacing: 8pt, leading: 0pt)
#text(stroke: red + 0.2pt)[      Inline text flow ]
#text(stroke: red + 0.2pt)[      goes into lines. ]

#box(stroke: red, inset: 0.51em)[   Bloking text  ]
#box(block(stroke: red, inset: 0.51em)[flow goes ])
#block(stroke: red, inset: 0.51em)[ into          ]
#block(stroke: red, inset: 0.51em)[ another line. ]
`, fontsize: (9pt, 9pt), size: (61%, 35%))

Typst 为这两种排版提供了“布局转换器”，它们的关系就是 block-level $->$ *box* $->$ inline-level $->$ *block* $->$  block-level，根据场合使用相应的布局或转换布局。box 可以将任何内容（包括 block、rect、grid 等）变成一个行内盒子，使其能够内联到文本流中。反之，使用 blocking。注意，布局转换本身不对其接收到的内容进行内联或块级之间的转换，它只是添加一个新的布局，将接收到的内容统一打包作为内联或者块级。

Typst 的数学模式下提供了 inline 函数，不过它并非是指布局上的内联，而是属于 sizes 函数族，是指用内联字体大小尺寸显示公式。与之配套的还有块级公式（display math），使用的是更大的字体，更小的字体显示是 script 和 sscript 函数。比如求和函数 sum 的上下限默认会显示在此符号上方和下方。使用用 inline 函数包装后，上下限符号就会在求和符号的右侧方显示，这样更适合内联显示，避免文本行距被撑开太过分。

#example(```typ
#set par(spacing:8pt)
$ F(n) =  inline(sum_(k=1)^n) $
$ F(n) = display(sum_(k=1)^n) $
```, fontsize: (10pt, 8pt), size: (60%, 30%))

#TIP[在所有布局中，有一个 place 用来在任意位置放置元素而占据布局空间，它相当于 CSS 中的 position: absolute。根据 alignment 属性指定相对于父容器的对齐位置，以及通过 dx / dy 来调整偏移位置，设置 scope: "column" 可以让它根据分栏来定位。另外，通过 float: true 属性还可以开启浮动模式，此时就不再像绝对定位那样，需要占据布局空间，只是可以调整浮动方向位置而已。另一个 move 相当于 position: relative，它占据布局空间，只能通过 dx / dy 来调整偏移位置。]

#example(`
set page(height: 350pt, columns: 2)
#place(
  top + center,
  scope: "column",
  float: true,
  rect(width: 80%, fill: aqua),
)
#lorem(12)
`, dx: 1em, size:(50%, 50%))

Typst 提供的 layout 布局函数提供了一种访问当前父级容器尺寸的方法，配合 measure 函数测量元素的尺寸，就可以根据这些信息来做程序化布局。测量的尺寸不一定和真实排版结果一致，因为测量方法的逻辑会将内容置入一个假设的无限空间，对于内联的文字，就相当于一行内容。可以通过设置 width / height 属性来限制这个空间宽度和高度，以尽量测得准确的布局尺寸。

#example(`
#let txt = lorem(10)
#layout(size => [
  #let m = measure( ..size, txt, )
  This text size below is #m with the 
  current container size #size: \
  #txt
])
`, fontsize: (9pt, 9pt), size: (50%, 45%))

在正式介绍 Table 和 Grid 的应用前，可以先了解一下它们的前身，也就是堆叠布局（Stack），表格或网格布局都是基于堆叠的基础上扩展出来的布局。堆叠布局默认文本设置零间距以紧密的堆叠内容，通过 dir 属性设置堆叠生长方向，默认自上向下堆。Typst 提供了一系列默认的 Layout Direction 类型实例，用于快捷获取或设置和布局方向相关属性配置，它们包括：*ltr*: Left to right, *rtl*: Right to left, *ttb*: Top to bottom, *btt*: Bottom to top。 Direction 类型本身有两套方法：from / to 方法用来一个对齐值（top / right / bottom / left）兑换成朝向（也就是 direction 这种类型本身），start / end 方法获取一个对齐值。因为预定朝向只有四种，水平、竖直各两个方向，那么 from(top) 这种表达就必然是向下，等价于 to(bottom)。

#example(```typ
#{
  stack(dir: btt, spacing: 4pt, 
    rect(height: 10pt, width: 40pt), 
    rect(height: 10pt, width: 120pt),
    rect(height: 10pt, width: 90pt),
    )[disk][dish][dagga][daggy]
  [#direction.to(bottom) = #direction.from(top) ]
  [#direction.to(top)    = #direction.from(bottom) ]
  [#direction.to(left)   = #direction.from(right) ]
  [#direction.to(right)  = #direction.from(left) ]
}
```, fontsize: (10pt, 8pt), size: (72%, 25%))

有了堆叠布局，设计 Grid 布局就好像没有那么难了，只要按列数设置水平堆叠的格子数量，然后在添加更多的水平堆叠布局就可构造出格子布局。当然这也就是一个思路，真正落实到代码实现，肯定也不是三两句话说得清。可以说 Table 和 Grid 是处理数据方面最重要的两种排版工具了，从布局上讲，它们两者相似点很多，都是矩形轮廓，都有单元格，单元格都可以跨行（colspan）跨列（rowspan）。事实上 Table 就是带有一套默认设置的 Grid，比如带有格子边框，可以通过 table.header 方法添加表头。也就是这点差别，Table 在文档中归属与 Model 部分，Grid 则属于 Layout 部分，也就是说，表格就是现成的一套 Grid 布局配置。另外 Grid 布局与 Columns 布局有有些相似之处，它们都是用于布局的类型，而且它们都可以按例布局。最大的不同，Columns 是专用的分栏布局，也就是文本内容可以在分栏中流动，前一个分栏填充满就换到下一栏。而且每个分栏的宽度一致，Typst 排版系统会将空间等宽地划分。Grid 不是等宽的分列，它可以通过 columns 属性调整每列的宽度。

可以说，stroke 属性是表格的所有属性中最复杂的一个了，而其中的 tiling 属性值又是除了 diectionary 方式之外的最复杂的设置。表格的样式高度可定制，除了边框和分列这两个最重要的参数外，还可以通过 align 控制对齐、gutter 控制单元格间距等。通过表格本身或单元格都有 stroke 属性，分别用于整体控制和单元格调整。这个属性可以细致控制四边的边框粗细、颜色，可以使用不同的方式设置这个属性：

#{
  set text(size: 9pt)
  table(
  columns: (auto, 1fr),
  stroke: (x: 0.0pt, y: 0.5pt + gray),
  fill: (row, col) => if row == 0 { rgb("#f0f0f0") } else { none },

  table.header(
  [*类型*],    [*说明/示例*]),
  
  [*none*],    [无边框，完全移除边框，`stroke: none`],
  [*length*],  [仅设置粗细，使用示范：`stroke: 0.1pt`],
  [*color*],   [仅设置颜色，使用示范：`stroke: blue`],
  [*gradient*],[渐变色边框，`stroke: gradient.linear(..color.map.rainbow)`],
  [*stroke*],  [同时设置粗细和颜色，`1pt + red` 等价于 `(thickness: 1pt, color: red)`],
  [*dictionary*], [使用字典对四边进行精细控制 
    - 可用属性：(top, bottom, left, right, x, y)
    - 使用示范：`stroke: ( x: 1pt + blue, y: none, )`
    - `x`：同时控制左、右边框
    - `y`：同时控制上、下边框
    - `right`：仅控制表格最右侧边框
    - `bottom`：仅控制表格底边框
  ],
  [*tiling*],  [图案铺陈，核心概念是定义一个瓷砖（Tile），然后像铺瓷砖一样重复铺满目标区域内。tiling 构造函数关键参数如下：
    - `size` -- 定义每个“瓷砖”的大小，通常是一个 (x, y) 对。
    - `body` -- “瓷砖”内部的具体内容，你可以在里面用 place 函数放置图形、文字等任意内容。
    - `spacing` -- 控制“瓷砖”之间的间距，也是一个 (x, y) 对，默认为 0pt。间距为负值时，图案会重叠。
    - `offset` -- 可以偏移整个平铺网格的起始位置，改变图案的呈现效果。
    - `relative` -- 控制平铺的参考坐标系，可以是 "self"（相对于元素自身）或 "parent"（相对于父容器）。
  ],)
}

平铺填充（tiling）是一种用于创建重复图案的强大工具，通过 tiling 函数构造一个瓷砖图案（tile），然后将这个图案应用到那些支持 tiling 属性的元素中。图案铺陈不仅仅用于边框，还可以用于 fill 这样的属性中。如果用于边框，就需要考虑设计合适边框粗细的图案，否则可能因为边框太细而看不见。因此，使用铺陈时需要配合设定合适的边框粗细。

#example(`
#let tile = tiling(size: (10pt, 10pt),)[
  #place(
    dx: 2pt, dy: 2pt,
    rotate(45deg, square(size: 6pt, fill: blue)),
  )]

#rect( fill: tile, width: 100%, height: 78pt, stroke: 0.1pt, )
`, fontsize: (9pt, 9pt), size: (80%, 21%), )

表格最常用的是 columns 参数，用于控制表格列数以及每一列的宽度。你可以通过一个 数组（array） 来精确指定每一列的宽度，数组中元素的个数就是表格的列数。宽度设置为 auto 可以让 Typst 布局程序根据单元格的内容自动决定列的宽度，这是默认行为。还可以是比例或绝对长度：50% / 6cm / 0.7in / 120pt 或 2em 这样的值都可以，按比例就由布局程序计算来分配空间，其它值都是定固定宽度。此外使用 em 单位是相对字体大小的值，可以让列宽随当前字体大小变化。

特别的是分数单位 (fr)，它也是 Typst 中最特别的一个数据类型，其核心逻辑是实现“剩余空间按比例分配”。Typst 会先计算所有固定宽度列和 auto 列所占的空间，然后将剩下的水平空间按照 fr 值分配给相应的列。例如，1fr 和 2fr 会让第二列是第一列的两倍宽。官方文档位于 Layout ➜ Fraction，内容非常简短。

表格的一个大需求是条带化（striped table），这可以提升视觉美感，同时还便于读者定位内容。通过 fill 属性就可以实现这个效果，使用数组传递一组颜色，Typst 会按照列数循环使用其中的颜色来填充。实现水平条带就需要多写一点代码，通过一个函数来判断当前单元格的位置奇偶性来决定填充色。如果需要对单元格精细控制，那么就需要显式调用 table.cell() 创建单元格，而不是使用自动生成的单元格。

使用 table.hline 和 table.vline 可以给表格添加分割线（可添加多条）。通过 x / y 属性控制出现的位置 0 表示最左侧或顶位。通过 start / end 属性控制跨度（以单元格计数）。需要注意，只在 stroke: none 设置下生效，否则这些分割线就会失效（被覆盖了）。

#example(`
#set text(size: 8pt)
#let frame(stroke) = (x, y) => (
  left: if x > 0 { 0pt } else { stroke },
  right: stroke,
  top: if y < 2 { stroke } else { 0pt },
  bottom: stroke,
)

#show table.cell.where(y: 0): set text(weight: "bold")
#let rot(body) = rotate(12.5deg, body)

#figure(
  table(
    columns: 4,
    fill: (_, y) => if calc.odd(y) { rgb("EAF2F5") },
    stroke: frame(1pt + rgb("21222C")),

    table.header(rot[Test Item],rot[Specification],rot[Result],rot[Compliance]),
    table.hline(y: 3), // override by frame
    [Voltage], [220V ± 5%], [218V], [Pass],
    [Current], [5A ± 0.5A], [4.2A], [Fail],
    [Peak],    [9A ± 0.5A], [8.2A], [Pass],
  ),
  caption: [Probe results for design A],
) 
`, fontsize: (9pt, 9pt), size: (70%,50%), dx: 1em, dy: -10em)


表格函数内部提供了 table.header 专用于表头行的构造函数，通过标记表头行提供样式化、语义化和跨页复用的能力，是构建专业表格的核心工具之一。这里说的“内部”其实是使用点号分隔了两个符号，模拟了命名空间的习惯用法，也就是说 `table.header` 这个函数名可以其它函数名没有区别，点号在 Typst 中是合法的标识符的规范字符。这个模式在 Typst 标准库中很常见，它利用了函数是一等公民的特性，让你可以像使用命名空间或模块一样组织代码。可以称这种代码组织方式为模块模式 (Module Pattern) 又或者命名空间模式 (Namespace Pattern)，因为还没有形成习惯叫法。

Typst 提供的 table 表格元素函数和内置的 header / hline / vline 等等定义为 table 函数作用域内的成员，可以通过成员运算符号访问（table.header）。这是 Typst 内置元素专用的函数作用域（function scopes）特性，专为内置函数 (built-in functions) 保留的，并未对用户自定义的函数开放。限制来自 Typst 语言设计上的一个决策，在社区讨论中，开发者们认为允许用户自定义函数通过点号挂载子函数，会增加语言的复杂性和“魔法感”，可能会让代码难以理解和学习。为了保持语言核心概念的一致性和简洁性，这个功能被设定为只有内置函数才享有的特权。这种通过点号（成员运算符）访问子函数的模式，核心就是利用字典 (dictionary) 和函数闭包 (closure)。但是 Typst 用户不能用，甚至不能修改闭包外部函数的字典的字段数据，要么就要使用 `state` 专用状态。最佳实践就是通过单独模块来包装，模块名就是顶级代码块经过 Typst 包装后的入口函数，成员方法就是模块内部导出的韩升洙。Typst 有以下两条限制，决定了不能通过返回字典的方式来模拟。以下是一个看似有用，其实也没大用的表格自定义封装函数，因为语法约束限制，不得不将 `get-dict().new()` 这样的调用拆成两行表达：

#let out = example(seprate: true, ```typ
#let get-dict(..params) = {
  return (
    new : (head, ..body) => {
      let fields = head.split("|")
      table(columns: fields.len(), 
        table.header(..fields),
        table.cell(colspan: fields.len(), inset: 0pt,
          box(inset: 0pt, outset: 1pt, width: 100%,
          fill: gradient.linear(..color.map.turbo.slice(60,-60)), 
          )),
        ..body)
    },
  )}

#let new = get-dict().new
#new("Rules|Error Message", stroke: none, )[
  No1.][- cannot access fields on user-defined functions][
  No2.][- cannot directly call dictionary keys as functions]
```, size: (100%, auto))
#out.at(0) #out.at(1)


#let pillar = link("https://typst.app/universe/package/pillar")[pillar]
社区中可能存在如 #pillar 这样的包来提供简写字符串格式支持作为更易用的语法替代，比如 "c|l|r" 就可以表示“三列带边框且分别居中、左对齐、右对齐”这样丰富的语义，其中 | 表示边框，|| 表示一条双线边框，无需边框就省略它。但 Typst 官方内置的 table 函数在使用时，columns 参数的标准方式就是像上面那样传递一个数组。

Pillar Column specification 定义了对齐和尺寸双层属性：l (left), c (center), r (right), a (auto)，以及尺寸表达： a (relative)。还可以将尺寸、颜色放在方括号中表达，比如 c[2cm] / r[1fr]，字母大小写本身代表了字体的大小号设置。

#example(`
#import "@preview/pillar:0.3.3"

#set text(size: 8pt)
#let percm = $"cm"^(-1)$

#pillar.table(
  cols: "r||cC",
  [], [$Δ ν_0$ in #percm], [$B'_ν$ in #percm], 
  table.hline(),
  [Measurement], [14525.278],   [1.41],    
  [Uncertainty], [2],           [0.3],     
  [Ref. [2]],    [14525,74856], [1.37316], 
)
`, fontsize: (9pt, 9pt), size: (76%, 35%),)


== Outline Traveller

#let Outline  = link("https://typst.app/docs/reference/model/outline/")[Outline]
#let Label = link("https://typst.app/docs/reference/foundations/label/")[Label]
#let Cite = link("https://typst.app/docs/reference/model/cite/")[Cite]
#let Bibliography = link("https://typst.app/docs/reference/model/bibliography/")[Bibliography]
#let Reference = link("https://typst.app/docs/reference/model/ref/")[Reference]

本章标题为“大纲旅人”，意为出版物的内容大纲、索引、参考文献、引用、脚注等等辅助的内容跳转，是排版中的重要的工作，如果组织的好，那么读者就可以像一个时间旅人一样，在有生机的内容连通中随意穿梭往返，在文字海洋中节省大量淘沙时间，直抵读者最核心的需要。

脚注（footnote）是指位于文档页面底部的注释，用于对正文中的特定内容进行补充说明或提供出处。编撰文档时，在需要添加注解的文字处使用 `footnote` 函数，并将注解内容传入：

#example(`
#footnote[Note on footer.]
#quote()[I know that I know footnote.]
`, fontsize: (9pt, 9pt), size: (50%, 35%),)

#Label / #Cite / #Reference 三件套是排版中的基本需求，标签（Label）和引用（Reference）目的是辅助读者高效地获取参考信息。标记模式下语法格式分别是：标签定义 `<label_name>`，标签引用 `@label_name[Text]`。代码模式下的语法格式分别是：`#label("label_name")` `#ref(label, supplement: "Text")`，引用标签 `@label` 默认的生成的是文本引用，form:"normal"，生成 “Session 1” 这样的文本，可以修改为 form:"page" 模式，引用的就是标签所在位置的页码。

定义标签时必须将它附着在可引用元素，标签会附着在它前面的、最近的、非空格的可引用元素（Referenceable elements）上。这些可引用元素包括标题 (heading)、图表 (figure)、公式 (equation) 和脚注 (footnote) 。普通文本被 Typst 处理为 inline-level content，它们会被自动收集到段落中，但标签附着的是最后一个文本片段，而不是段落本身。如果标签附着在普通文本上，引用时就会报错：cannot reference text。 <label_ref>

作用域限制标签必须和它要附着的元素在同一个作用域内，最容易出问题的是代码模式下的 \#label() 定义的标签，它明显位于代码所在的作用域。在标记模式下，比如标题文字后面定义的标签是标记的一部分，会正确附着于标题元素。在代码模式下，`#label("intro")` 生成的是一个 label 对象，它不一定能正确地附着到预期的元素上。在标题文字后面使用 `#label("intro")` 这样生成的标签会附着在标题的文本内容上，而不是标题本身，导致无法通过 `@intro` 来引用 。官方文档明确指出 `Hello #[<label>]` 这种写法是无效的，因为标签和前面的文本不在同一个作用域 。

如何引用没有设置编号（numbering）的元素或文本呢？总的来说，有两类应对方法：要么为元素设置编号，要么退化引用为纯链接。使用 `#link` 函数创建一个纯链接指向文本处的标签（可以这样做，不通过引用机制），只需要将标签当作 URL 地址使用即可。使用 figure 这样的可编号元素对内容进行包装，这样就可以正常引用标签。

#example(`
这里是一段打了标签的文本。<target>

#link(<target>)[跳转到上文]

页面跳转 ⟨#ref(<target>, form: "page")⟩\
参考纯虚函数 ⟨#ref(<pure_function>, form: "page")⟩
`, fontsize: (9pt, 8.8pt), size: (62%, 35%))

在调用 table 或 figure 等函数时，可以对其打标签，这时的函数就是标签函数（labelled as elements），包括 headline 创建的标题元素也一样。如果想给函数定义本身打标签（以便在文档中引用该函数），实际上不能直接这样给函数加标签，因为函数（function 类型）不是可引用元素。而调用函数可以构造元素，，因为函数就是元素构造器，并且可以返回一个可引用的 Element，这样的元素函数就可以打标签变成标签函数。如果你的自定义函数生成的内容在文档中是一个独立的“块级”元素，并且需要被引用，就应该让它返回 figure / equation / footnote 或 heading 等等可引用 Element，而非纯 content。当前 Typst ⟨v#sys.version⟩ 版本中，block 元素本身并不是默认的可引用（referenceable）元素。

#example(`
#context {
  let chapters = query(
    heading.where(
      level: 1,
      outlined: true,
    ).or(heading.where(level: 12))
  )
  for chapter in chapters {
    let loc = chapter.location()
    let nr = counter(page).display(at: loc)
    [#chapter.body #h(1fr) #nr \ ]
  }
}
`, fontsize: (9pt, 9pt), size: (55%, 40%))

总结一下，`link` 函数创建跳转链接的方式有以下这些，它可以接收 label / location / dictionary 这些可以定位文档内容的对象类型，包括手动构造一个与 location 类型等价的字典对象。Typst 这种链接能力还体现在 bundle 导出的文档中。

```typ
https://example.com 

#link("https://example.com")
#link("https://example.com")[ See example.com ]
#link("mailto:hello@typst.app")[ mail to typst.app ]

= Introduction <intro>
#link(<intro>)[Go to intro]
#link((page: 1, x: 0pt, y: 0pt))[  Go to top]
```

Typst 支持 PDF / HTML / PNG / SVG 等格式导出，还有一种打包（Bundle）导出方式，这是实验性功能（experimental），后续可能随 Typst 版本升级而更改。实验性功能 [html, bundle, a11y-extras] 必须在命令行中使用 `--features` 选项指定以激活，或者通过系统环境变量设置（TYPST_FEATURES=bundle,html）。

```sh
$ typst compile --format bundle --features bundle,html  some_bundled.typ
warning: bundle export is experimental
 = hint: its behaviour may change at any time
 = hint: do not rely on this feature for production use cases
```

所谓 bundled 就是 Typst 提供的一种多页面、多文档、多资源文件的导出方式，包括 PDF / HTML / PNG / SVG 等格式以及任意的资源打包，这是一种创建产品文档系统的工具。使用 `document` 函数声明一个文档或使用 `asset` 定义一个资源文件。在这个文档结构中，Typst 的内省函数（Introspections）依然对整个文档作用，而不是对某个 `document` 定义的文档，这也使得 `link` 可以很方便地在各个打包文档间跳转。打包导出方式下，Typst 文档中不能使用顶级作用域（top-level）输出文本。使用 `asset` 定义资源时，可以配合 read 函数从磁盘中读取数据文件。注意，Typst 只允许在工程沙箱（project sandbox）内执行 I/O 操作，也就是工程目录下的文件才可以合法获取。使用 `--root` 选项可以手动指定这个沙箱的根目录，默认就是 `*.typ` 文件所在目录。

```typ
#document("index.html")[
  // Link to document.
  #link(<appendix>)[To appendix]

  // Link into document.
  See the #link(<glossary>)[Glossary]
  for more information.
]

#document("appendix.html")[
  = Glossary <glossary>
  / PDF: Portable Document Format
  #link(<bundled-pdf>)[single PDF].
] <appendix>


#document("bundled.pdf", title: [Blog])[
  This text will be foundled in the bundled.pdf.
] <bundled-pdf>

#asset(
  "favicon.ico", // Raw bytes will be bundled to a "favicon.ico" file.
  read("images/favicon.ico", encoding: none),
)
```

#let Hayagriva = link("https://github.com/typst/hayagriva/blob/main/docs/file-format.md")[Hayagriva]
#let Typs_Step_by_Step = link("https://github.com/FrancescoAmbrosino/Typst-step-by-step/blob/main/07-bibliography/README.md")[Bibliography]

#Cite 是引用参考，搭配 #Bibliography 创建的参考列表使用，后者提供参考书籍、文献、论文的列表，前者在正文中引用这些参考。LaTeX 写作平台中，通常使用 BibTeX (.bib) 格式来保存参考文献目录，当然还有其它数据格式，比如 #Hayagriva (.yml)。

BibTeX format 使用 `@article` / `@book` / `@inproceedings` / `@misc` / `@techreport` / `@phdthesis` 等等定义实体，使用 `#bibliography("refs.bib")` 就可以包含引用数据列表，然后再通过 `@cite()` 引用具体条目。可以使用 `@key` 引用语法也可以显式地 `#cite(<key>)` 调用引用函数，其中的 key 就是参考文献中定义的实体名称，比如 `@rust2010` 或 `#cite(<rust2010>)`。调用 `bibliography("refs.bib")` 函数，会在文档中相应位置生成一个默认标题为 “Bibliography” 的列表，通过 title 参数修改。默认只渲染被正文引用到的条目，通过 `full` 参数来控制是否全量渲染。而正文中的引用处则会生成相应的链接标记，读者可以通过它跳转到 Typst 生成的文献列表中。

```latex
@article{knuth1984literate,
  author  = {Donald E. Knuth},
  title   = {Literate Programming},
  journal = {The Computer Journal},
  volume  = {27},
  number  = {2},
  pages   = {97--111},
  year    = {1984},
}

@inproceedings{rust2010,
  author    = {Graydon Hoare},
  title     = {Project Servo: Technology from the past come to save the future},
  booktitle = {Mozilla Summit},
  year      = {2010},
}
```

Typst 渲染 Bibliography 列表时支持多种样式，调用 `bibliography` 函数时通过 style 属性指定样式风格，并且支持自定义 #link("https://citationstyles.org/")[CSL] (Citation Style Language)。内置样式选用参考下表：

#table(
  columns: 2, stroke: 0.1pt,
  table.header[*Fields*][*Typical Styles*],
  [Engineering, IT],           [`{"ieee"}`],
  [Psychology, Life Sciences], [`{"apa"}`],
  [Social sciences],           [`{"chicago-author-date"}`],
  [Humanities],                [`{"mla"}`, `{"chicago-notes"}`, `{"harvard-cite-them-right"}`],
  [Economics],                 [`{"harvard-cite-them-right"}`],
  [Physics],                   [`{"american-physics-society"}`],
)

Typst 支持文档中使用多次 bibliography，渲染的列表会自动分组依次编号，通过 `group` 来控制不自动分组，这样，每次调用 `bibliography` 函数时渲染的文献列表就会单独编号，而不是与其它 Bibliography 使用同一套编号。另外，使用 `target` 指定选择器（指定文档中的某个可选对象）来决定参考文献条目是否要可以引用。此属性的设计初衷是解决多个参考文献列表有重复条目时的歧义或精细引用控制。Typst 默认行为是自动就近分配，只在需要精细控制时才要求显式指定。Typst 的分配引用优先级是：

1. 显式指定 target 的 bibliography 认领一条引用（target selector 匹配到它）。
2. 默认 `target: auto`，查找当前文档位置后面最近的 bibliography 数据，且包含该 key 匹配。
3. 默认 `target: auto`，最后找当前文档位置前面最近的 bibliography 数据，且包含该 key 匹配。

这个默认策略覆适用于最常见的按章分参考文献，每章末尾放一份 `#bibliography("refs.bib")`，章内的引用自然归到该章末尾那一份数据，不需要手动写 `target` 规则。以下代码片段演示了如何通过 `target` 指定选择器来限制 `@typst_manual` 这个引用只能适配到代码片段内嵌的数据（Hayagriva YAML File Format）。其它通过调用 `bibliography` 函数解析到的文献列表数据不会被引用：


#example(```typ
#let info(body) = block(
  stroke: (left: 1.5pt + blue),
  fill: aqua.lighten(50%),
  inset: (x: 1em, y: 6em),
  context {
    show divider: set block(spacing: 1.2em)
    body
    divider()
    bibliography(
      bytes("
typst_manual:
    type: Web
    title: Typst's Manual
    serial-number: v1.5.1
    author: Typst GmbH
    url: https://typst.app/docs/reference/model/bibliography/
  "),
      title: none,
      target: <abib>,
      // target: selector(cite).within(here()),
      style: "american-physics-society",
    )
  }
)

#info[
// `@typst_manual <abib>` UNWORKING！
Bibliography 文档参考 #cite(<typst_manual>) <abib>
#context{locate(<abib>).position()}
]
```, fontsize: (8pt, 9pt), size: (55%, 40%))

使用 `target: <label>` 标签方式是按身份认领，表示“匹配引用到 `<label>` 所附元素的引用”。更常见的模式是：把 `<label>` 贴在一个用来“分组”的 cite 或 content 对象上。注意，使用 `@key <label>` 这种方式打标签不行，根据 Typst 的 `@key` 语法展开成 citation 元素后，后面跟的 `<abib>` 是附在前一个元素上的标签，而 citation 的标签匹配因为引用包装层/位置问题不生效。需要使用 `#cite(<key>) <label>` 表达式才能与 bibliography 指定的标签目标匹配。

对比使用选择器方式，比如 `target: selector(cite).within(here())`，这是 Typst 里给 bibliography 指定“只收录当前作用域内的引用”的标准写法。整个表达式表示只收录当前 `here()` 之后（在当前容器/作用域内）出现的引用，把这份 bibliography 的作用域框定在局部。它把这份参考文献列表的管辖范围绑定到 `here()` 函数返回的这个位置，而不是靠默认的“就近分配”。表达式中的 `selector(cite)` 构造一个匹配所有 cite 元素的选择器，然后通过 `within(here())` 过滤出符合条件的 cite 元素：只匹配位于 `here()` 位置之内/之后的元素。其中的 `here()` 函数返回当前上下文中的当前文档位置信息，即一个 Location 对象。


== Data Types <data_types>

任何编程语言，数据类型都是其最基本的代码构成元素，Typst 的数据类似不像同样编程语言那样规整，它设计的类型都是为文档排版服务的。所以 Typst 的类型系统与通用编程语言的类型系统有些出入，其中最特别的莫过于用来表示相对值的 relative 和表示比例 ratio，此外还有带单位的长度 length，这三种类型在文档中经常使用，和数值类型有密切相关。首先来认识几种基本的数据类型：

#let dt_arguments  = link("https://typst.app/docs/reference/foundations/arguments/")[`arguments`]
#let dt_content    = link("https://typst.app/docs/reference/foundations/content/")[`content`] 
#let dt_float      = link("https://typst.app/docs/reference/foundations/float/")[`float`] 
#let dt_int        = link("https://typst.app/docs/reference/foundations/int/")[`int`] 
#let dt_str        = link("https://typst.app/docs/reference/foundations/str/")[`str`] 
#let dt_array      = link("https://typst.app/docs/reference/foundations/array/")[`array`] 
#let dt_auto       = link("https://typst.app/docs/reference/foundations/auto/")[`auto`] 
#let dt_bool       = link("https://typst.app/docs/reference/foundations/bool/")[`bool`] 
#let dt_bytes      = link("https://typst.app/docs/reference/foundations/bytes/")[`bytes`] 
#let dt_datetime   = link("https://typst.app/docs/reference/foundations/datetime/")[`datetime`] 
#let dt_decimal    = link("https://typst.app/docs/reference/foundations/decimal/")[`decimal`] 
#let dt_dictionary = link("https://typst.app/docs/reference/foundations/dictionary/")[`dictionary`] 
#let dt_duration   = link("https://typst.app/docs/reference/foundations/duration/")[`duration`] 
#let dt_function   = link("https://typst.app/docs/reference/foundations/function/")[`function`] 
#let dt_none       = link("https://typst.app/docs/reference/foundations/none/")[`none`] 
#let dt_path       = link("https://typst.app/docs/reference/foundations/path/")[`path`] 
#let dt_regex      = link("https://typst.app/docs/reference/foundations/regex/")[`regex`] 
#let dt_version    = link("https://typst.app/docs/reference/foundations/version/")[`version`] 

#let ALength = link("https://typst.app/docs/reference/layout/length/")[ Absolute length ]
#let RLength = link("https://typst.app/docs/reference/layout/ratio/")[ Relative length ]

#set align(center)
#block(breakable: false, table(
  columns: 2, align: left, stroke: 0.1pt,
  table.header[Data type][Example],
  [#dt_content],   [`{[*fast* typesetting]}`],
  [#dt_str],       [`{"Pietro S. Author"}`],
  [#dt_int],       [`{23}`],
  [#dt_float],     [`{1.459}`],
  [#ALength],      [`{12pt}`, `{5in}`, `{0.3cm}`, ...],
  [#RLength],      [`{65%}`],
))
#set align(left) 

内容（#dt_content）是代表文档某块内容的数据类型，它不仅包含了文档中的字符串数据，更重要的是它还包含有关文档结构的信息，特别是 location 属性，它通过位置信息来标识一个独特的文档结构对象。字符串（#dt_str）是一组 Unicode 字符集的码点（codepoints）序列，即一组连续的二进制数据。普通内容块没有与之关联的文档位置，只有文档那些可定位元素才有位置标识，那些在文档布局中占据位置的元素（如标题、图表、引用等）的 location() 方法才会返回有效值。使用 representation 方法可以自省变量对应的文档内容结构（Typst 内部结构）。

#example(`
#let cnt = [doc..........]

#repr(cnt) \
#type(cnt) \
#type(cnt.location()) \
#cnt.fields() \

#context {
  let afunc = query(heading.where(level: 1)).first().func()
  afunc(level: 3)[新建三级标题]
}
`, fontsize: (9pt, 9pt), size: (100%, 52%), dy: -1.8em)

内容类型（`content`）提供的 func 方法作用是返回创建这个内容块的底层函数名称，即告诉你这个内容是由哪个函数（如 heading、text、sequence 等）生成的，常见的用途是在 show 规则或 query 结果中，判断一个内容元素的类型。例如，通过 it.func() == heading 来检查一个元素是否是标题。这个方法除了识别内容出身（由哪个底层函数生成的）和参与比较以精确筛选出要处理的元素类型。还有另外一种能力，就是充当模板：func() 返回的构造函数，可以用来在 set 或 show 规则中匹配和定位特定类型的元素。这是 func() 在样式控制中的核心价值，它让你能精确地对特定类型的元素应用样式。

Typst 的这两种数据类型（str 和 content）是初级用户最容易混淆的概念，从根本上说，以文本编辑者来看，`*.typ` 文件中的所有内容都是文本（这是与字符串天然贴合的概念）。当将文档交给 Typst 解析器处理时 (typst-eval)，这个通用概念的“文本”，将会经过语法解析，不同的内容会根据具体的语法规训形成不同的数据类型。这时，字符串概念才是最接近文本这一概念的内容，而 Typst 称为“内容”的部分其实是文档中一个代表 markup 标记结构内容，它相当于是一个具象语法树。Rust 代码的角度来看，这个结构对应的是一个可迭代的序列，它包含了一系列的存放 Content 对象的数据对象（SequenceElem）。这两种类型的转换不是对称的，字符串可以直接使用方括号包装为内容：`["str"]`  ➜  content，或者使用加号将字符串与内容连接：`"str" + content`  ➜  content。但是 content 要转换为字符串就没有直接的方法，只能对这个包含文档结构的对象做解析，或者使用 `repr` 函数打印其结构（字符串表示），有限地“提取文本”。

#example(```typ
#repr([hello *world*])
```, fontsize: (10pt, 9pt), size: (100%, 50%)
)
// `#repr([hello *world*])` ➜ `sequence([hello], [ ], strong(body: [world]`

以上表格展示的数据类型中后面两种属于布局（#Layout）计量物理量，是具体数值加单位或比例。Types 支持相对长度（Relative length）的计算，相对长度本身这种类型只包含 length 和 ratio 属性，分别记录了长度数值和比例值。比如 `100% - 12pt` 这样的表达式有效，参与计算的可以是数值或比例（atios, integers, floats）。相对长度还可以和颜色运算，比如 `#text(stroke: 1pt * 10% + red)[Stroked]` 这个表达式中，`0.5pt * 10% + red` 就是构造 stroke 类型两个要素，这两个值分别保存在 thickness 和 paint 属性中。事实上这些“运算”并非真算术运算，而是一种设置状态数据的简化表达，这些看似被运算的数据其实是放在对应类型的 length / ratio / paint / thickness 等属性中。Types 会自动在适当时根据具体内容的尺寸进行计算，或取出颜色值应用到文档中的对象上。如下为长度单位及使用示范：

#columns(2, [
+ Points: `{72pt}` 
+ Millimeters: `{254mm}`
+ Centimeters: `{2.54cm}`
+ Inches: `{1in}`
+ Relative to font size: `{2.5em}`
])

#example(`
#let tblue(it)  = text(stroke: 0.5pt + color.blue, [#it])
#let tolive(it) = text(stroke: 0.5pt + color.olive, [#it])

#rect(width: 25% + 4cm, height: 60pt, 
  align(center + alignment.horizon, [
  #tblue("An Retangle") \
  #(50pt + color.aqua)
  #(100% - 50pt).length  #(100% - 10pt).ratio
  ]))
`, fontsize: (10pt, 9pt), size: (100%, 45%), )

总结起来说，ratio / length / relative 是可组合类型，与数值、与自身、与字典。简单来说：ratio 就是带有数值和 % 号的类型；length 就是带有数值和 pt / mm / cm / in / em 等单位符号的类型。用数学表达式来表示类型的组合过程就是如下过程，这里使用 • 符号表示将两个部分组合的运算符号，`+ - *` 依然保持和 Typst 原有运算符意义一致。除法运算在类型组合中不合法，因为在组合类型中体现不出其语义。而加减本身可以作为数值或者比例的正负符号使用。组合后的类型使用字典对象或者使用 ⟨...⟩ 作为元组表示。

$
  "number" • [ "pt" | "mm" | "cm" | "in" | "em" ] &= "length" &= ⟨"number", "unit"⟩ \
  "number" • %        &= "ratio"    &= ⟨"number", %⟩  \
  "length" - "ratio"  &= "relative" &= ⟨"length", - "ratio"⟩  \
  "length" + "ratio"  &= "relative" &= ⟨"length", + "ratio"⟩  \
  "length" * [ "number" | "ratio" ] &= "length" \
  "length" + "color"  &= "stroke"   &= ⟨"length", + "color"⟩  \
$

特别地，`*` 可以看作是一个 convert 函数，任何数值和一个单位相乘，结果都是这个单位的长度，例如 `180 * 1deg = 180° angle`。除了以上提到的单位，还有度数（deg，Degrees）和弧度（	rad，Radians）都是可进行这种转换的单位。但是除了字体相对单位（相对当前字体大小） em 和布局比例（	分配剩余空间） fr 之外。这类组合类型运算参考下表：

#table(
  table.header[*Multiply by*][*Example*][*Result*],
  columns: 3, stroke: 0.1pt,
  [*ratio*],    [`{27% * 10%}`],           [`{2.7%}`],
  [*length*],   [`{27% * 100pt}`],         [`{27pt}`],
  [*relative*], [`{27% * (10% + 100pt)}`], [`{2.7% + 27pt}`],
  [*angle*],    [`{27% * 100deg}`],        [`{27deg}`],
  [*int*],      [`{27% * 2}`],             [`{54%}`],
  [*float*],    [`{27% * 0.37037}`],       [`{10%}`],
  [*fraction*], [`{27% * 3fr}`],           [`{0.81fr}`],
)


#example(```
#{
let A = (1pt + 1% ); let B = (1pt - 1% ); 
let C = (1pt * 1% ); let D = ( 1% + 1pt); 
let E = ( 1% - 1pt); let F = ( 1% * 1pt);
let G = (1pt + red); let H = (1% * 1pt + blue);

[`A will be a `*relative*: #{type(A)==relative} \ ]
[`B will be a `*relative*: #{type(B)==relative} \ ]
[`C will be a   `*length*: #{type(C)==length}   \ ]
[`D will be a `*relative*: #{type(D)==relative} \ ]
[`E will be a `*relative*: #{type(E)==relative} \ ]
[`F will be a   `*length*: #{type(F)==length}   \ ] 
[`G or H will be a `*stroke*: #{type(H)==stroke}  ] 
}
```, size: (100%, 32%), fontsize: (8.95pt,8.95pt))

Typst 为 Length 类型提供了和单位同名的方法，用来将长度转换回数值（float）。特别是 in 这个单位对应的是 inches 方法。另外的 em 是相对字体大小的单位，不能直接获取其数值，需要通过 measure 方法进行测量，并且对应的是字体的宽和高。同样特殊的还有 fraction 类型，它代表的按比例分配剩余空间的策略，它的值和 ratio 也是表示比例，只不过与 ratio 表示的是绝对长度的比例，fraction 表示的是剩余空间的比例，这需要 Typst 排版系统计算过后才能得到具体值。

#example(```
#let fixed = calc.round.with(digits: 3)
1in \
equals to #fixed((1in).pt()) pt (point)\ 
equals to #fixed((1in).mm()) mm (millimeters), \ 
equals to #fixed((1in).cm()) cm (centimeters), \ 
1pt equals to #fixed(1pt.inches()) inches \

#context{[
 `(1% * 1pt)` equals to #(1% * 1pt).to-absolute() \
  #let rule = text(size: 1em, "I")
  1em equals to #measure(rule, width: 2em)
  ]}
```, size:(100%, 36%), fontsize: (9pt, 9pt))

官方文档将这些和长度概念相关的信息归类到 Reference > Layout > Length / Ratio / Relative Length。从文档组织上看，由于关于 Typst 脚本编程的内容还没有完全成体系，否则这部分内容就应放到数据类型主题中。

可惜的是目前在 Typst 语法提示工具无法自动识别自定义函数参数的类型信息，因为 Typst 语言本身还没有原生的类型注解语法或者文档注解类型语法。所以在设计函数时，需要遵循“命名参数 + 默认值”这一核心模式，能显著提升函数参数的清晰度，这是当下的最佳实践，也为将来 Typst 官方支持类型提示铺平了道路。目前可利用现有编辑器功能，一些编辑器插件可能支持基于 `///` 注释的简单悬停提示，这样可以提供即时在线的辅助信息。并且还可以提供 URL 地址查阅你所用关联的类型信息文档。

Foundations 文档中集中介绍了 Typst 提供的基础数据类型，除了以上几种，还有一些分布在各个模块的文档中：

- #dt_function -- 这是个特殊的类型，函数它确实可以看作是一种类型，一种代表可执行代码的类型。事实上，Typst 中的函数是一个符合数学函数概念的映射：将输入参数映射到一个返回值。
- #dt_arguments -- 函数的参数也是一个类型，它用来捕捉参数并将其传递给函数体。
- #dt_array -- 数组是内存中连续的一段存储区，存储相同类型的元素。需要注意的是，Typst 的数组本质上是异质（Heterogeneous Array），这意味着一个数组可以同时容纳任何类型的值，没有任何限制。比如 `#array(("a","b", 3)).at(2)` 这个数组相关表达式中同时包含了字符串 (str) 和整数 (int) 两种类型。完全可以在同一个数组中混合使用字符串、整数、浮点数、布尔值、内容块 (content)，甚至是另一个数组。Rust 源码的实现来看，Array 结构体可以被视为 Value 类型的一个切片 (as_slice(&self) -> &[Value]) 。这意味着，数组内部存储的并不是具体类型的原始数据，而是指向 Value 这个枚举类型的指针或引用，也就是数组字面量中的 "a","b", 3 等等数据。这是数据通过对应的 Value 实例引用，它包含了具体的值以及它的类型信息。
- #dt_bytes -- 同样是内存中连续的存储空间，保存一系列字节数据，完全可以看作是字节数组。
- #dt_dictionary -- 字典类型存储的是键值对，比如 #tblue[#(a:1, b:2)]，形式上可以看作是给数组增加了元素命名特性的数据类型，但是算法实现逻辑上完全不同，是基于 hash 函数映射 key 到 value 所在地址的一种快速读写的数据结构。
- #dt_datetime -- 用于表达日期和时间的类型，两个 datetime 差值就是 duration 类型。
- #dt_duration -- 表达时长的类型，可以表现一个正或负值的时间跨度。
- #dt_decimal -- 定点十进制数（fixed-point decimal number），属于数值的一种，一般不像 int / float 等等由 CPU 直接提供运算支持，而是通过软件算法实现精度、范围都更宽的数值表达。因此代价就是运算会比 float 慢（软件算法）。官方强烈推荐像 decimal("3.14") 这样从字符串字面量构造 decimal，可以完整保留所有小数位。从 float 构造（decimal(3.14)）是不精确且被明确警告的，因为 float 本身可能已经丢失了精度。精度限制在 28 到 29 位有效数字。它的取值范围极大，最大值约为 $7.9 × 10^28$，但不支持 inf（无穷大）或 NaN（非数字），溢出会直接报错。
- #dt_path -- 路径类型本身是字符串，但是这个字符串指向系统存储器中的一个文件。
- #dt_regex -- 正则表达式（regular expression）类型对应的是正则语言解析器——专用用于字符处理的工具。
- #dt_version -- 用于表达版本号的数据类型，可用 major, minor, patch 访问版号的前三个值；
- #dt_bool -- 布尔值（Boolean），只有 true 和 false 两种状态。
- #dt_auto -- 一个只有单一值的类型，表示“自动处理”，也就是为程序中提供智能默认值（smart default）。典型的应用就是控制 text 渲染方向，文本的 dir 属性可以设置为 auto 或者 direction 类型。默认就是自动处理，一般常用语言比如中文环境下就是 ltr: Left to right 从左到右的风格。
- #dt_none -- 一个只单一值的类型，表示“没有”的类型，和 JavaScript 中的 undefined，Python 中的 None 类似。

Typst 为不同类型提供的内置的方法，比如整数有 bit-or / bit-and / bit-not / bit-xor 等等按位运算。有了数据类型，就可以通过变量来使用这些数据。这些变量与相应的逻辑组合起来形成表达式 (expressions)，然后再组成句子（statements）——和每一种语言一样，句子是语言作为交流工具的核心单位。


== Data Types Implementation In Rust <dt_in_rust>

从软件设计角度上理解，Typst 数据分类可以按具体值和结构作为分类方法，也就是#tolive[值类型]（Value Types）和#tblue[引用类型]（Reference Types），这是经典的数据类型分类法，值与结构的差别是简单与复杂的分界线。具体来说，#tolive[值类型]就是计算机硬件实现层面上直接提供运算能力支持的类型，这些类型也称原始值类型（primitive value types）。比如整数、浮点数（包括双精度浮点数）都是 CPU 可以直接运算处理的，其次逻辑运算也是基于数值之上提供的，计算机本身就是数值处理机器。那么，软件技术的发展必然需要突破这些原始值数据类型，走向更广阔的数据结构与算法科学领域。这就是数据的抽象模型，最简单的抽象数据类型可能要算在数组头上了，因为它是如此直观——计算机内存中连续的一段空间，用来保存同样大小的数据（它们称为数组的元素），以至于数组都不能算是区分#tolive[值类型]和#tblue[引用类型]的标志性类型。

在面向对象编程发展早期，区分数据类型的用词是 Data Types 和 Object Types。它们为面向对象编程模型服务，其中 Data Types 关系的是数据的存储和表示（How to store），Object Types 关系的是数据的行为和语义（What to do）。它们的设计来源分别源自计算机硬件、内存布局、编译器实现，以及问题域建模、业务逻辑、真实世界实体。从这个角度看，数据类型就开始以简单类型到复杂类型之间做分类。

Typst 使用 Rust 语言实现的类型系统则更接近于函数式语言的值语义（value semantics）模型，而不是像流行的 C++/C\# 语言那样的值类型、引用类型二分法。从源码角度看类型分类，Typst 的源码中，所有值的核心类型是 Value 枚举类型（enum），定义在标准库的 _foundations/value.rs_ 文件，可以将 Value 看作是 Typst 脚本中所有类型的生身父母。从这个 Value 结构可以看出，Typst 类型系统的分野不在值与引用，而在直接存储与引用计数。Rust 的经典所有权机制是借用检查（Borrow Checking），但 Typst 的 Value 使用了引用计数（Reference Counting）。

从源码可以清楚看到，Value 枚举中没有任何一个变体是传统意义上的对象——没有 Class、没有 Object、没有虚函数表指针、没有继承链，这也是 Typst 函数式编程语言的特质体现。从代码文档中的 A computational value 描述和 `Value` 枚举结构的设计可以归纳出，Typst 的类型系统与其它语言的最重要的区别特征：

+ Type（类型）是静态分类，编译时概念，Typst 是动态类型，运行时也有类型信息；
+ Object（对象）是状态、行为双层属性，有身份（identity），Typst 的值没有独立类型身份，只有内容；
+ Value（值）就是数据本身，隐含类型，可比较，不可变，这也是 Typst 采用的类型概念。

在经典的面向对象理论中，对象（Object）由状态、行为（Beheavior）和身份（Identity）三要素构成。这一定义最早由《设计模式：可复用面向对象软件的基础》（Design Patterns: Elements of Reusable Object-Oriented Software）一书明确阐述。面向对象编程这一模式思维直接受到建筑领域的启发——模式语言（A Pattern Language by Christopher Alexander）。这些关键信息于 Typst 类型系统中都不存在。Typst 类型系统的可计算性有三层核心含义：可计算性（Computable）、可求值性（Evaluable）、可组合性（Composable）。可组合性直接在 `Rel<Length>` 源代码上体现，Rel 是组合主体，Length 是客体（被组合）。Value 意味着值语义（Value Semantics）、不可变性（Immutability） 、无身份负担（No Identity Burden）。也就是说内容相等就是相等、变量没有可变状态（只是变量符号可以重新绑定）、可以自由复制和传递（无类型身份负担）。Typst 虽然没有多线程，但这个 Value 设计让未来的并行渲染成为可能——不可变值天然线程安全。这一切意味着你在编写 Typst 完全可以也应该拥抱这种更安全的编程范式——数据驱动（Data-Driven）。

```rs
/// A computational value.
#[derive(Default, Clone)]
pub enum Value {
  #[default]
  None,                 // The value that indicates the absence of a meaningful value.
  Auto,                 // A value that indicates some smart default behaviour.
  Bool(bool),           // A boolean: `true, false`.
  Int(i64),             // An integer: `120`.
  Float(f64),           // A floating-point number: `1.2`, `10e-4`.
  Length(Length),       // A length: `12pt`, `3cm`, `1.5em`, `1em - 2pt`.
  Angle(Angle),         // An angle: `1.5rad`, `90deg`.
  Ratio(Ratio),         // A ratio: `50%`.
  Relative(Rel<Length>),// A relative length, combination of a ratio and a length: `20% + 5cm`.
  Fraction(Fr),         // A fraction: `1fr`.
  Color(Color),         // A color value: `#f79143ff`.
  Gradient(Gradient),   // A gradient value: `gradient.linear(...)`.
  Tiling(Tiling),       // A tiling fill: `tiling(...)`.
  Symbol(Symbol),       // A symbol: `arrow.l`.
  Version(Version),     // A version.
  Str(Str),             // A string: `"string"`.
  Bytes(Bytes),         // Raw bytes.
  Label(Label),         // A label: `<intro>`.
  Datetime(Datetime),   // A datetime
  Decimal(Decimal),     // A decimal value: `decimal("123.4500")`
  Duration(Duration),   // A duration
  Content(Content),     // A content value: `[*Hi* there]`.
  Styles(Styles),       // Content styles.
  Array(Array),         // An array of values: `(1, "hi", 12cm)`.
  Dict(Dict),           // A dictionary value: `(a: 1, b: "hi")`.
  Func(Func),           // An executable function.
  Args(Args),           // Captured arguments to a function.
  Type(Type),           // A type.
  Module(Module),       // A module.
  Dyn(Dynamic),         // A dynamic value.
}
```

从 Value 枚举的变体（variants）来看，Typst 的类型可以这样分类：

+ 原子值（栈上直接存储，Copy 语义）-- None / Auto / Bool(bool) / Int(i64) / Float(f64)
+ 单位/量纲值（有语义的数值）-- Length / Angle / Ratio / Relative(Rel<Length>) / Fraction(Fr) / Color / Version / Datetime / Duration
+ 引用计数类型（堆上分配，Clone 时引用计数增加）-- Str 字符串 / Bytes 字节数组 / Array 数组 / Dict 字典 / Func 函数 / Module 模块 / Content 文档内容 / Styles 样式集合 / Gradient 渐变 / Tiling 平铺填充 / Symbol 符号 / Label 标签 / Args 参数捕获
+ 元类型 -- Value::Type(Type) 类型本身，Value::Dyn(Dynamic) 动态值（插件系统）；

按照早期的面向对象的分类框架来分析这些类型：

#table(
  columns: 3, stroke: none,
  fill: (x, y) => { if calc.rem(y,2) == 1 {
    color.hsl(80deg, 80%, 96%)
    }},
  table.header()[分类][Value 变体][理由],
  table.hline(),
  [数据], [None, Auto, Bool, Int, Float], [无内部结构，直接对应机器表示],
  [量纲], [*Length*, *Angle*, *Ratio*, *Color*, *Version*, *Duration*], [有语义但仍是"数据"，操作是外部函数],
  [复合], [Array, Dict, Str, Bytes], [容器类型，但仍是数据的被动集合],
  [对象], [*Func*, *Module*, *Content*, *Styles*], [包含行为，但 Typst 通过函数式方式操作],
  [元类型], [Type, Dynamic], [关于类型的类型，纯元数据],
)


从某种角度上看，`pub enum Value {..}` 内存布局有些和数组有些许相似。Rust 中的枚举本质上是一个带标签的联合体（tagged union），这意味着它的内存布局包含了两个部分：标签（Tag / Discriminant）包含一个隐藏的整数值，用来标记当前枚举变体是哪一个；具体的数据（Data）对应一个能容纳枚举中最大变体所需空间的联合体。可以把枚举的内存布局，看作是一个固定大小的标签槽，后跟一个固定大小的数据槽。

枚举类型布局规则还受到内存对齐策略影响，为了让 CPU 高效访问，Rust 会遵循严格的内存对齐规则。一个枚举实例的大小和布局受到内存对齐的影响因素有：数据大小（size）方面，必须是对齐（alignment）的整数倍；对齐（alignment）量等于枚举类型所有变体中最大对齐值。例如，一个包含 u32（需要进行 4 字节对齐）和 u8（一个字节对齐）的枚举，其对齐值是 4 个字节。为了满足对齐，编译器会在必要时插入填充字节（padding），这会导致内存中出现空隙。从对齐后的结果来看，数组和枚举类型它们的元素都是依次排列，对齐后的枚举变体都占据同样的字节数量，也就是说实际上每个元素都在物理上是相同大小。因为每个枚举值都拥有这个相同大小的“槽”，所以它们在内存中确实像一个数组一样被连续、均匀地放置。这让编译器能用高效的利用 CPU 索引偏移量寻址（`base + index * size`）来快速定位和访问它们。

如果 enum 标记的是同一类型，比如以下 `UnityEnum` 的变体都包含同一类型，这中情况 Rust 编译器可以省略标签（tag），利用数据本身的无效位（invalid bit patterns）来区分变体。也就是内存布局中不需要设置标签槽，对于大量的代码和数据对象的创建而言，这省下来的以丁点内存收益都会被成千上万倍、甚至是指数级别的增长。实践中，更常见的枚举类型是包含不同类型但大小相同的指针。

```rust
enum UnityEnum {
    A(i32),
    B(i32),
    C(i32),
}

enum PtrEnum {
    A(Arc<String>),
    B(Arc<Vec<u8>>),
    C(Arc<HashMap>),
}
```

#{set text(size:8pt,)
table(
  columns: 5, stroke: none,
  fill: (x,y) => if calc.rem(y,2) == 1 {color.hsl(70deg,80%,90%,)},
  table.header([枚举类型],[变体],[数据],[优化策略],[实际大小]),
  table.hline(),
  [`enum { A, B, C }`],                [3],[0 字节],[ZST 优化],[0 字节],
  [`enum { A(i32), B(i32), C(i32) }`], [3],[4 字节],[同一类型，标签嵌入无效值],[4 字节],
  [`enum { A(Arc<T>), B(Arc<U>) }`],   [2],[8 字节],[指针标记，标签编码在空闲位],[8 字节],
  [`enum { A(Box<T>), B(T) }`],        [2],[可变],[必须存储标签],[16+ 字节],
)}

标签嵌入无效值是非常明智的优化策略是，i32 的所有 2^32 个位模式都是有效的，但是 Rust 编译器知道它自己不会用到 i32 某些值，比如 -2^31 到 2^31-1 之外的值。因此，它可以借用这个数据槽的一部分（比如最高位或某个特殊值）来编码 A、B、C 这三种状态。实际大小是 4 字节：因为没有额外的标签槽，所以枚举的大小就等于其内部数据的大小。Rust 文档中使用 invalid bit patterns 来描述这种编码标签（tag），或者枚举标签移除优化（Enum Discriminant Elision）。Rust 官方将这种利用“无效位”来优化枚举布局的行为统称为 Niche空位填充，空位优化（Niche Optimization）。或者更精炼地说数据标签化（Data-as-Tag）或无标签枚举（Tagless Enum），等等都是指同一回事。论文中还可能看到更技术化的表述：利用类型在内存对齐或有效值域中存在的冗余位（redundant bits / niche bits）来存储变体标识符。

Rust 提供了以 NonZero 为前缀命名的系列类型专门用来做非零值类型（枚举变体）的优化，比如 `NonZeroI32` 是一个保证其值永远不会为 0 的整数类型。`NonZeroI32` 本身和 i32 一样占用的 4 个字节，但是 0 值这个位模式是永远不会出现的，所以编译器就可以利用这个“无效态”来编码变体信息：值 > 0 时解释为变体 A；值 < 0 解释为变体 B；值 == 0 时解释为变体 C（这个值原本是非法的，现在被用来当作标签）。优化结果就是 `MyEnum` 的大小就是 4 个字节，和 i32 本身一样大。它既没有额外的标签槽，也无需任何填充。经过零值优化的枚举变体，内存布局中没有了标签这个额外的类型专用信息块，真正做到了隐含类型：数据即类型。

```rust
use std::num::NonZeroI32;

enum MyEnum {
    A(NonZeroI32),
    B(NonZeroI32),
    C(NonZeroI32),
}
```

另一种指针标记（Pointer Tagging）优化是利用指针的对齐特性（内存地址对齐），对于包含指针的枚举，Rust 同样可以应用这个原理，而不仅限制于普通类型。

```rust
use std::sync::Arc;

enum PtrEnum {
    A(Arc<String>),
    B(Arc<Vec<u8>>),
}
```

这里按照当前通用的 64 位系统来讨论。Rust 的智能指针之一，原子引用计数（Atomic Reference Counted）内部是一个指针，一个指针通常是 8 字节对齐的。这个步进值意味着指针地址的低 3 bits 永远是 0，因为对齐地址的步长 2^3 = 8 对应的就是这三个比特，编译器可以利用这几位空闲位来编码变体信息。按照地址的低 3 bits 的值标记不同的枚举变体：000 可以表示这个指针就是一个普通的 Arc，被解释为变体 A； 001 逻辑上解释为变体 B。所以 3 bits 就可以标记 8 个变体类型。

需要强调的是，实现枚举标记类型时，编译器在安排 CPU 通过指针访问内存时，会先对地址进行位掩码（Bit Masking）操作，然后再去访问。这里就涉及到指针值与所指向的物理地址之间的差异，64 未系统内存对齐后的地址中低 3 bits 中记录的标记信息，经过位掩码处理后就被抹去——设置为 0 值。也就是说，通过指针标记的枚举变体，它的地址（指针值）包含了实际地址和 3 bits 标记信息。


== Typst Scripting

正如前文基础部分所述 ⟨@basics[Basics]⟩，Typst 文档中的表达式或语句处在三种模式中的一种：

#example(```
Typst sys: v#sys.version #sys.inputs 
/* Code Mode -   Prefix the code with #    */\
                              1 + 2 = #(1 + 2)\
/* Math Mode - Surround equation with $..$ */
/* Markup Mode - Surround markup with [..] */
                          #let name = [*Typst!*]
                          It's name $-->$ #name
```, fontsize: (9pt, 9pt), size: (60%, 35%))

以下代码片段用 `#let` 命令来定义变量，这里的等号称作绑定（Bindings）而非赋值。一次绑定多个变量（一个等号）称为解构（Destructuring）。另外使用 lorem 命令生成用于测试的无语义的文本。定义好的变量，就可以像内置命令那样使用 `#variable` 语法将变量内容输出。这些基本数据可以使用 `#type` 命令查看，还可以使用正则表达式（regex）对字符串进行处理。输出内容中的圆括号表示一个数组（array），这是是可变结构，数组字面量使用圆括号表示，圆括号还用于表达式的分组。与数组相对的一个概念，是元组（tuple），元组是一种不可变、固定长度的数据结构，主要用于参数传递。在 Typst 里，如果你写 `#let a = (1)`，这不是一个只有一个元素的元组，它就是一个整数 1（括号只是数学上的分组）。如果你想写一个只有一个元素的元组，必须加一个尾随逗号，像这样：`#let a = (1,)`。花括号 { } 用于在代码模式中创建一个代码块（code block），它的主要意义是将一组表达式组合成一个复合表达式，并将其作为一个整体来求值。

#example(`
#let (pi, year, name) = ({3.14}, 2026, "张三")

- Type of *Hello!*    is #type([*Hello!*]) 
- Type of *#pi*       is #type(pi) 
- Type of *#year*     is #type(year) 
- Type of *"#name"* is #type(name) 

#let body = [你好，#name。] + lorem(20)
#show quote: it => {
  block( inset: 1em, 
    stroke: (left: 2pt + blue, right: 2pt + blue),
    {it.body; align(right)[ $-->$ #it.attribution ]}
  )
}
#quote(attribution: [From Jeango])[ #body ]
`, fontsize: (9pt, 8pt), size: (100%, 35%))


Typst 提供高级语言中常用的解构赋值（destructuring），准确地说是绑定 (binding)，将等号右侧的内容与左侧的变量符号绑定。一旦两者绑定，就不能更改，除非使用 let 命令重新绑定。下划线表示忽略某个值。

#example(`
#let (________, y, z) = (1, 2, 3) 
y is #y \ z is #z
`, fontsize: (10pt, 9pt), size: (100%, 35%))

无序列表可以 \#list([A], [B]) 这样表达，也可以等价表达为 \#list[A][B]。有序列表使用 #enum 命令创建，有序列表有自动编号。这两种列表对应标记中的 - + 标记。无序列表（Bullet List）一般有定义“子弹头”的需求，通过 maker 属性就可以实现，传入一个带有多个符号的数组，逐个对应列表各级的子弹头图案。有序列表则通过 enum numbering 属性来控制。Typst 的编号是自动的，可以修改 heading / enum 的 numbering 参数来设置编号的格式，Typst 自动解析其中的各级编号规则和分隔符。

#example(`
#set list(marker: ([•], [=], [\*]))
#set enum(numbering: "I1ai.")
- Bullet list item x
  - Bullet list item y
    - Bullet list item z
+ enum item a
  + enum item b
    + enum item c
    + enum item d
#enum(
  ..range(1,3).map( (it) => [
    enum item #numbering("I.", it)
  ]))
`, fontsize: (10pt, 9pt), size: (100%, 35%))

如果将数据类型比喻为造房子的砂石，那么接下来介绍的这能内容，就可以看作用于粘结砂石的水泥。或者更恰当地说，编程就像写作，数据类型是文字或词汇，而变量、运算符号、流程控制、表达式、语句、代码块，这些可用于编程的“材料”就是文学修辞手法。另外还需要一些将代码组织起来的方法，这样才能像写文章一样编写一个结构良好的程序（这里就是一个排版程序）。组织代码的形式有多种，在通用编程语言中一般会提供函数结构、类对象、继承机制、泛型、模块、代码包等等不同形式，它们既是代码组织方法，同时也是提升代码复用效率的工具。Typst 中可用来组织代码方式包括了通用的函数、模块、代码包，这使得它可以用在超级复杂的排版项目中。

所有可用运算符号（Operators）参考如下表 <operators>

```
[Operator] [Arity] [Precedence] [Effect]
-           Unary       [7]     [Negation],
+           Unary       [7]     [No effect (exists for symmetry)],
*           Binary      [6]     [Multiplication],
/           Binary      [6]     [Division],
+           Binary      [5]     [Addition],
-           Binary      [5]     [Subtraction],
==          Binary      [4]     [Check equality],
!=          Binary      [4]     [Check inequality],
<           Binary      [4]     [Check less-than],
<=          Binary      [4]     [Check less-than or equal],
>           Binary      [4]     [Check greater-than],
>=          Binary      [4]     [Check greater-than or equal],
in          Binary      [4]     [Check if in collection],
not in      Binary      [4]     [Check if not in collection],
not         Unary       [3]     [Logical "not"],
and         Binary      [3]     [Short-circuiting logical "and"],
or          Binary      [2]     [Short-circuiting logical "or"],
=           Binary      [1]     [Assignment],
+=          Binary      [1]     [Add-Assignment],
-=          Binary      [1]     [Subtraction-Assignment],
*=          Binary      [1]     [Multiplication-Assignment],
/=          Binary      [1]     [Division-Assignment],
```

逻辑运算符号 `and / or / not / not-in`（没有 xor）只能参与布尔值的运算，数值使用关系运算符号，其结果为 boolean 类型，其值有 `true` 和 `false` 两种。数值的 bit 位运算使用 int 类型提供的相应的方法：`bit-and / bit-or / bit-not / bit-xor / bit-lshift / bit-rshift`。Typst 支持 0b / 0o / 0x 这样的数值前缀表示数值字面量的进制（binary / octal / hexadecimal）。以下使用断言函数呈现部分逻辑真值表达式：

#example(```typ
#assert( -0 == 0)
#assert( 1 > 0 and -1 < 0)
#assert( true or false)
#assert(     not false)
#assert( 1 not in (-0, 0))
#assert( 1.bit-and(0b10) == 0)
#assert( 1.bit-or(0x10) == 17)
```, fontsize: (9pt, 9pt), size:(60%, 36%))

除了以上这标准的逻辑运算，Typst 还为 selector 这样的类型提供相应的逻辑方法，以便处理文档中的特定对象。

```rust
#[ty(scope, cast)]
pub enum Selector {
    Or(EcoVec<Self>),
    And(EcoVec<Self>),
    Before { selector: Arc<Self>, end: Arc<Self>, inclusive: bool },
    After { selector: Arc<Self>, start: Arc<Self>, inclusive: bool },
    Within { selector: Arc<Self>, ancestor: Arc<Self> },
}
```

#example(```typ
Strong *emphasis* that does not count.

- An *important* *key* word
- Another *key* word

Strong key in lists:

#context {
  query(selector(strong).within(list))
    .filter(it => it.body.has("text") and it.body.text in ("key", "emphasis"))
    .map(it => it.body) // .join[, ]
}

#let count(sel, body) = context {
  let n = query(selector(sel).within(here())).len()
  [#body (#n matches)]
}

- #count(emph)[Has _two_ matching _elements_]
- #count(strong)[Has *one* matching element]
```, fontsize: (9pt, 9pt), dx: 3em, size:(56%, 50%))


条件表达式语法如下，因为 [] 和 {} 分别表示标记块和代码块，所以各个分支可以接这两种结构。

```typ
if condition {..}
if condition [..]
if condition [..] else {..}
if condition [..] else if condition {..} else [..]

#if 1 < 2 [ This is shown ] else [ This is not. ]
```

循环控制（Loops）是编程语言的基本能力，Typst 提供了 for 循环和 while 循环。循环体内可以使用 `break` 打断循环或者使用 `continue` 跳过当前这轮。通过以下代码片段可以看到，根据不同的循环体，输出了不同结构的内容。

#example(`
#for c in "ABC" { ("#c is a letter.",) }\
#for c in "ABC" [ ( #c ) ]

#let n = 2
#while n < 10 {
  n = (n * 2) - 1
  (n,)
}
`, fontsize: (10pt, 9pt), size: (100%, 35%))

// Output: 
// (
//   "#c is a letter.",
//   "#c is a letter.",  
//   "#c is a letter.",
// )
// ( A ) ( B ) ( C )
// (3, 5, 9, 17)

For loops 作为最常用的流程控制结构，它有多种用法，但是其本身为遍历有限序列而设计，不能直接进行无限循环：

+ for value in array {..}            #h(5.8em)迭代数组；
+ for pair/(key, value) in dict {..} #h(2.0em)迭代字典键值对（key-value pairs）；
+ for letter in "abc" {..}           #h(5.8em)迭代字符串（逐个字符）；
+ for byte in bytes("😀") {..}       #h(3.4em)迭代字节数据；

Typst 为了方便标记文本的处理，对乘法运算符逻辑设计也做了优化。比如  `(0.6em) * 3` 执行数值乘法，`("💤",) * 3` 执行的数组元素重复叠加（变成 3 个元素的数组）。这里的 `(0.6em)` 中的括号是分组括号，用于明确运算顺序，执行的是长度单位的乘法，结果是 6.6em。另一个 `("💤",)` 是一个单个元素数组，尾随逗号强调这是一个数组字面量，而不是分组括号。执行操作符对数组执行重复操作，生成一个包含 3 个相同元素的数组 #{("💤",) * 3}。

#let Function  = link("https://typst.app/docs/reference/foundations/function/")[Function]
#let Arguments = link("https://typst.app/docs/reference/foundations/arguments/")[Arguments]

如后面深入 Typst 状态机一节内容所述 ⟨#ref(<pure_function>, form: "page")⟩，Typst 的函数就是一种将输入参数映射到输出值的纯虚函数。定义函数就是将函数名、形式参数列表和一组 Typst 代码绑定在一起，和变量的绑定关系一样。从这个角度理解，定义函数就是在 binding template，将一个模板绑定到一个被称为函数的符合上。Typst 将参数列表 #Arguments 也看作是一种数据类型，它为函数包装参数，供函数体的代码使用。中文“参数”一词可以有两层含义，在定义函数时，其参数列表的项称为形式参数（parameters），所谓形式，就是它的语法结构要求按这样的格式声明。在调用函数时提供的参数称为实参（arguments）。形式参数定义方式有两种：#tblue[占位式]或#tolive[命名式]（positional or named）。#tblue[占位式]只需要填写参数名称即可，#tolive[命名式]则是提供参数名同时还指定默认值，且不能出现在#tblue[占位式]参数的前面。参数的处理有两种对应的形式，实参可以使用 ..spread operator 将数组元素扩散作为函数的参数，形式参数可以使用 ..sink operator 接收（收集）多个实参，实现可变参数的函数，只能出现在形式参数列表的#tblue[占位式]参数后面（仅此一个变长参数）。通过以下代码片段就可以掌握 #Function 的基本使用技巧。 <fun_scripting>

#example(`
// Argument Sinks with ..sink operator:
#let format(title, ..authors, star:"") = {
  let by = authors.pos().join(", ", last: " and ")

  [*#title* #star \ _Written by #by;_]
}

// Parameters Spreading with ..spread operator:
#let names = ("ArtosFlow", "Jane", "Joe")
#format(..names, star:emoji.star, "Jack")
`, fontsize: (9pt, 12pt), size: (100%, 35%))

在使用 VScode 这样的智能提示代码中，#tblue[占位式]参数，会特别显示为高亮颜色，编写代码时就不要将它们当作#tolive[命名式]参数来处理，如果按照文档显示的那样写上参数名称，反而导致出错，不认识相应的命名参数。比如，scale 函数，它的缩放比例参数就是#tblue[占位式]，应该直接指定缩放比例 `#scale([scaled],50%)`，不需要指明 fractor 参数名称。官方文档并没有很明确指出这些区别，这回导致部分用户的困惑。

由于 Typst 需要考虑到文档标记中便利的函数调用，同时便于处理大量的标记内容，Typst 优化了传递主要的参数——也就是传递 Markup 文本的那个参数，通常命名为 body / content 或者 children (定义为 ..sink 参数)，只需要在调用函数时，在参数列表的圆括号后使用方括号来包裹需要传递的标记文本。这些名称只是约定并非语法要求，Typst 会自动将标记文本正确传入。这些不同的参数名表明了函数可以接收一个或一组 `content`。以下代码片段演示了 grid 函数两个的 children 参数的传递方式，它意味着接收多个标记文本，用于填充到单元格子中。使用优化结构传递标记文本时，注意圆括号和方括号不能有空格（空格本身也是标记文本），且方括号之间也不能有空格，像这样：#tblue[grid(...)[1][2][3]]。对于那些参数全都可选的又或者只有 body / children 参数的函数，还可以省略圆括号，直接方括号传递标记文本，像这样 `#strong[Bold]` $-->$ #strong[Bold]。

#example(`
#align(center, {
  set par(spacing: 4pt)
  grid(columns:(1fr, 50%, 1fr), fill: (color.aqua, none))[1][2][3]
  grid(columns:(1fr, 50%, 1fr), fill: (color.aqua, none),[1],[2],[3])
  let tyellow(body) = text(fill: rgb("#aaac00ff"), body)
  tyellow[Yellow Text Styling]
})
`, fontsize: (8pt, 8pt), size: (100%, 35%), alignment: top + right)

匿名函数（Unnamed function）使用非常多，它的标志符号是 `(...) => ...`，如果圆括号只接收单个参数，就可以简化为 `x => ...` 形式。匿名函数和 show 规则搭配使用时，可以实现一种讨巧单次运行的函数。事实上它是通过对文本进行的宏替换完成的，遇到与 `show "text"` 相匹配的文本内容时就会调用绑定的匿名函数。因此，多分同样的文本就可以触发多次运行。以下演示一个匿名函数的定义与运用：

#example(`
#{
  let do(unf) = unf(..(1,2))
  [do((x, y) => x + y) = #do((x, y) => x + y) \ ]

  show "once?": it => [#it #it #it]
  [once? once?]
}
`, fontsize: (9pt, 9pt), size: (64%, 35%) )

函数的返回值可以通过 `return` 语句显式返回，也可以隐式地将最后表达式的结果作为返回值。以下将以命名函数与匿名函数结合起来做演示。注意 retfn 返回的是一个匿名函数，后续调用 `#retfn[I]` 是省略圆括号的表达，后面的圆括号是调用返回的匿名函数。

#example(`
#let retfn(it) = () => return (strong(it),) * 3
#retfn[I]().join()

#let retit(it) =   return (strike(it),) * 3
#retit[I].join()
`, fontsize: (9pt, 9pt), size: (65%, 30%), )

结合前面循环体的内容，`return` 和 `break`、`continue` 都有打断或跳过循环的作用，它们的差别一方面体现在目的的不同，另外一方面还体现在对返回值处理上的不同。返回语句 `return` 是专用的，也就是说使用它就只会返回这个语句所指定的值，其它在堆栈上处理过的且可能成为返回值的那些数据将被丢弃处理。Typst 是可以在标记模式、代码模式、数学模式（#link(<Typst_Modes_Switch>)[Typst Modes]）之间穿行的，代码模式中嵌入的标记内容会按层次返回，但是一但使用 `return` 语句，这些内容将全部丢弃。

接下来，设计一个函数用来处理文档中那些自解释（self-explanatory）的代码片段，在文档编程中，这是很常用的一种写作工具。这个函数接收一份代码片段，然后创建两列的布局，分别渲染高亮处理的代码片段，在另一列呈现代码片段的运行输出内容。这样包含了代码和对照输出的文档，阅读起来就很方便理解。就像上面带有输出的代码片段展示效果一样。如果以下 example2c 实现中采用 columns 分栏方式，那么没一栏的宽度将平均分配，对于一些示范代码和其输出内容不平衡的情况，就不方便进行手段调整。更好的实现方式是使用一个 100% 宽度的 block 容器，内部使用两个子容器来装示范代码以及其输出文本。可以分别对这两个容器使用 placee 进行绝对定位控制，包括独立控制大小比。

````typ
/// Usage:
/// #example2c(``` [#sys.version] ```)
/// #example2c(  ` [#sys.version] `  )
/// #example2c(    [#sys.version]    ) 
/// #example2c(      sys.version     , fontsize: (8pt, 8pt)) 
#let example2c(source, langtype: "typ", fontsize: (10pt,10pt), size: (50%, 50%),
  insetA: (x: 0pt, y: 0pt, right: 0pt, bottom: 0pt),
  insetB: (x: 0pt, y: 0pt, right: 0pt, bottom: 0pt)) = {
  let (codeblock, output) = if (
    type(source) == content and source.has("text") // raw text block
  ) {
    let hnl = source.text.slice(0,1) == "\n"
    let it = if hnl { source.text.slice(1) } else { source.text }
    ( raw(it, lang: langtype), eval("["+source.text+"]"), )
  } else {
    ( repr(source), source )
  }

  block(breakable: false)[
  // #columns(2)[
  #grid(columns: size)[
    #rect(
      fill: rgb("#7fdbff50"),
      box( inset: insetA, text(size: fontsize.at(0), [#codeblock]))
    )
    // #colbreak()
  ][
    #box( inset: insetB, text(size: fontsize.at(1), [#output]))
  ]
  ]
}
````

本文档就是采用这种方式处理代码与其输出内容对照展示，这种需求在编写程序文档或教材中应用特别多。当然，还有其它方式可以处理这种需求，以下代码片段就是摘录自 CeTZ 绘图库中的文档处理脚本，它直接采用 show rules 来处理代码块，然后通过 `render-example` 函数调用 Typst 内置的 `eval` 函数对文档中的代码片段进行求值，并见输出内容（包括图像）输出到文档中。CeTZ 本身是非常优秀的绘图库，基因源自 LaTeX 平台中的 TikZ 绘图库，其文档内容也很全面，CeTZ 文档本身的处理就是一个非常值得学习的 Typst 编程案例。

````typ
  /// Render an example side-by-side with its source code.
  #let render-example(code, vertical: false) = {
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

  #show raw.where(lang: "example"): it => render-example(it.text)
  #show raw.where(lang: "example-vertical"): it => render-example(it.text, vertical: true)
````

大规模代码的组织涉及到一个基本的要求：可阅读性。单就函数调用关系中的参数关系而言，目前 Typst 也只做到了“规则命名+默认参数”的约定。Typst 社区有一套约定俗成的、便于人类阅读的文档注释格式，它目前不是被 Typst 编译器或语法提示工具官方支持的、可被机器解析的格式。但是 Typst 社区这种语法被 tinymist 等编辑器工具采纳，作为提供悬停提示、自动补全等功能的依据，进一步推动了其普及。这个格式的主要推动者是 Mc-Zen 开发的 #link("https://typst.app/universe/package/tidy/")[tidy] 文档工具包，它的目标是在 Typst 中为 Typst 模块生成文档。这是 Typst 社区为解决代码文档可读性标准化问题而自发形成的一种实践。它并非官方设计，而是由社区驱动，其中 tidy 包扮演了核心角色。直接启发 tidy 制定注解文档格式的灵感直接来源于 Java 的 Javadoc、Rust 的 rustdoc 等语言生态中成熟的文档注释系统。比如定义如下的一个 typed 函数，当用户调用这个函数时，只要编辑器支持 LSP 智能提示，就可以在光标悬停在调用处的 "typed" 字符上获取到其类型提示。


#example2p(```
/// Function typed in comment
///
/// - a (int): a is an parameter
/// -> content
#let typed(a) = {
  [#(2*a) -- not anything more than useful]
}
#typed(1rad)
```)[
typed(a: angle | int) -> content

a is an parameter

Function typed in comment
]

以上代码片段展示了注解过的函数会在 VS Code 上安装了 Tinymist LSP 扩展后获得相应智能提示。这是 tinymist 等工具对函数体进行静态分析后，自动推断出的签名。根据调用函数是使用的参数类型不同，推断结果也会随着更新。它检查了代码 `a` 变量，发现 `(2*a)` 被插值到了内容块中，因此推断参数 a 的类型可能是数值或数组（乘法表示倍率增长）。所以它将 a 的类型推断为 `angle | int` 的联合类型。同时，它推断函数的返回类型也是 `content`。可惜的是 Tinymist 推断能力有限，准确率并不高。

#table(
  columns: 2, stroke: none,
  table.header()[*Deduction*][*Tinymist LSP Explained*],
  table.hline(),
  [`#(2*a)`],       [#state-miss - typed(a: array | int) -> content],
  [`#(1deg + a)`],  [#state-fail - typed(a: int) -> content],
  [`#{1mm * a}`],   [#state-pass - typed(a: int) -> content],
)

#let Roadmap = link("https://typst.app/docs/roadmap/")[Roadmap]
#let TypesContext = link("https://laurmaedje.github.io/posts/types-and-context/")[Types and Context]

作为排版语言，Typst 确实远远没有通用编程语言的复杂度。但是要实现丰富的编程特性还有很长的路要走。目前还不支持自定义类型，#Roadmap 页面上 Scripting 部分显示一些非常重要的编程特性还没有实现：

- Function for debug logging
- Custom types (that work with set and show rules)
- Type hints
- Function hoisting (if feasible)

但是 Laurenz's Blog #TypesContext (September 4, 2023) 提出类型系统的设计想法了，也就是往面向对象编程的方向前进。关于元素类型系统的构想，就是如何实现将元素作为类型而非函数。当前 Typst 能做的 heading("Title") 这种是函数调用，提议设计 heading { level: 1, body: "Title" } 是类型实例化。将文档元素变成类型，这个建立类型模型就涉及字段访问、作用域绑定、可选的默认 show rule 等等。如果未来实现了自定义类型（User-define Types），那么很可能以下代码就可以合法运行了：

```typ
#type point {
  field x
  field y

  let zero = point(0, 0)
  let add(a, b) = point(a.x + b.x, a.y + b.y)

  show: it => block[#it.body]
}

#let z = point.zero
#let a = point(2, 3)
#let b = point(1, 4)
#let r = point(3, 7)

#assert.eq(a.add(b), r)
#assert.eq(point.add(a, b), r)
```

Laurenz 最新的博文 Evolving Typst (January 5, 2026) 深入探讨了 Typst 当前在 0.x 版本阶段面临的稳定性与创新之间的张力，以及他对于如何优雅地管理破坏性变更的思考。这也直接关系到 Typst 类型系统演进的问题。目前 Typst 0.15.0 已很成熟，可投入生产，但因在 0.x 阶段，理论上可以随意引入破坏性变更。随着生态系统，尤其是 Typst Universe 的成长，破坏性变更会严重影响现有包和文档，导致作者在引入改进时变得犹豫。这既保护了生态，也拖慢了项目演进。Laurenz 提出了一个类似 Rust Edition 的机制，但更灵活的包级目标版本（Package Target）：

```toml
[package]
name = "fancy-diagrams"
version = "0.4.0"
entrypoint = "lib.typ"
compiler = { min = "0.15", target = "0.17" }
```

软件包元数据设置编译器版本号选择的两个条件：min 声明所需的最低 Typst 版本；target 声明开发软件包时针对的目标 Typst 版本，编译器会对该包保留该版本的行为，避免破坏性变更影响它。这个兼容行为设计哲学是为平滑过渡，保留几个版本的跨度，给生态迁移时间，而不是永久保留。如果包未指定 target，会触发警告，但允许编译，以兼容现有包。项目本身不设 target，项目默认总是使用最新行为，因为你可以直接修改源码解决软件包兼容问题。


== Modules and Packages

#let Plugins = link("https://typst.app/docs/reference/foundations/plugin/")[Plugins]
#let Modules = link("https://typst.app/docs/reference/scripting/#modules")[Modules]
#let Module = link("https://typst.app/docs/reference/foundations/module/")[Module]
#let Universe = link("https://typst.app/universe")[Universe]
#let Packages = link("https://github.com/typst/packages")[Packages]
#let Templates = link("https://typst.app/docs/tutorial/making-a-template/")[Templates]
#let PPackages = link("https://typst.app/docs/web-app/private-packages/")[Private Packages]

如前文 Typst Scripting ⟨#ref(<fun_scripting>, form:"page")⟩ 所述，#Modules 和 Packages 都是 Typst 组织代码的形式，后者用于在不同项目中复用，而前者则是在项目内复用。每个 \*.typ 脚本（文档）都是一个模块，复杂的文档项目可以将不同的主题分割到不同的脚本文件中。一个模块可以通过多种方式来使用（引用）另一个模块里定义的内容和函数。与代码复用相关还有模板（#Templates），也就一套预先写好的可以套用的 Typst 文档，直接手动复制文件的方式就是最原始的模板操作。Typst 命令行提供的模板支持，配合官方社区分享的模板，就不再需要用手动拷贝文件了，直接通过 `typst init` 命令操作。对于 Typst Pro 收费版，还提出了私有模板的概念（#PPackages），也就是在线项目中用户独享。

```sh
$ typst init -h
Initializes a new project from a template

Usage: typst.exe init [OPTIONS] <TEMPLATE> [DIR]

Arguments:
  <TEMPLATE>  The template to use, e.g. `@preview/charged-ieee`
  [DIR]       The project directory, defaults to the template's name
```

说到底，模板就是 Typst 模块的一种便利化利用，从命令行的支持和社区的分享，形成了一个巨大的软件复用网络。按照官方文档陈述，一个模块可以是以下不同的形式出现。当然也包含模板这种特殊形式，因为它不可直接运行。从某种角度上说，程序包和模板其实是一致性非常高的软件复用方式，只不过程序包直接通过 import 导入（Typst 自动后台联网获取），而模板需要通过命令行或手动获取。

+ 内置模块（built-in）
+ 源自 import 导入的 `*.typ` 脚本文件
+ 源自 import 导入的程序包（间接自程序包 typst.toml 指定的入口文件）
+ 来自插件函数（#Plugins）调用，这种形式是 WebAssembly 字节码文件（`*.wasm`）。

以下是 wasm_minimal_protocol 文档给出的 Rust 语言实现的精简插件代码。使用 `plugin` 函数导入得到的是一个模块对象（module），可以像其它模块那样使用 `import` 导入指定符号。处于安全考虑，WASM 插件运行于隔离环境，禁止了文件打印、读取，或其它类似的 I/O 操作。

```rust
// Rust file
use wasm_minimal_protocol::*;

initiate_protocol!();

#[wasm_func]
pub fn hello() -> Vec<u8> {
    b"Hello from Wasm!!!".to_vec()
}
```

```typst
// Typst file
#import plugin("/path/to/plugin.wasm"): hello
#let p = plugin("/path/to/plugin.wasm")
#assert.eq(str(p.hello()), "Hello from Wasm!!!")
```

大多数编译 (e.g. emscripten, rustc) 都默认支持 #link("https://wasi.dev/")[WASI ABI] 编译输出，但是 Typst 环境中不能直接使用 WASI ABI，需要按照官方 wasm_minimal_protocol 要求编译输出 #link("https://github.com/typst-community/wasm-minimal-protocol/tree/main/crates/wasi-stub")[stub all functions]。所谓“stubber”（桩），其实就是一个精简的引导/跳转/占位程序。插件实现代码中必须导入两个核心函数，使用 #link("https://www.webassembly-wasm.com/webassembly-core-concepts-browser-runtime/webassembly-text-format-wat-basics/")[WebAssembly Text Format (WAT)] 描述如下，分别用于向插件隔离环境中分配的缓冲区写入数据（Typst ➜ plugin ➜ Rust），以及从隔离环境中发送数据到宿主（Typst）。

- `(import "typst_env" "wasm_minimal_protocol_write_args_to_buffer" (func (param i32)))`
- `(import "typst_env" "wasm_minimal_protocol_send_result_to_host" (func (param i32 i32)))`

Typst 的 Wasm 运行时不允许插件导入任何函数，除了以上两个在协议本身用到的函数。但用 WASI 目标编译的插件（尤其是 C/Haskell，Rust/Zig/Go 有时也会）会自动导入一堆 WASI 函数，比如 fd_write、random_get、clock_time_get。Typst 看到这些导入就会拒绝加载。Typst 官方提供的 CLI 工具 wasi-stub 用于将 WebAssembly System Interface (WASI) 编译出的 WebAssembly 模块里所有 WASI 相关导入函数，替换成什么都不做的桩函数（meaningless stubs），让 Typst 能加载它。这个 wasi-stub 工具的做法是扫描 wasm 的导入段，把所有 WASI 相关函数替换成空实现，这样模块不再有非法导入，Typst 就能加载了。

```sh
cargo binstall wasi-stub
wasi-stub hello.wasm -o hello.wasm
```

Typst 提供了一个转换 API（`plugin.transition(function, ..bytes, ) → module`)，用于调用插件中的非纯函数。纯函数（pure function）无副作用（side effects），也就是同样的参数总是可以得到同样的返回值。使用 `transition` 包装后，插件函数就变成一个 module，通过 `get` 函数来调用被包装的插件函数。这个 API 设计定位是跨越插件边界、带状态/副作用处理。对于纯函数，Typst 可以通过重用缓存数据来提高程序效率（直接获取已缓存的数据而非重复使用同样的参数调用纯函数）。但如果插件函数需要函数具有副作用，比如在多次调用间保持状态（比如上下文、缓存、句柄、分配器）、有顺序依赖等等副作用，就需要 transition 包装，它把函数标成非纯函数（impure function），Typst 不会按纯函数方式折叠或缓存，而是按调用顺序触发。

```typ
#let base = plugin("hello-mut.wasm")
#assert.eq(base.get(), "[]")

#let mutated = plugin.transition(base.add, "hello")
#assert.eq(base.get(), "[]")
#assert.eq(mutated.get(), "[hello]")
```

导入函数（import）和包含函数（include）基本用法：

+ include "bar.typ"             #h(4.3em)包含路径指定的模块，在隔离作用域运行并将求值结果插入到当前文档；
+ import "bar.typ"              #h(4.5em)指定路径的模块估值结果插入当前模块；
  - import "bar.typ" as baz     #h(1.0em)使用模块别名导入（模块重命名）；
  - import "bar.typ": baz.a.    #h(1.0em)使用点记号导入内嵌的条目；
+ import "bar.typ": a, b        #h(2.6em)导入指定的变量符号，使用 \* 导入所有变量；
  - import "bar.typ": a as one, b as two #h(2.0em)使用别名导入（符号重命名）；

Typst 脚本通过 include 直接融合到主脚本，被包含的模块运行在一个隔离环境，它不是文件包含 (File Inclusion)，是包含其求值结果，即使是 `#include "@local/example:0.1.0"` 这样包含程序包中的模块也一样，相当于将这个模块当作一个函数运行并取得其输出的内容。所以，include 并不会像 import 那样有可能污染命名空间。它更像一个“沙盒”，它所执行的一切（包括变量定义、`#set` 规则）都会被封闭在自己的世界里，不会对外部文档的命名空间产生影响。被包含文件中的所有代码和定义都不会直接进入当前文件的全局作用域。而使用 import 导入，就会有潜在的符号污染问题，存在同名定义冲突，可能导致脚本运行出错。模块导入 (Module Import)，将文件视为一个独立的命名空间。使得被导入的模块有自己的作用域，导入模块时 Typst 会创建一个新的命名空间（默认），确保了主脚本的符号安全，不会被导入的脚本替换。但是如果通过模块名或别名导入，使用 `import: *` 或 `import: names` 显式引入所有符号或指定符号，就可能覆盖文档自身的符号。

除了通过 WASM 插件向 Typst 运行时暴露符号，Typst 还可以在 Rust 代码中使用 typst-macros 中定义的一系列宏方法标注那些需要导出的符号（标注库）。`#[func]` 会为函数生成一个同名的类型，并实现 NativeFunction，使它能作为 Typst 函数被调用。Typst 会把 Rust 的 snake_case 格式符号名默认转成 kebab-case，也就是类似 my_func → my-func 这样的符号转换，也可以用 `#[func(name = "...")]` 手动指定。类型用 `#[ty]` 导出：比如 `#[ty(scope, title = "String")]`。使用 `#[scope]` 宏可以给类型或函数挂载关联的常量、函数、类型、元素，让它们在该作用域内可见。参考 `sys.version` 的符号相关 Rust 代码：

```rust
//////////// crates\typst-library\src\foundations\module.rs ////////////
use crate::foundations::{Content, Repr, Scope, Value, ty};

#[ty(cast)]
pub struct Module {
    /// The module's name.
    name: Option<EcoString>,
    /// The reference-counted inner fields.
    inner: Arc<ModuleInner>,
}

///////////// crates\typst-library\src\foundations\sys.rs /////////////
use crate::foundations::{Dict, Module, Scope, Version};

/// A module with system-related things.
pub fn module(inputs: Dict) -> Module {
    let typst_version = typst_utils::version();
    let version = Version::from_iter([
        typst_version.major(),
        typst_version.minor(),
        typst_version.patch(),
    ]);

    let mut scope = Scope::deduplicating();
    scope.define("version", version);
    scope.define("inputs", inputs);
    Module::new("sys", scope)
}
```

这些导出的符号会记录到数据表中待 Typst 解析器求值时使用。Typst 的求值器是树遍历解释器（typst-eval），名字解析靠 Scope/Module 这两张表，对符号求值时按 Module → Scope → Binding 的常规路径查找。以求值 `#sys.version` 这个表达式为例：

1.  `sys` 是一个 Module：typst-library 的 sys::module() 构造 Scope，用 scope.define("version", version) 注册绑定，再包成 Module::new("sys", scope)。
2. 全局作用域定义 sys：标准库在初始化时把 sys 这个 Value::Module 定义进全局作用域，所以脚本里能直接写 sys。
3. 求值 `sys.version`：求值器先查 sys 得到 Module，再在模块的 Scope 里查 version，拿到那个 Version 值。

使用 import 导入本地脚本时，模块名称就是文件名（无扩展名部分），这也是 Typst 生成的包装函数名，包装了模块脚本的顶级代码（Module Top-level Function），直接访问文件名就是调用模块包装函数获取其顶层代码的输出内容。模块中所有顶级的变量符号都可以通过模块名访问，模块中通过 import 导入到顶级作用域（相对模块自身）的其它符号，相当于间接导出符号，或者称为重导出（re-export）。简单的模块的编写与导入展示如下：

```typ
// typst_module.typ <<<<<<<<<<<<<<<<<<<<<<

#text[Module Test]
// expose name
#let name = "typst-modes"

// module_test.typ <<<<<<<<<<<<<<<<<<<<<<<
#import "typst_module.typ"

#typst_module       // Output: Module Test
#typst_module.name  // Output: typst-modes
```

对于一个软件包来说，“执行包名”（`#package-name`）意味什么？实际上是在调用包中导出的一个同名函数——Typst 为模块顶级提供的包装顶级作用域的函数，这是使用 import 导入模块的基本原理。这个函数和其它函数一样，也是在作用域的限制下处理 set / show 表达式，调用这个模块包装函数，就是在为模块执行其顶级的代码，和调用其它函数没有区别。简单来说，再编写模板或程序包时，如何处理模块的预设功能是有决定性影响的。以下是三种常见包设计模式，Show 规则中有一种“全能”处理所有元素的能力，就是省略 `#show` 表达式中的选择器，直接跟冒号以及后接规则处理逻辑。官方文档 Styling 中称其为 "Everything show"，`show: rest => ..`。这样的规则下，所有内容都会经过这条规则处理后再流向最终的纸面上。避免使用全能 show 又能将模块设置应用到文档顶级作用域还有一个不是那么漂亮的办法，就是将文档内容整体传递给模块的一个函数中，让模块在自己的函数作用域中处理文档内容。要让包内的设置对整个文档生效，基本做法还是是将软件包内的函数用作文档中 show 规则的处理函数，而不是直接调用，文档负责设置选择器来过滤指定元素共软件包内部函数进行处理。这种处理方式的缺点就是会增加用户的负担，而不是从软件包的开发者这边解决问题。

+ 将配置导出到一个字典对象中，让用户手动应用配置，就像 `#set page(..module.config)` 这样，适合做一些 initializer 做的工作。
+ 调用模块顶级包装函数 `#package-name`，模块顶级代码在模块顶级作用域下运行，结果输出到调用它的位置。
+ 通过全能 Show 规则 `#show: package-name` 将模块设置应用到整个文档，包括调用它的文档中的一起内容；
+ 在全能 Show 的基础上使用 with 组合 `#show: package-name.with(title: "...")` 将用户自己的参数作为默认值；

以下代码片段展示了 show 规则是如何调用函数并将选择器挑选到的元素传递给处理函数的。可以发现，省略函数表达式（包括匿名和命名函数），它是如果自动构造出一个 handler 函数的（这种情况就不能使用参数） 。这里可以将这个函数正式命名为 default show handler，因为官方文档没讲这么细节的内容。以下代码展示的形式就可以作为代码库中模板函数设计的基本形式：

#example(```typ
#let template(..opts) =  [#(opts) ]

#show "Line": [ Not only one line \ ]
#show strong: template
#show emph: it => template(it)

Line *of* _text_.
```, size:(auto, 60%), dx: 5em)

使用“全能” show 规则相当“包裹”整个文档，因为它对文档所有内容生效，使得软件包函数内部的所有设置对整个文档内容生效。需要注意的是这种“全能”型 show 规则非常消耗资源，不能做太复杂的工作。比如，`#set heading(numbering: "1.")` 这类可单次完成的设置就没有必要放在“全能” show 规则中对所有元素都来一次。其次，Typst 的作用域（Scope）和求值顺序（Evaluation Order）规则双因素的影响，作用域保证了状态数据严格在作用域范围内生效，不会泄漏到外层作用域。而求值顺序规则决定了哪些规则生效，哪些被覆盖。基本原则是：对于当前作用域，set 和 show 规则先声明后使用，它们不能影响它们前面的内容；对于子层嵌套作用域，离当前作用域最近的作用域优先（深层优先，当前作用域最优先）。Typst 没有机制去过滤重复的规则，就是只是根据 set / show 规则在文档中的顺序来决定，靠在后头求值的规则胜出，覆盖掉旧规则的成果。特别需要指出的是，set / show 规则作用机制不同，set 是设置默认值，show 现场处理（遇到符合规则的元素才处理），所以，对于同样的样式设置，show 规则总是覆盖 set 规则。

以下代码片段可以解释这个规则求值路径，其中注解掉的 import 语句导入一个模包，注解掉的 `#package-name` 表示执行这个包的顶级代码块并取得其输出的内容，这里作为文档内示例代码片段注解掉。数字编号表示的是最左侧的编号的对应的规则会覆盖掉右侧的规则。

#example(```typ
/************ main.typ ************/
//#import "package-name.typ"
#show text: set text(fill: green)  //➋
#set            text(fill: olive)  //➍
//#package-name

/******** package-name.typ ********/
green rules path ➋⇒➍

#show text: set text(fill: red)    //➊
#set            text(fill: blue)   //➌

red rules path ➊⇒➋⇒➌⇒➍
```, size: (50%, 40%))

后续的 Typst State Machine 一章节中还有更细致的 set / show 讲解，可以直接跳转查看 #ref(<set_show_rules>, form:"page")。


接下来，演示社区提供的注音专用包来为字符加注 (Ruby Annotation, 振仮名)：

#example(`
#import "@preview/rubby:0.10.2": get-ruby
#let ruby = get-ruby(size: 0.5em, pos: top)
#ruby[かん|じ][漢|字] #ruby([hàn],[汉])#ruby([zì],[字])

#import "@preview/auto-pinyin:0.1.0": to-pinyin
#to-pinyin("中间")                        // ("zho1ng", "jia1n")
#to-pinyin("中奖", style: "tone")         // ("zhōng", "jiǎng")
#to-pinyin("中", override: (中: "zhòng")) // ("zhōng",)
`, fontsize: (9pt, 10pt), size: (75%, 25%), dx:1em)


导入 \@preview/rubby 这个包由 Typst 的官方包仓库 Typst #Universe 托管和分发。\@preview 这个命名空间，专门指代这个仓库中已发布、可供使用的包。用户不需要手动下载或安装，Typst 编译器会在根据导入命令自动从网络下载。相关工具包的详细信息和索引都可以在 #link("https://typst.app/universe/package/rubby")[ Typst Universe - Rubby] 这个网站上找到。如果要创建本地系统级别的程序包（system-local packages），那么可以参考 Typst #Packages 仓库的示范。

#TIP[Typst 的包和依赖会缓存在系统的数据目录下，Windows 系统具体位置是：
`%USERPROFILE%\AppData\Local\typst\packages` 或者 `%USERPROFILE%\AppData\Roaming\typst\packages` 

```sh
# The Typst compiler downloads packages
$XDG_CACHE_HOME or ~/.cache        on Linux
~/Library/Caches                   on macOS
%LOCALAPPDATA%                     on Windows

# Local-system packages
$XDG_DATA_HOME or ~/.local/share   on Linux
~/Library/Application Support      on macOS
%APPDATA% or %LOCALAPPDATA%        on Windows
```
]

创建自己的本地系统级包（system-local packages）也一样需要编写 manifest 元数据配置文件 typst.toml 放置在包的根目录中。具体格式按照 #link("https://github.com/typst/packages/blob/main/docs/manifest.md")[manifest] 官方文档指示。如果不打算发布到托管服务器（分享到公网），那么就可以简单填写基本信息即可。只需要 TOML 配置文件中包含 [package] 配置表。如果作为模板使用，可以设置 [template] 配置表。

```toml
[package]
name = "example"
version = "0.1.0"
entrypoint = "lib.typ"
authors = ["The Typst Project Developers"]
license = "MIT"
description = "Calculate elementary arithmetics with functions."
categories = ["model"]
exclude = ["example.*"]

[template]
path = "template"
entrypoint = "main.typ"
thumbnail = "thumbnail.png"
```

Typst 编译器需要用到 name / version / entrypoint 三个项目。分别对应包的 ID、SemVer 版本号、入口点。ID 需要保持在 Typst Universe 上唯一标识。入口点是在 import 时执行的入口脚本。可以编写以下 lib.typ 入口脚本，只导出一个 name 符号，并且在顶级作用域输出一段文本：

```typ
// export a name symbol
#let name ="Example package"
#text([Example package load])
```

#example2p[`
#{
  import "@local/example:0.1.0" as ex
  [#ex  \  #ex.name]
}
`][`
Example package load
Example package
`]

本地系统级软件包对应的目录结构：

```sh
tree -L 3 "$APPDATA/../Local/typst/packages/local"
└── packages
    ├── local
    │ └── example
    │     └── 0.1.0
    │         ├── lib.typ
    │         └── typst.toml
    └── preview
```

注意程序包名、版本号需要与目录结构一一对应，共享发布的软件包更需要严格按照 `packages/{namespace}/{package-name}/{version}` 格式规范。

编写 lib.typ 的有一条基本原则：不导出用户无关的符号。因此，通常将 lib.typ 当作一个导出符号的脚本，比如在 package.typ 脚本中编写以系列代码，包括需要公开给用户的和私有的，那么就可以在 lib.typ 中通过 import 语句导入公开的符号（比如名为 public 的函数）:

```typ
#import "package.typ": public
```

用户在使用 import 导入此软件包时，就只能访问这个公开了的 “public” 函数，而不能访问软件包中的其它无关内容。编写实例代码时，应该用完整包路径规格，包内部文件用相对导入，模板文件必须用完整包规格。比如以下这样：

```typ
#import "@preview/my-package:1.0.0": my-function
```

示例文件的目标是可复制、可独立运行。用户复制一个 example 文件到自己的项目里，如果里面写的是 `#import "../lib.typ"`，这个相对路径在用户项目里立刻失效——因为 lib.typ 不在那个位置。


== Packages Specification

#let Universe = link("https://typst.app/universe/")[Typst Universe]
#let Packages = link("https://github.com/typst/packages")[Packages]

Typst 软件包的总体规范可以从以下 7 个方面来进行，这是开发者往 #Packages 提交 PR 前必须通过的检查清单，任何不符合要求的内容将导致审核时间的延长：

- *Functionality:* 功能性构思，为社区提供有使用价值 Packages，并合理暴露软件包的能力。
- *Name:* 命名规范，通过命名规则保证软件包公平共存，通过命名规则保证唯一性。
- *Correctness:* 正确性，脚本和 manifest 不能有语法错误，保证 import 执行不出错，尽管这不能保证没有 bus。在通过审查后，开发者还可以针对发现的 bugs 提供补丁。如果软件包有模板，那么应该开箱即用，使用 show rule 就能将模板预设的规则用起来。特别地，使用绝对路径导入，`@preview/my-package:0.1.0` 这样，而不要像模块导入那样使用相对路径的文件名。
- *Documentation:* 文档至少需要有一个 `README.md` 提供基本功能介绍、版本信息、实例展示等等，此文档内容会在 Typst Universe 站点展示。当然对于稍大规模的软件包是有必要提供一份完整技术文档的，使用 Typst 本身编写文档就是一个很好的选择。 file, documenting
- *Licensing:* 许可证文件，这是开源软件的必备要素，一方面是陈述自己的权利以责任（对内容来源的背书，不包含前者法律风险的内容），另一方面是约束软件使用者须要尽到的义务。需要根据具体情况来选择现有的开源许可协议，又或者自行拟订协议内容。
- *Size:* 软件包大小控制，这类文档使用的软件包一般不放置大尺寸文件或大量文件，排除不必要的图像、PDF 等大文件，除非有特别的理由需要这样做，保持软件小巧是对用户负责的表现。可以在配置文件中使用 `exclude = [ "/gallery/*", "manual.pdf" ]` 这样的配置来排除大文件以免被打包。
- *Security and Safety:* 软件包不能对 Typst 编译器或打包程序进行爆破，对实现的漏洞/特性进行恶意操作，特别是不能偷窃（exfiltrate）用户数据。

为提交程序包到 #Universe 分发共享，开发者需要遵守 #Packages 中官方文档所陈述的规范要求。这需要开发者有一定的使用 git 版本管理工具和项目托管网站（github）的经验，基本的 PR (Pull Request)。Typst 官方接收到开发者的提交申请，就会按制定的审核清单与提交流程对开发的软件包做审查，核心目标是确保 Typst Universe 上的所有包都是有用、安全、合规且高质量的。

在软件开发和开源协作中，拉取请求 PR（Pull Request）是一种核心的协作机制，字面意义就是请求贡献自己的代码，添加或修改代码后在提交给原作者审核、合并。简单来说，就是通过 Github 托管网站的 PR 操作将你准备为之贡献代码的仓库克隆一份到自己的账户中，然后对这份克隆的代码进行修改，完成后再理解为一种“我改好了，请你合并”的正式申请。对应 Typst 软件包开发就是向 packages/preview 子目录添加新的包，然后按照官方规范创作，完成后提交由官方审核验收。下面以 Typst 官方 T 和代码贡献者 B 两者之间的 PR 互动解释在 Github 上的一般操作步骤：

#{set text(size: 0.88em, fill: olive);[
+ T 有一个项目叫做 #Packages，希望社区开发者 B 来贡献代码；
+ B 首先通过 Github 提供的 fork 克隆 #Packages 副本到到自己的账户中；
  - 对副本进行开发和修改，将新包添加到 /packages/preview 子目录下；
  - 完成完成软件包开发后通过 Pull requests -> New Pull requests 提交给 S；
  - 进入 Compare changes 设置页面，箭头左边默认是 T 的源仓库，右边是 B 的复刻仓库；
  - 点击 Create pull request 创建拉取，填写相应说明信息，然后等待 T 去审查；
+ T 在自己的仓库 Pull Requests $-->$ View pull request 对请求进行审查；
  - 按照规范检查通过后，点击接收 Pull request 完成合并；
+ 更新仓库后，B 需要保持与 T 仓库的同步更新，还是用到 Pull request。
]}

在审查与讨论（Review & Discuss）环节中，一般不直接拒绝不合格的 PR，这会导致本轮 PR 关闭，通常是协商解决问题。项目维护者和其他贡献者会审查你的代码，并提出修改意见或进行讨论，直到通过审查完成 PR Merge，贡献者的工作成果就正式生效。

开源或闭源软件团队协作开发中，PR 合作非常重要，同时达成质量控制、协作透明、社区参与、知识传递等目标。PR 机制确保了任何代码在进入主项目前都经过至少一人的人工审查，能够显著提高代码质量。所有的讨论、修改建议和决策都在 PR 页面上公开可见，形成了一个完整的决策记录。PR 是开源协作的基石，它允许任何人轻松地为项目做出贡献，是开源社区保持活力的关键机制。在这个过程中完成了知识传递，帮助新贡献者了解项目的标准和最佳实践。

一旦决定开发软件包，需要在 RP 克隆的仓库中按此目录组织 `packages/{namespace}/{package-name}/{version}` 创建工程文件目录结构。目前，所有需要共享发布的包都归类在 preview 命名空间下，也就是 {namespace} 所指代的目录名必须为 preview。注意，更新一个包时，其作者必须与原作者为同一人（同一帐号），否则需要得到原作者许可答复后才会发布更新。进入发布的包将在 30 分钟后自动同步到 Typst Universe 网站上展示。为了保护下游用户，开发者的提交一经发布后就不能删除或撤回。

在软件包前可以单独克隆目录（因为 packages 仓库超大，3GB 内容量水平），参考以下 git 命令，用它来查看 packages 仓库子目录也很好：

```sh
git clone --depth 1 --no-checkout --filter="tree:0" git@github.com:{your-username}/packages
cd packages
git sparse-checkout init
git sparse-checkout set packages/preview/{your-package-name}
git remote add upstream git@github.com:typst/packages
git config remote.upstream.partialclonefilter tree:0
git checkout main
```

sparse-checkout 除了默认的 cone 模式，另一个就是 non-cone 模式（非锥形模式）。官方文档明确将它标记为不推荐使用（deprecated），但在需要按文件/通配符精细控制时，它是唯一的选择。Cone 模式只接受目录名，而 non-cone 模式接受任意 .gitignore 风格的 glob 模式（如 `*.c`、`/docs/**`、`!exclude`）。

Git 部分克隆（partial clone）里设置的 `tree:0` 过滤器表示目录结构（tree）都不要克隆，只拉取提交历史（commit）和当前检出所需的文件。Git 底层有三种核心对象：commit（提交历史）、tree（目录结构）、blob（文件内容）。过滤器 tree:0 的语义是：深度为 0 的 tree 和所有 blob 都不下载（过滤掉），当前 Git 官方文档只明确支持 0 级深度。结果就是：

- commit 对象：全部保留，历史图完整。
- tree 对象：几乎全部省略，只有当前 HEAD 检出路径上必需的 tree 会被补拉。
- blob 对象：历史版本的任何文件内容都不下载。

对比 blob:none “无 blob克隆”，这个过滤器保留全部 commit 和全部 tree，只省略历史文件内容。tree:0 更进一步，连历史目录结构也省了。代价就是日常操作会变得很慢，因为历史 tree 和 blob 都不在本地，任何需要回溯历史的操作都会触发按需拉取（lazy fetch）。

抛开软件的具体功能实现，在开发过程中需要按规范创建项目目录结构之外，还有一条硬性条件就是 manifest 清单（元数据）配置文件（typst.toml）的填写。一般来说，Typst 软件包的开发无非是两种，一是功能性支持包，另一种是模板包。并且可以两者同时兼备，都在同一个配置文件中设置。模板包只需要在基本配置中添加一个 `[template]` 配置区，也就是三个可配置项。

```toml
[package]
name = "charged-ieee"
version = "0.1.0"
entrypoint = "lib.typ"
authors = ["Typst GmbH <https://typst.app>"]
license = "MIT-0"
description = "IEEE-style paper to publish at conferences and journals."

[template]
path = "template"
entrypoint = "main.typ"
thumbnail = "thumbnail.png"
```

Typst 编译器需要用到 name / version / entrypoint 三个项目。分别对应包的 ID、SemVer 版本号、入口点。ID 需要保持在 Typst Universe 上唯一标识。

对于模板，路径和入口都是必须配置项。其中 `path` 指向包内的一个目录——其中的内容会被拷贝到用户的文档工程目录中。入口 `entrypoint` 通常是指定一个 Typst 模板文档（除非有特别理由需要使用其它文件），此入口文档相对与 `path`。入口文件作为编译目标文件，Typst Web App 中打开后默认显示并实时渲染这个文件。

编写软件包文档也是必须的工作，在根目录创建 Markdown 格式文档，必须命名为 `README.md`。文档至少包含简要介绍，提供完整的使用例子是简要的，当然还可以提供更多详尽内容。文档中可以插入预览图，可支持主题，参考以下 HTML 片段：

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="example-dark.png">
  <img alt="Theme-responsive images" src="example-light.png">
</picture>
```

预览图（`thumbnail`）指定的是相对包工程根目录的一个图像路径，PNG 或 WebP 格式。注意，此图会自动排除在打包文件外，只用于在 Typst Universe 页面上展示，勿要在模板中引用。此预览图要求最长边必须大于 1080 px，大小 3MiB 以内。可以使用 typst 命令对文档的图像导出能力来创建，要求 PNG 设置 250 PPI 分辨率。可以考虑使用 oxipng / ffmpeg 等工具压缩图像，参考命令如下：

```sh
typst compile -f png --pages 1 --ppi 250 main.typ thumbnail.png
ffmpeg -hide_banner -i thumbnail.png -q:v 1 thumbnail-fine.png
  ```

特别地，Template packages 必须在 `[package]` 下 `categories` 配置至少一个分类信息。在提交审核前，务必利用 Typst 本地级软件包机制在本地做好测试，按以下操作：

- 将本地包路径 `$XDG_DATA_HOME/typst/packages/preview` 软链接到 RP 克隆仓库的 `preview` 目录。
- 按此命令格式 `typst init @{namespace}/{name}:{version}` 复刻你的模板进行测试。

为目录创建软链接使用 link symlink 命令，Windows 系统使用 mklink 命令。实例化模型时需要手动指定版本号，不能使用 latest 自动获取最新版本。其中 `$XDG_DATA_HOME` 环境变量适用于 Linxu 系统，各系统对应的 Typst 本地软件包（Local packages）缓存路径如下：

- `$XDG_DATA_HOME` or `~/.local/share` on Linux
- `~/Library/Application Support` on macOS
- `%APPDATA%` on Windows

用户通过 import 导入的由 Typst 自动通过网络下载的包缓存位置：

- `$XDG_CACHE_HOME` or `~/.cache` on Linux
- `~/Library/Caches` on macOS
- `%LOCALAPPDATA%` on Windows

Manifest 清单（元数据）配置文件（typst.toml）的配置项目说明：

#table(
  columns: 2, stroke: none,

  table.header(table.cell(colspan: 2)[*Manifest [package] 必须配置项*]),
  table.hline(),

  [*name*],        [软件包名称，作为命名空间的标识符号使用。],
  [*version*],     [版本号，major-minor-patch 三元组，遵循 SemVer 格式。],
  [*entrypoint*],  [软件包入口脚本文件名，默认 `lib.typ`，在用户导入时执行求值。],

  table.header(table.cell(colspan: 2)[*Typst Universe 托管要求配置项*]),
  table.hline(),

  [*authors*],     [作者（可多位）的主页地址、电子邮箱、或者 GitHub handle（尖括号包裹且前缀\@符号）列表。URL 地址需前缀 `http://` 或者 `https://`。比如 `authors = ["Alice Smith <@alice>", "Alice Smith <alice@example.com>"]`。],
  [*license*],     [授权协议，使用有效的 SPDX-2 表达描述。],
  [*description*], [一个简要介绍文本，请做好文本语法拼写检查，它会出现在官方软件包页面中。],

  table.header(table.cell(colspan: 2)[*可选项目*]),
  table.hline(),

  [*homepage*],    [软件包官方网站地址，用于提供详情、问题追踪等等。如果没有，那么就省略它，转而填写 `repository` 更合适。],
  [*repository*],  [软件包代码仓库地址，Typst Universe 网站会展示此地址或主页地址。],
  [*keywords*],    [与软件包关联的关键字列表。],
  [*categories*],  [与软件包相适配的分类名列表。],
  [*disciplines*], [与软件包相适配的交叉学科列表，与前两项一样是为了吸引潜在用户。],
  [*compiler*],    [软件包兼容的最低 Typst 编译器版本。],
  [*exclude*],     [一个支持 globs 语法的文件排除列表。参考 [gitignore file](https://git-scm.com/docs/gitignore)，递归应用与各个目录，使用前缀斜杠来避免递归处理，比如 `exclude = ["/assets*/"]`。]
)

Typst Universe 官网提供分类展示页面，用户浏览时可以根据需求查询到不同归属学科 (Disciplines)和分类 (Categories) 的软件包，这些标记信息共同构成了包的元数据体系，方便用户发现和选择特定领域的包。学科 (Disciplines) 定义目标受众，用于标识包的目标受众或应用领域，帮助用户找到特定学科的专用包和模板。如果包不针对特定领域，可以省略此键。Typst 建议的分类设置（Package Categories）以功能性和发行行业分为两类，以便用户探索与定位查找，开发者可以按照自己需要组合使用或自行拟定。此外，程序包还应该在 `disciplines` 配置键（toml 配置项）指定交叉科学的列表，比如 `disciplines = ["film", "music"]`，以便程序包的目标用户更准确地找到自己需要的软件包。

#table(
  columns: 2, stroke: none,

  table.header(table.cell(colspan: 2)[*Functional Categories*]),
  table.hline(),
  [_components_],    [文档组件，比如布局、图标、色彩搭配等等。],
  [_visualization_], [视觉呈现，比如数据、信息、模型图形化。],
  [_model_],         [信息模型，比如处理术语表（glossaries）和文献数据（bibliographic）的工具。],
  [_layout_],        [高级布局的基本工具和辅助函数，比如配置页眉、页边距等等。],
  [_text_],          [文本和字符串处理，字体处理、转换大小写、字体大小等。],
  [_languages_],     [语言的本地化、国际化，提供在文档中处理不同文字和语言的工具。],
  [_scripting_],     [侧重于 Typst 编程特性的包/库，适用于自动化生成文档。],
  [_integration_],   [集成第三方工具和格式，表明将第三方二进制文件嵌入为插件的包。],
  [_utility_],       [辅助工具，例如提供用于创建兼容性和创作的功能。],
  [_fun_],           [取乐，Typst 的独特用途，不一定实用，但总是很有趣。],

  table.header(table.cell(colspan: 2)[*Publication Categories*]),
  table.hline(),
  [_book_],          [多章节的长篇（Long-form）小说或非小说书籍类。],
  [_report_],        [专注某细分领域的多页信息或研究包括文档，报告、作业、提案等等。],
  [_paper_],         [学术论文（Academic Paper），对某个问题的科学研究成果，通常刊载于学术期刊（Journal） 或会议论文集（Conference Proceedings）。],
  [_thesis_],        [学位论文，为获得本科、硕士或博士学术地位完成的长篇论文。],
  [_poster_],        [海报，为扩大影响力或吸引注意力设计的大幅视觉图像作品。],
  [_flyer_],         [传单或折页（Flyer / Leaflet），大批量投放的广告、宣传。],
  [_presentation_],  [幻灯片，逐页播放的投影图像。],
  [_cv_],            [履历（résumé or curriculum vitæ），词源分别自法语的“总结”和拉丁语的“生命历程”，主要呈现令人信服的专业成就。],
  [_office_],        [办公文书，主要指商务信函、发票、备忘录、收据等等。],

  table.header(table.cell(colspan: 2)[
    *Disciplines setting*]),
  table.hline(),
  table.cell(colspan: 2, [
  #grid(columns: 5, column-gutter: 0.0em, fill: aqua, inset: (x:8pt, y:4pt),
  [`accounting`],    [`agriculture`],      [`anthropology`],  [`archaeology`], 
  [`architecture`],  [`biology`],          [`business`],      [`chemistry`],   
  [`communication`], [`computer-science`], [`design`],        [`drawing`],     
  [`economics`],     [`education`],        [`engineering`],   [`fashion`],     
  [`film`],          [`finance`],          [`geography`],     [`geology`],     
  [`history`],       [`journalism`],       [`law`],           [`linguistics`], 
  [`literature`],    [`mathematics`],      [`medicine`],      [`music`],       
  [`painting`],      [`philosophy`],       [`photography`],   [`physics`],     
  [`politics`],      [`psychology`],       [`sociology`],     [`theater`],     
  [`theology`],      [`transportation`],   
  )
  ])
)


== Template Example

以下这是一份本地级别的项目模板参考：

```sh
$ tree 'C:\Users\Jeango\AppData\Local\typst\packages\local\'
C:\Users\Jeango\AppData\Local\typst\packages\local\
└── jeango-book
    └── 0.1.0
        ├── lib.typ
        └── typst.toml

3 directories, 2 files
```

模块配置文件 typst.toml 内容：

```toml
[package]
name = "jeango-book"
version = "0.1.0"
entrypoint = "lib.typ"
authors = ["The Typst Fanz Developers"]
license = "MIT"
description = "A template with utilities for book writer."
categories = ["book","layout"]
disciplines = [""]
exclude = ["example.*"]
```

模块入口脚本 lib.typ 内容，注解中包含了一些模板功能的使用演示：

````typ
/// Usage:
/// 
/// ```typ
/// #import "@local/jeango-book:0.1.0"
/// #import jeango-book: TIP, WARN, example, example2p
/// #import jeango-book: hsl-box, hue-box, sat-box, val-box, hsl-stripe
/// #import jeango-book: state-miss, state-pass, state-fail
/// #import jeango-book: tblack, tblue, tyellow
/// 
/// #let t = jeango-book // then use #t.tolive[some text]
/// #let config = (title: [《星际航行概论》], author: "钱学森")
/// #set page(..jeango-book.paging(title: config.title),)
/// 
/// #jeango-book // Module Top-level Function
/// #raw(jeango-book.test().text, lang: "typ") // Test me
/// 
/// #show heading: jeango-book.heading-block
/// #show raw.where(block: true) = jeango-book.rawblock)
/// #show raw.where(block: true) = jeango-book.debugblock)
/// #set page(..jeango-book.paging)
/// 
/// #set heading(numbering: "1.")
/// #set page(paper: "a5", margin: ( top: 3cm, bottom: 2cm, x: 1.5cm, ))
/// #set text(font: "Libertinus Serif") // or Linux Libertine
/// #set text(font: "Source Han Sans SC" )
/// #set par(first-line-indent: 0em, 
///           leading: 0.835em, // Line height
///           spacing: 1.57em,  // paragraph spacing
/// )
/// ```
/// -> none
#let test() = { /////////////////////////////////////////////////////////
```typs
#import "@local/jeango-book:0.1.0"
#import jeango-book: tblue, tolive, tyellow, TIP, WARN, example, example2p
#jeango-book // Module Top-level Function
#jeango-book.test() // Test me
```
} // test ///////////////////////////////////////////////////////////////

// #show link: underline
#show link: set text(fill: blue, weight: 700)
#show quote: set pad(x: 2em)
#show raw: set text(font: "Consolas")
#show raw.where(block: true): it => block(
  fill: rgb("#f5f5f5"), width: 100%, pad(text(it, size: 0.9em), rest: 0.835em)
  )

#let paragraph = (
  first-line-indent: (amount: 0em, all: true), 
  leading: 0.835em, // Line height
  spacing: 1.57em,  // paragraph spacing
 )

#let rawblock = it => block(
  fill: rgb("#f5f5f5"), width: 100%, 
  pad(text([#it], size: 0.9em), rest: 0.835em)
  )

#let debugblock = it => block(
  fill: rgb("#f5f5f5"), width: 100%, 
  pad(text([#repr(it), #type(it.text)], size: 0.9em), rest: 0.835em)
  )

/// Reset page counter and switch page numbering format
/// 
/// Usage:
/// 
/// ```typ
/// #import "@local/jeango-book:0.1.0"
/// #set page(..jeango-book.paging(title: "Book Title"),)
/// #set page(numbering:"1",)
/// #counter(page).update(1)
/// ```
/// - title (str): Book title
/// -> 
#let paging(title:"Jeango book") = (
  header: context {
    let headings = query(heading.where(level: 2))
    if counter(page).get().first() < 2 { return }
    let thispage = here().page()
    // let started  = locate(<started>).page()
    let hls = headings
      .filter(h => h.location().page() <= thispage)
    if hls.len() < 1 { return "Table Of Contents" }

    let doctitle =  title
    let current-heading = hls.last()
    let title = current-heading.body
    [
      _ #title _ #h(1fr) #doctitle
    ]
  },

  numbering: "i",
  footer: context {
    let p = counter(page).get().first()
    let footer = {if calc.odd(p) [
        #strong[第 #p 页] #h(1fr)
      ] else [
        #h(1fr) #strong[第 #p 页]
      ]
    }
    if p > 1 [#text(size: 10pt, fill: gray)[ #footer ]]
  }
)


#let heading-block(hl, h1:(), h2:(), h3:(), h4:(), h5:(), ..opts) = {
  if hl.level == 1 {
    align(center, block(fill: aqua, width: 100%, 
      outset: (y: 0em, x: 6em) ,
      inset: (y: 1em, x: 0em) ,
      hl))
  }else if hl.level in range(2, 6) {
    block(above: 1.75em, below: 0.985em, ..h1,)[#hl]
  } else {
    hl
    // [#opts, #hl]
  }
}

#show heading.where(depth: 1): set block(above: 1.75em, below: 0.985em)
#show heading: it => {
  if it.level in range(2, 5) {
    it = block(above: 1.5em, below: 0.823em, it)
  }
  it
}


/// Usage:
/// #example(```typ [#sys.version] ```)
/// #example(     ` [#sys.version] `  )
/// #example(       [#sys.version]    ) 
/// #example(         sys.version     , fontsize: (8pt, 8pt)) 
/// #let out = example(```typ [#sys.version] ```, seprate:true)
#let example(source, langtype: "typ", seprate: false,
  fontsize: (10pt,10pt), size: (50%, 50%),
  alignment: alignment.horizon+alignment.right, dx: 0pt, dy: 0pt) = {
  let (codeblock, output) = if (
    type(source) == content and source.has("text") // raw text block
  ) {
    let hnl = source.text.slice(0,1) == "\n"
    let it = if hnl { source.text.slice(1) } else { source.text }
    ( raw(it, lang: langtype), eval("["+source.text+"]"), )
  } else {
    ( repr(source), source )
  }

  let code = rect(
      width: size.at(0),
      fill: rgb("#7fdbff50"),
      text(size: fontsize.at(0), [#codeblock])
    )

  let out = align(left)[#block(width: size.at(1) )[
      #text(size: fontsize.at(1), [#output])]]

  if seprate == true {
    (block(breakable: false, width: 100%)[ #code ], out)
  } else {
    block(breakable: false, width: 100%)[ #code #place(alignment, dx: dx, dy: dy)[#out] ]
  }
}

#let example2p(lc, rc, size:(9.58pt, 9.58pt), 
    alignment:right+horizon, dx:-1em, dy:0em, lang: "typ"
  ) = {
  let right = if rc.has("text") {rc.text.trim()} else {rc}
  block(width: 100%)[
    #rect(fill: aqua, inset: 1em, text(size:size.at(0), raw(lc.text.trim(), lang:lang)))
    #place(text(size.at(1), align(left, right)), alignment, dx:dx, dy:dy)
  ]
}


#let TIP(body, size:0.9em) = rect( width: 100%,
  stroke: 0.2pt + color.aqua, inset: 8pt, fill: rgb("#22f2220b"))[
  #place(dx: 100%, dy: -2.52em)[#text(size:2.64em, fill: rgb("#22f22262"), "💭")]
  #text(size, body)
]

#let WARN(body, size:0.9em) = rect( width: 100%,
  stroke: 0.2pt + color.aqua, inset: 8pt, fill: rgb("#f29b2222"))[
  #place(dx: 99%, dy: -2.22em)[#rotate(-30deg)[#text(size:2.64em, fill: red, emoji.apple.red)]]
  #text(size, body)
]


#let doc-table(header, child, ..opts) = {
  let cols = ()
  let len = header.len()
  for (key, value) in header.enumerate() {
    if key == len - 1 { cols.push(1fr) } else { cols.push(auto) }
  }
  return table(
    columns: (..cols), 
    stroke: none, row-gutter: 2pt,
    fill: (x,y) => if y == 0 { aqua } else 
      if calc.rem(y, 2) == 0 { olive.lighten(85%) },
    table.header(..(header.map(it => 
      text(stroke:0.86pt + blue, fill: white.transparentize(0%), it)))),
    table.hline(stroke: 0.4pt, ), table.vline(stroke: 0.4pt, x: 1),
    ..opts,
    ..child,
  )}

#let box-silver  = box(fill: silver,  outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-gray    = box(fill: gray,    outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-aqua    = box(fill: aqua,    outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-eastern = box(fill: eastern, outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-green   = box(fill: green,   outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-orange  = box(fill: orange,  outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-blue    = box(fill: blue,    outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-purple  = box(fill: purple,  outset: (bottom:0.4em), height: 1em, width: 1em, [])
#let box-red     = box(fill: red,     outset: (bottom:0.4em), height: 1em, width: 1em, [])

#let Axiom       = box-silver + " Axiom"       //公理
#let Theorem     = box-gray   + " Theorem"     //定理
#let Lemma       = box-aqua   + " Lemma"       //引理
#let Corollary   = box-eastern+ " Corollary"   //推论
#let Proposition = box-green  + " Proposition" //命题
#let Definition  = box-orange + " Definition"  //定义
#let Conjecture  = box-blue   + " Conjecture"  //猜想
#let Hypothesis  = box-purple + " Hypothesis"  //假说
#let Paradox     = box-red    + " Paradox"     //悖论

#let math-bricks = (
  Axiom:       Axiom,
  Theorem:     Theorem,
  Lemma:       Lemma,
  Corollary:   Corollary,
  Proposition: Proposition,
  Definition:  Definition,
  Conjecture:  Conjecture,
  Hypothesis:  Hypothesis,
  Paradox:     Paradox,)

#let math-box(color-box, title, body) = [
  #color-box #title
  #place(dy:-1em, skew(ax: -50deg, [#text(fill:rgb("#ccc"), repeat("/"))]))
  #block(fill: rgb("#eee6"), inset: 1em, width: 100%, [
    #context layout(size=>{
      let (width: w, height: h) = measure(..size, body)
      body
      place(top+right, dy:-2em, dx:2em, box(height: h+2em, width: 1pt, fill: rgb("#eee6")))
    })
  ])]

#let Axiom-box(title, body)       = math-box(box-silver  , title, body)
#let Theorem-box(title, body)     = math-box(box-gray    , title, body)
#let Lemma-box(title, body)       = math-box(box-aqua    , title, body)
#let Corollary-box(title, body)   = math-box(box-eastern , title, body)
#let Proposition-box(title, body) = math-box(box-green   , title, body)
#let Definition-box(title, body)  = math-box(box-orange  , title, body)
#let Conjecture-box(title, body)  = math-box(box-blue    , title, body)
#let Hypothesis-box(title, body)  = math-box(box-purple  , title, body)
#let Paradox-box(title, body)     = math-box(box-red     , title, body)

#let math-boxes(class, title, body) = if (
             class == "Axiom"      ) { Axiom-box(title, body) 
  } else if (class == "Theorem"    ) { Theorem-box(title, body) 
  } else if (class == "Lemma"      ) { Lemma-box(title, body) 
  } else if (class == "Corollary"  ) { Corollary-box(title, body) 
  } else if (class == "Proposition") { Proposition-box(title, body) 
  } else if (class == "Definition" ) { Definition-box(title, body) 
  } else if (class == "Conjecture" ) { Conjecture-box(title, body) 
  } else if (class == "Hypothesis" ) { Hypothesis-box(title, body) 
  } else if (class == "Paradox"    ) { Paradox-box(title, body) }


/// - h (hue): angle(deg)
/// - s (saturation): ratio(1~100%)
/// - l (lightness): ratio(1~100%)
/// - it (content): 
/// -> content
#let hsl-box(h,s,l,it) = box(
  outset: 0em, inset: 0.3425em, radius: 0.31em, 
  fill: color.hsl(h, s, l),
  place(top+center, dy: -0.982em,
  text(size: 0.654em)[#text(stroke: 0.2pt + silver, it)]))
#let hue-box = (h,s:70%,l:50%)   => hsl-box(h,s,l,[#(h)°])
#let sat-box = (s,h:70deg,l:50%) => hsl-box(h,s,l,[#(s)%])
#let val-box = (l,h:70deg,s:50%) => hsl-box(h,s,l,[#(l)%])

/// - s (saturation): 
/// - l (lightness): 
/// - range (): rang from 0 to 360
/// - gap (): gap between color box
/// -> 
#let hsl-stripe(s, l, 
  range:range(0,360, step: 15), gap:1.32em) = {
  hue-box(1deg * range.at(0), s:s, l:l)
  for val in range {
  h(gap);  hue-box(1deg * val,  s:s, l:l)
  }}

#let colored-text = (
  black  :text.with(stroke: 0.12pt + black,   fill: black),
  gray   :text.with(stroke: 0.12pt + gray,    fill: gray),
  silver :text.with(stroke: 0.12pt + silver,  fill: silver),
  white  :text.with(stroke: 0.12pt + white,   fill: white),
  navy   :text.with(stroke: 0.12pt + navy,    fill: navy),
  blue   :text.with(stroke: 0.12pt + blue,    fill: blue),
  aqua   :text.with(stroke: 0.12pt + aqua,    fill: aqua),
  teal   :text.with(stroke: 0.12pt + teal,    fill: teal),
  eastern:text.with(stroke: 0.12pt + eastern, fill: eastern),
  purple :text.with(stroke: 0.12pt + purple,  fill: purple),
  fuchsia:text.with(stroke: 0.12pt + fuchsia, fill: fuchsia),
  maroon :text.with(stroke: 0.12pt + maroon,  fill: maroon),
  red    :text.with(stroke: 0.12pt + red,     fill: red),
  orange :text.with(stroke: 0.12pt + orange,  fill: orange),
  yellow :text.with(stroke: 0.12pt + yellow,  fill: yellow),
  olive  :text.with(stroke: 0.12pt + olive,   fill: olive),
  green  :text.with(stroke: 0.12pt + green,   fill: green),
  lime   :text.with(stroke: 0.12pt + lime,    fill: lime),)

#let black   = colored-text.black
#let gray    = colored-text.gray
#let silver  = colored-text.silver
#let white   = colored-text.white
#let navy    = colored-text.navy
#let blue    = colored-text.blue
#let aqua    = colored-text.aqua
#let teal    = colored-text.teal
#let eastern = colored-text.eastern
#let purple  = colored-text.purple
#let fuchsia = colored-text.fuchsia
#let maroon  = colored-text.maroon
#let red     = colored-text.red
#let orange  = colored-text.orange
#let yellow  = colored-text.yellow
#let olive   = colored-text.olive
#let green   = colored-text.green
#let lime    = colored-text.lime

#let tblue    = colored-text.blue
#let tyellow  = colored-text.yellow
#let tolive   = colored-text.olive

#let state-miss = hsl-box(45deg,70%,70%,move(dy:1.28em,rotate(45deg,[MISS])))
#let state-pass = hsl-box(145deg,70%,70%,move(dy:1.28em,rotate(45deg,[PASS])))
#let state-fail = hsl-box(0deg,70%,70%,move(dy:1.28em,rotate(45deg,[FAIL])))
````


== Typst State Machine <state_machine>

Typst 是一种专为排版设计的可编程标记语言，可以理解为 Markdown 的简洁标签语法、LaTeX 的排版能力、编程能力三者结合的现代产物。它的解析器由 Rust 语言编写，核心设计目标是让排版既有专业级质量，又有极快的编译速度和友好的学习曲线。

#let Syntax      = link("https://typst.app/docs/reference/syntax/")[Syntax]
#let Styling     = link("https://typst.app/docs/reference/styling/")[Styling]
#let Scripting   = link("https://typst.app/docs/reference/scripting/")[Scripting]
#let Context     = link("https://typst.app/docs/reference/context/")[Context]
#let Foundations = link("https://typst.app/docs/reference/foundations/")[Foundations]
#let Model       = link("https://typst.app/docs/reference/model/")[Model]
#let Layout      = link("https://typst.app/docs/reference/layout/")[Layout]

正如开篇介绍，Typst 参考手册部分包含的 Language (#Syntax / #Styling / #Scripting / #Context) 和 Library #Foundations 小节的内容是学习 Typst 编程的主要文档。特别是 #Foundations 部分提供的内容，有关于代码库的基本使用方式，包括了各种数据类型、函数结构、参数传递等等基本编程知识。为了更好地实现文档排版编程，了解文档模型结构 (@model_definitions) 以及内容布局 (@layout_definitions) 是非常必要了。文档结构解释了有什么文档对象（内容或元素）可以用于程序处理，布局是最直接的排版工作，通过不同的布局对象来调整文档模型结构即内容，掌握这两个主题的内容才能对排版的程序化处理的细节了如指掌。

Typst 文档即集合标记文本的脚本程序，扩展名为 `*.typ`，文档结构最重要的概念就是#tblue[元素]（elements）和#tolive[上下文]（context）。在解释程序角度看，#tblue[元素]就是包含编码语义元素的概念，文档中的实体：图形、图像，包括文本也都是元素。这个概念内涵要比 HTML 中的元素要丰富得多——它只认为那些用尖括号包裹的文档节点才是元素，比如 `<a>` `<strong>` `<div>` 等等。Typst 文档就是一个脚本，其结构由元素构成的树状数据结构定义，由此树可以通过 show rules 推导出元素的具体表现方式（样式风格化）。设置 set rules 就是在操作这个树状数据。此外，Typst 提出了元素函数的概念，也就是说 Typst 编程中的函数就是元素的构造器。如果没有认识到这一点，这一概念也没有在官方文档中明示，缺失这种认识就是对 Typst 文档困惑的根源。更深层的解释将在后续的 Typst State Machine ⟨@state_machine[]⟩ 一章节展开。从数据流的角度看，元素函数其实就是为#tblue[元素]提供的默认状态数据（default show rules）而非运算。#link("https://laurmaedje.github.io/posts/types-and-context/")[Laurenz's Blog - Types and Context] 这篇文章就从 Typst 设计者的角度给出了解释。

Typst 中的上下文（context）是一个核心概念，它代表了延迟求值的机制，用于获取那些依赖于文档位置、状态或样式上下文的信息。之所以引入延时求值机制，是因为 Typst 的排版过程是分阶段的：先解析和计算，再布局和渲染。有些信息（如当前页码、目标元素的位置、当前的字体颜色）在初始解析阶段是未知的，只有在排版布局阶段才能确定。比如，在第一页通过标签引用后面某一页面，那么至少在 Typst 解析到这一页面前，是不知道这页的内容，只有解析后完成后，才能回调第一页更新标签引用所需要的数据。引入 context 提供了一种方式，让你能够在这些信息确定后，再执行你的代码。

上下文的核心内涵就是获取状态数据，使用上下文，就像是告诉编译器，接下来需要读取一些状态数据。这使得你可以获取到该位置的相关信息，例如当前元素的位置：here()，当前生效的样式：text.fill，当前页码：counter(page).get() 等等。

+ 延迟求值与位置感知：context 代码块内的代码不会立即执行，而是被“冻结”为一个上下文表达式，等到它被放置到文档中时，才会在正确的位置上执行。
+ 获取布局信息（查询）：通过 context 和 query 函数可以搜索文档中的特定元素（如标题、图表），并获取它们的位置、编号等信息，用于生成目录、交叉引用或页眉页脚。
+ 访问样式信息，在 context 中，你可以查询当前环境下的样式属性，例如 text.fill 或 text.size。这在你需要根据上下文条件调整样式时非常有用。

底层的基础上下文（Context）也是称为求值上下文（Evaluation Context），Typst 在这个基础上衍生出样式上下文（Style context）和位置上下文（Location context），它们是 Typst 编程中适用到的上下文。Typst 中的样式系统是分层级的，上下文查询到的是初始样式（Initial Styles），也就是在文档顶层通过 `#set` 设置的默认值，或者系统默认值。当前环境样式（Contextual Styles）是当前上下文设置值，这个值会覆盖初始样式（不是修改初始样式本身）。所以，可以通过上下文去设置当前的样式，比如说字体颜色，它会立即影响当前上下文后续的内容。但是查询到的值还是初始样式值。主要不要被“初始值”这个名称搞混乱，所谓样式的初始值，就是在文档顶层生效的值，它也是可以通过顶层的 set rule 来修改的。但是在某个上下文内部的 set rule 只在内部有效，不会像顶层 set rule 那样修改样式默认值。布局信息查询、延时求值也一样的逻辑。

#example(`
#context {
  [This page number is #counter(page).get() \ ]

  let h2 = query(heading.where(level:2))
  [There are #h2.len() level 2 headings     \ ]

  set text(fill: rgb("#f08030"))
  [Text color is #text.fill                 \ ]
}
`, fontsize: (9pt, 9pt), size: (60%, 39%))

Typst 上下文是连接静态代码和动态布局的桥梁，一方面提供延时求值 (Deferred Evaluation)，另一方面捕捉当前上下文数据供给其内部的代码使用 (Contextual Data Supply)。它赋予了 Typst 脚本感知页面位置、元素状态和样式环境的能力，是实现交叉引用、目录生成、条件排版等高级功能的基石。没有它，Typst 就只是一个标记语言，而有了它，Typst 才成为真正的“脚本排版系统”。在定义函数时，将函数体内嵌到 context 之内，就可以让函数获得动态获取状态数据的能力。也就是每次调用（执行）上下文包装过的函数体，都会按照延时求值能力从上下文提供的状态数据获取到最新值。因此，即使函数体内以及定义在 context 之内，在调用时仍然需要在 context 环境中，因为需要上下文提供的状态数据。你可以尝试修改以下代码，将函数的 context 移除，同时给 (outer) 处的 get-color 添加上 context。你会发现，两次调用 get-color 获取到的都是 rgb("#808030")，这个值锁定在了外部上下文中，这就是因为 context 都是同一初始环境，捕捉到的上下文数据也是同一份。

#example(`
#{
  let get-color() = context text.fill
  set text(fill: rgb("#808030"))

  [Text color (outer) is #get-color()       \ ]

  context {
    set text(fill: rgb("#f04030"))
    [Text color (inner) is #get-color()     \ ]
  }
}
`, fontsize: (9pt, 9pt), size: (60%, 39%))

Typst 作为一种 DSL (Domain-Specific Language)，它不像通用编程语言那样功能全面甚至复杂，它的所有脚本编程能力都是为文档排版准备的。这使得 Typst 解析程序的状态机模型不是对传统编程模式的简单模仿，而是为文档排版领域特定问题设计的解决方案。它通过牺牲通用编程的直觉性（如不能随意修改变量或获取对象状态），换取了在排版场景下至关重要的正确性、一致性和灵活性。Typst 的状态机模型可以概括为：一种为解决文档排版中文本流时序效用和副作用难题而设计的声明式状态管理机制。它的核心特点是将状态更新与文档布局顺序深度绑定，并且具备独特的时间旅行能力。这个时间旅行（time travel）是很形象的描述，因为排版输出的印刷品对应的文本流（包括图像数据）按先后顺序从 Typst 这部“排版机器”流出到纸面（或者数字化书籍），就像水流从管道一头流向另一头，而排版机器在某个位置通过某种开关控制（调整）如何流动。当前已经生效的状态将会随数据流固化在纸面上，也就是排版效果的呈现，这使得 Typst 不能像通用编程语言中那样，只要有需求，随时可以使用代码去读写一起可以访问的状态数据。

Typst 状态机模型的核心特点是以布局顺序驱动状态，不是按照代码执行的顺序来更新状态，而是严格按照元素在最终文档布局中的顺序来应用状态更新。Typst 提供两种更新文档排版机器状态的途径，它们分别是 Set rules 和 Show rules，对应 `#set` 和 `#show` 两个命令（函数）。前者用来更新静态的状态，后者用来动态变更状态。可以设想为 `#set` 就是那个在水管入口控制数据流的检查站，`#show` 则是在水管末端在数据流即将要固化到纸面上那一刻做最后优化的检查站，这些控制状态的行为在排版中称为内容的风格化（Styling）。

从语义上看，set rules 和 show rules 是两套设置状态的方法，两者以不同的思维在影响文档元素的样式设置。对于同一条规则来说（对相同元素作用的规则），前者提供一个默认值，后者对这个默认值做调整修补。基本原则是：先定义规则，后续内容适用规则；set 设置默认值，show 覆盖默认值。不同于 Set rules 直接设置模型状态，Show rules 支持选择器，可以对选中的那些文档对象进行处理。Show rules 看作是以 : 符号为对称轴的两部分，右侧提供一个返回值或可以提供返回值的匿名函数，左侧是一个选择器，支持以下 5 中内容筛选方式： <set_show_rules>

#table(
  columns: 2, stroke: none,
  table.header()[Rule Types][Rule Forms],
  table.hline(),
  [*Text*],       [`show "Text": ..` \ 筛选“文本”进行样式处理或文本替换。],
  [*Regex*],      [`show regex("\w+"): ..` \ 处理正则匹配的内容。],
  [*Label*],      [`show <intro>: ..` \ 处理包含指定标签的内容。],
  [*Everything*], [`show: rest => ..` \ “全能式”，处理所有内容。],
  [*Function*],   [`show heading.where(level: 1): ..` \ 任何函数，都可以配合使用 where 谓词根据指定属性筛选出需要应用规则设置的元素。],
)

#example(```
#{
[This line will be passed by. \ ]

             set text(fill: yellow)
show "text": set text(fill: green)
show "Text": body => {set text(fill: blue); body}

[This text and Text for testing. \ ]
}```, size:(57%, 40%))

其中，文本方式是最容易理解的，比如 `#show "文": "本"` 这条处理规则就会将文档中出现“文”字替换为“本”（当然 show 规则中的这个“文”字不算在内）。第二条稍微强大一点，可以通过正则表达式来匹配目标文本，但是和纯文本规则差别不大，都是通过文档中的文本来匹配来应用规则。需要注意的是，替代文本这种行为是 set rule 不能实现的，它只能对目标元素样式属性设置默认值。

从以上特别对齐过的代码形式可以看到，set rule 其实就是省略的 show 的一种规则。而 show 是一种可以调用各种函数的规则，不仅限于 set 函数。事实上，show rules 就是 Typst 提供的一个用来包装函数作用域的规则，且这种包装和选择器组合在一起（上表就是选择器的五种不同形式）。这个包装过的函数和其它函数的工作逻辑完全一致，上表展示的五种 show 形式中，除了“全能式”表现了匿名函数用于规则处理，其它都是省略了冒号右侧部分。简单来说，show 规则对应的完整形态是一个函数，且称之为 handler，只不过它可以简化成匿名函数，甚至简化到只有一个表达式（这是处于便利性考量而提供的合法语法）。总结来说，show 规则通过选择器决定了哪些元素会被筛选出来处理，handler 这个函数决定了筛选出来的元素如何被处理。可以通过 set rules 修改默认属性，仅在当前 handler 作用域中有效。又或者使用完整函数形态接收选择器筛选到的元素，进行全面的精细的控制，不仅限于可以决定文本是否被输出，可以通过构造元素，生成任意的内容去替代源内容。

还有一点需要明确的是，对于同一个名词，它本身的含义是确定的，但是在 Typst 状态机复合了文档流、编程模型的情况下，不同的使用方式会产生不同的效用。比如文档结构模型中 `heading` 对应的文档中标题，这是基本的含义。当将 `heading` 当作函数使用时，它表示返回文档中具体的标题对象。第三层意思是，这使用 set / show 规则时，`heading` 对应的是标题的状态设置。所以，对应同一个名称，Typst 排版机器至少可以给出函数、元素函数（Element Functions）、状态三种不同的含义。而在这些语义之间的熟练地切换，意味着需要对 Typst 编程模型有非常深入的理解。

目前，只有元素函数（Element Functions）才能和 set rules 一起使用，也就是那些用于创建文档结构或内容的函数，它们通常是 Typst 内置的，并且拥有一个特定的、可被样式化的元素类型（Element Type）。标准库中那些用来在页面呈现内容、图像、文字的函数，基本都是元素函数，所有这些 document, page, text, heading, par, table, list 等等都是内置的元素函数。以页面元素为例，`#set page(..)` 和 `#page(..)` 分别代表了不同含义，虽然两个 `page(..)` 看起来都是在调用函数。但是 Typst 编译器不这么认为，它解析前者这种 set 表达式并不将 `page(..)` 当做函数调用，而是为对应的元素（页面）设置默认值，这就是 set / show rules 中的规则的基本含义。后面这种没有 set 前缀的情形，就是掉用页面构造器，创建页面元素。

目前在 Typst 中，还不支持直接定义原生的自定义元素函数，所以，直接 set 一个普通函数作为规则定义。普通自定义函数与元素函数的一大区别就是无法用于 set 规则。用于 show 规则时，也只能对过滤器挑选到的元素进行处理，而不能直接用来作为选择器，它只返回一个内容块。

Typst 基于 Rust 代码中实现的一套严谨的内部机制判定一个函数是否为元素 (element)，它并非简单地检查函数名，而是通过 Rust 宏和特定的 trait 实现，在编译时就将元素与普通函数区分开来。编译器层面定义 `#[elem]` 宏这个属性宏（attribute macro）来标记元素函数。Rust 编译器看到被 `#[elem]` 标记的 struct 定义时，它会在编译期进行宏替换随机生成大量额外的代码。这些生成的代码赋予了该结构体作为 Typst 元素的所有超能力，使其不再是普通的数据结构。

Rust 宏编程中生成的代码中，最关键的是为 `#[elem]` 标记过的类型实现了多种 trait（特征），正是这些 trait 标志着它成为了一个“元素”。#tblue[*Show trait*] 直接对应了 Typst 中的 show 规则能力。实现了此 trait 的类型，意味着它可以定义一个 show rules 行为，即如何将自身渲染为可视内容，这也是元素的基本能力。#tolive[*Locatable trait*] 对应着该元素在文档中拥有一个位置（location），即可定位元素，支持诸如引用、查询（query）等内省操作，可以通过 here() 获取其位置信息。简单来说，Locatable 就是 Typst 中可定位、可引用元素的基石。

在运行时识别元素函数的方法就是通过 `content.func()` 函数，Typst 脚本层面的代码无法直接看到 Rust 的宏定义。但是 Typst 通过内容类型的 func() 方法暴露了识别机制。通过元素函数（如 heading、figure）创建的所有内容值，其类型都是 `content` 类型，通过其 func() 方法可以获取到创建该内容的元素函数本身。

#example(```typ
#context{
  [
    #text(fill: orange)[
    #let hls = query(heading)
    Headlines number: #hls.len() \
    first == last? #{hls.first().func() == hls.last().func()}]
  ]
}
```, size:(100%, 30%), dy: -2em)


使用以下规则可以给在代码块（raw 元素）的每一行末尾添加一个 ◼ 符号，最后一行除外，并且普通文本不受影响。正则表达是匹配的是一个换行符号，普通文本段落中确实没有 \n 换行符号，它们在输出文件呈现的换行效果是在排版时动态生成的，通过控制字符位置实现。

```typ
#show regex("\n"): it => [◼#it]
```

注意，设置规则时有可能无尽循环导致调用堆栈溢出，maximum show rule depth exceeded。比如以下规则就会因为不断构造出新的 text 而无限迭代，新构造的文本内容就是添加了 prefix 后缀的内容：

```typ
#show text: it => [#it prefix]
```

#let selector = link("https://typst.app/docs/reference/foundations/selector/")[selector]
选择器（#selector）是使用频率非常高的一个功能，它就是用来在文档流中将那些需要调整的对象挑选出来供后续处理，或者在自省（Introspection）代码包中提供的各种方法用它来获取参照对象。选择器可以是以下任意一种对象，用于筛选相匹配的对象：

+ 一个代表元素的函数（element function），即这个函数返回的是一个文档元素；
  - 可以设置字段作为过滤条件，返回与指定字段匹配的元素；
+ 一个字符串（纯文本匹配）或者一个正则表达式（regular expression）;
+ 一个标签（语法格式为 `<label>`）；
+ 一个位置（location），根据这个位置匹配文档对象；

除了以上方式，还可以直接调用选择器构造函数来转换以上任意一种选项，配合选择器提供的 or / and / before / after / within 等方法调整、合并多个选择器。

#Foundations 文档中解释了 Typst 函数结构，每一个 function 都定义了两个方法：

+ `with(..any) → function` 接收可变参数，返回一个新的函数。
+ `where(..any) → selector` 接收可变参数，返回一个选择器。

函数的这两个方法都是在预设（可变参数作为预置值），但作用对象和目的完全不同。简单来说，with 是给函数预设参数，然后返回包装预设状态的函数。而 where 是给选择器预设筛选条件，通过预设可以方便后续调用。Typst 是函数式编程，这些函数都是纯函数，这种一环（函数）套一环的函数调用，能极大地简化程序结构。用纯函数做嵌套包装，能减少重复代码，尤其是当参数很复杂（如一个样式字典），这种包装化简大法就非常好用。所谓纯函数（pure function）即“有相同的输入有相同的输出，且没有副作用”。所谓的副作用（side effects）就是期待之外的作用，纯函数在函数体内包装不对外部环境有影像（真是环保卫士）。如果一个函数对函数内部之外有影响，那么就不是纯函数。比如，以下的 greet 函数，即使在函数体内使用 set 去修改 Typst 状态，它也不是副作用，因为所有影响只在函数作用域生效。 <pure_function>

```typ
#let greet(title, name) = [#title #name]
#let gmr = greet.with("Mr.")
#gmr("Smith")  // Output: "Mr. Smith"

#context query(
  heading.where(level: 1)
    .or(heading.where(level: 2))
)
```

为了确保状态安全，Typst 编译器采用的是绑定（binding）机制而非赋值（assignment），变量与等号组合表示一个稳定的绑定关系，而不是将数据赋值给变量。这两种不同的处理方式，差别就在于绑定的变量值是不可直接修改的，触发使用 let 重新绑定。这就使得变量不可能在某些函数内部修改，即使函数内对同名变量进行重新绑定，也不会影响到外部。参考以下代码片段，注意读取状态需要在上下文中操作。

```typ
// binding 0 to variable x
#let x = 0
#let compute(expr) = {
  x = eval(str(expr)) // Error
  // variables from outside the function are read-only and cannot be modified
}

// binding a state to variable s
#let s = state("x", 0)
#let compute(expr) = [
  #s.update(old => eval(str(expr)))
  Update state to #context s.get()
]
```

状态管理是 Typst 核心机制，也是这部排版机器的实现“时间旅行”的根源。使用自省函数 `state` 创建一个状态对象：这就是管理状态的工具。通过一个唯一的字符串 key 来标识一个状态，然后是一个对应的值，分别通过 get / update 方法读取、修改状态。时间旅行能力由于状态与布局位置绑定，通过状态对象可以从文档的任何位置查询某个特定位置的历史状态值（使用 at 方法），甚至能知道文档结束时的状态值（使用 final 方法）。这能够轻松实现排版中“第 X 页的计数器值”这类需要回溯的复杂逻辑需求。

Typst 中执行 state.update() 并不直接修改变量，而是返回一个不可见的内容片段。只有将这个片段放置到文档中，更新动作才会在该位置生效。状态更新是文档内容而非动作，这强迫你以声明式的方式思考状态变化：

#example(```
#let star = state("star", 0)
#let compute(expr) = {
  star.update(old =>
    eval(expr.replace("⭐", str(old)))
  )
  [New value is #context star.get().]
}

Value at `<home>` is #context star.at(<home>)

#compute("10") \
#compute("⭐ + 3") \
*Here is home.* <home> 
```, fontsize: (9pt, 9pt), size: (60%, 30%))


为了解析这种依赖布局顺序的状态，Typst 引擎会在内部多轮次排版文档，直至所有状态值收敛稳定，这个过程通常限制在 5 次迭代以内。一个重要警告：在设计状态更新逻辑时，应当避免在需要 context 的上下文中去更新状态（例如，根据状态的最终值去更新自身）。这可能导致状态值无法收敛，使编译器陷入死循环。

#let Introspection = link("https://typst.app/docs/reference/introspection/")[Introspection]

在自省（#Introspection）代码包中，Typst 提供了多种方法来“探测”文档数据流中各种有用的状态数据，这些方法多数需要配合当前的上下文（Context）使用：

+ `counter(selector) → counter` 计数器，用于计算文档中的特定对象的数量，比如页面数量、标题数量或自定义计数对象，还可以配合 update 方法更新计数值。计数器方法定义包括：get / display / at / final /  step /  update。比如，显示当前页码，`#context counter(page).display()`，需要通过上下文来输出文本，使用 update 更新计数值则不需要；
+ `here() → location` 这是最简单的自省函数了，就是返回其调用的位置。
+ `locate( selector ) → location` 用来查询指定对象在文档中的位置，接收除了字符串外的所有选择器。
+ `Location` 用于标识文档对象，多数元素都自动分配标识，这些对象都是可定位的文档元素，可以通过 query 查询；
+ `Metadata` 存储和传递可定位但不可见的信息，比如文档的标题、作者、摘要、版本号、甚至是任意一段备注文本存入 metadata，然后在文档的任意位置读取它（可通过标签定位）。元数据可以跨上下文引用，跨越文档结构，被 context 块读取，这为在页眉、页脚或任何地方展示文档元数据提供了统一的数据源；
+ `query(selector) → array` 最常用的查询可定位元素方法，接收除了字符串外的所有选择器，可以在文档内或命令行中执行查询；
+ `State` 创建状态对象用于管理文档中那些有状态的对象，比如分页；

Typst 为 location 类型提供了三个属性，参考以下 Rust 代码。其中 `page` 返回该位置所在页码（NonZeroUsize），一个非零数值。页面编号 `page_numbering` 对应的是编号规则，比如一些书籍中使用罗马数字表示目录的页码，使用阿拉伯数字表示正文的页码。位置属性 (position) 是一个具体位置座标（x/y），用于精确定位。

```rust
#[scope]
impl Location {
    #[func]
    pub fn page(self, engine: &mut Engine, span: Span) -> NonZeroUsize { ... }
    #[func]
    pub fn position(self, engine: &mut Engine, span: Span) -> PagedPosition { ... }
    #[func]
    pub fn page_numbering(self, engine: &mut Engine, span: Span) -> Option<Numbering> { ... }
}
```

#example(```
#metadata("A note") <note>
#context{query(<note>)} \
#context{locate(<note>)}

#context{query(heading).first().location()}
```, fontsize: (9pt, 9pt), size:(60%, 36%))


如果在 Typst CLI 中查询标签则直接输出对象结构：

```typ
$ typst eval 'query(<note>)' --in example.typ
[
  {
    "func": "metadata",
    "value": "This is a note",
    "label": "<note>"
  }
]
```


== Unicode and Identifier

Unicode 是目前全球范围通用的字符集，现代的编程语言都以此为蓝本作为源代码的编码方案，实践者使用最多的是 UTF-16 和 UTF-8 两套编码方案。两者都是变长编码，但是 UTF-16 使用 2 个或 4 个字节来表示一个字符，每个字符要么是 2 字节，要么是 4 字节，只要方案确定，字符对应的字节数量是固定的。由于历史原因（Windows、Java 的内部编码），使用 2 字节是常见的选择，对于大多数字符确实用 2 字节表示就够了，只使用 Unicode 基本多语言平面 Basic Multilingual Plane (BMP) 内的字符。UTF-8 也是变长编码，并且使用 1 到 4 个字节来表示一个 Unicode 字符。其中 1 个字节表一个字符的情形用于 ASCII 字符集的兼容（0-127 使用 1 字节），常用于互联网传输和文件存储，以节省空间。

以下这些 Unicode 通用类别（General Category）中表示字母的子类别的缩写中，基本都是 L 开头表示字母符号（ Letter），数字符号子类缩写使用 N 开头表示数字（Number），Nl 是数字类别下的一种，专指那些看起来像字母的数字符号。标识符号（Identifier）即编程语言中变量的“身份证”，按照编程语言使用习惯，ID 的默认构成规则是使用所有字母、数字字符，以及而外添加的下划线符号，并且不能使用数字符号开头。

#{
  set text(size: 8pt)
  table(
  columns: 3, stroke: none, fill: (x,y) => if x * y == 0 { color.aqua },

  table.header()[缩写][全称][说明],
  table.hline(),

  [Lu], [Uppercase Letter],       [大写字母，如 A、Á、Γ],
  [Ll], [Lowercase Letter],       [小写字母，如 a、á、μ],
  [Lt], [Titlecase Letter],       [首字母大写字母，仅用于少数特殊字符，如 ǅ (DZ with Caron)],
  [Lm], [Modifier Letter],        [修饰字母，如 ʰ (上标 h)、ʳ (上标 r)],
  [Lo], [Other Letter],           [其他字母，包括象形文字等，如中文 文、日文 あ],
  [Nl], [Letter Number],          [字母数字，罗马数字、带圈数字等，如 Ⅰ (罗马数字)],
  [Nd], [Decimal Digit Number],   [十进制数字，最常用的 0-9 及其在其他文字系统中的对应数字（如阿拉伯文数字 ٠١٢）。这是 ID_Continue 包含的类别。],
  [No], [Other Number],           [其他数字，不属于上述两类的数字。例如，上标数字 ¹²³、带圈数字 ①②③、分数 ½ 等。],
  [Mn], [Nonspacing Mark],        [非间距组合标记，属于 ID_Continue 字符。用于添加变音符号，不占额外宽度。´ (U+0301, 重音符) 、̣  (U+0323, 下加点)],
  [Mc], [Spacing Combining Mark], [间距组合标记，属于 ID_Continue 字符。用于添加变音符号，但会占用额外宽度。主要出现在一些印度系文字（如天城文）中。],
  [Nd], [Decimal Digit Number],   [十进制数字，属于 ID_Continue 字符。0-9 (U+0030-U+0039)，及其他文字系统中的数字],
  [Pc], [Connector Punctuation],  [连接符标点，属于 ID_Continue 字符，下划线等少数特例可以作为 ID_Start 字符。\_ (U+005F, 下划线)、‿ (U+203F, 连接号)。],
  )
}

Unicode 作为一套复杂的字符集方案，有许多在字符处理技术上的创新，比如其中的组合字符（Combining Character）就是其中的一大特色。组合字符是那些本身不独立使用，而是附加在另一个“基础字符”（Base Character）之上，用以修改其发音、语调或外观的字符。例如，在字母 e 上方添加一个重音符 ´，就构成了 é。从外观上看 `é → e + ́  = ́e` 并不能分辨这两个看起来一样的字符，但是在编码上，等号后的这个包含两个符号，而前面的 é 确实是一个字符。可以通过程序来检测两个看似相同的字符背后那些看不见的字节：

#example(`
Length of "é" is #"é".len()\
Length of "́e" is #"́e".len()\
`, fontsize: (9pt, 9pt), size: (100%, 35%))

Unicode 标准化形式（Normalization Forms）定义了四套算法，用于将不同的字符序列转换为一个标准的形式，以解决相同视觉字符存在多种编码方式的问题（例如带重音的字母）。它们的区别在于两种不同的处理方式组合而成：先分解 (Decompose)，再组合 (Compose) 或是仅分解不组合；同时是否执行兼容分解 (Compatibility Decomposition)。兼容性 Compatibility 的缩写会与组合一词重合，因此采用它源于德文单词 Kompatibilität 中的字母 K 来表示。

#text(size:8.6pt)[
+ Normalization Form D (NFD)：只分解，将字符完全分解为规范形式。例如 `é → e + ́ `。
+ Normalization Form C (NFC)：先分解，然后规范组合。先进行 NFD 分解，再按规范顺序重新组合。Rust 标识符采用。
+ Normalization Form KD (NFKD)：兼容分解，将字符完全分解为兼容形式，如 ﬁ → f + i。
+ Normalization Form KC (NFKC)：兼容分解，然后规范组合。先进行 NFKD 分解，再按规范顺序重新组合。
]

这些算法的关键区别是规范 (Canonical) 和兼容 (Compatibility)。*规范分解*保持字符的语义和格式不变，只改变其编码方式。例如，将 é 分解为 e 和重音符，它们仍然表示同一个字符 é。*兼容分解*是为了统一视觉形式或实现互通性，将某些字符映射为更常见的、但可能丢失部分格式信息的字符。例如：

- ﬁ (U+FB01, LATIN SMALL LIGATURE FI) → f + i (丢失了连字格式)
- ¹ (U+00B9, SUPERSCRIPT ONE) → 1 (丢失了上标格式)
- ⑳ (U+2473, CIRCLED NUMBER TWENTY) → 20 (丢失了带圈格式)

在这套复杂的 Unicode 字符集下，编程语言要判断某个字符串是否为标识符也是个问题。#link("https://www.unicode.org/reports/tr31/")[Unicode® Standard Annex #31 - Unicode Identifiers and Syntax] 是关于编程语言的标识符和语法的字符集附件，文件中 Table 2. Properties for Lexical Classes for Identifiers 定义了两对四个核心的属性，指示各自包含了哪些派生自 General Category 的字符：

+ *ID_Start* 代表了表示符号起始的那个字符，按照习惯它是不能为数字的，按照 UnicodeSet 记号法，它包含的字符可以是 [L, Nl, Other_ID_Start, - Pattern_Syntax, - Pattern_White_Space]，也就是所有语言的字母（大写、小写、修饰、其他）、字母数字（如罗马数字），减去具有语法意义的符号和空白符。
+ *XID_Start* 继承 ID_Start 的基础上，应用 NFKC 规范化后得到的字符，也就是 X 指示的“扩展版”。在 ID_Start 的基础上，支持兼容性等价的字符。例如，U+00B5 (µ) 和 U+03BC (μ) 经过 NFKC 规范化后可能等价。
+ *ID_Continue* = [ID_Start, Mn, Mc, Nd, Pc, Other_ID_Continue, -Pattern_Syntax, -Pattern_White_Space]。也就是在 ID_Start 字符的基础上增加了组合用符号（如重音符号）、十进制数字、连接符标点（如下划线 `_`），减去语法符号和空白符。
+ *XID_Continue* 在 ID_Continue 基础上，应用 NFKC 规范化后得到的字符。也被称为 “标识符字符”。包含 XID_Start 的所有字符，并额外包含经过 NFKC 规范化后仍有效的组合符号、数字和连接符。这是实践中最常用的属性。

#example(`
#let micro    = "µ"    // U+00B5
#let greek-mu = "μ"    // U+03BC

Does #micro equals to #greek-mu? #{micro == greek-mu}\

#let uft8info(c) = [
  #let opts = (signed: false, endian: "big")
  #let val = int.from-bytes(bytes(c), ..opts)
  - Unicode Symbol: #c
    - Len: #c.len()
    - Hex: #upper(str(val, base: 16))
]

#uft8info(micro)
#uft8info(greek-mu)

Binary byte values:
- #micro = #array(bytes(micro))\
- #greek-mu   = #array(bytes(greek-mu  ))\
`, fontsize: (9pt, 9pt), size: (100%, 32%), alignment: bottom + right, dy: -1em)

Rust 代码库 unicode-ident 就是社区对 XID_Start 和 XID_Continue 这两个属性判断的高性能实现。它的核心优化策略包括：

+ 基于 Trie 树 (前缀树) 的压缩存储：将庞大的 Unicode 码点空间，通过一个两层或三层的 Trie 树结构进行前缀压缩，大幅减少存储空间。对于频繁出现的连续码点范围，通过共享节点来避免重复存储。
+ 512 bits 大位图块 (Chunk)：在 Trie 树的叶子节点，使用 512 bits (64 字节) 的位图来存储该区间内每个码点是否属于该属性。这比 ucd-trie 的 64 位块更大，能在索引大小和数据去重之间找到更好的平衡点，减少总存储量。
+ 双属性联合压缩：将 XID_Start 和 XID_Continue 两个属性存储在同一棵 Trie 树中，利用两者位图之间高度的相似性（见下图），进一步压缩了冗余数据。

通过这种紧凑的数据结构和极少的分支预测（查找过程几乎是线性指令流），在性能和空间上都达到了非常出色的平衡，这也是它被广泛用于 Rust 编译器（rustc）等性能敏感场景的原因。以下表格展示了 unicode-ident 与其它同类库的性能差异，测试使用 100% 非 ASCII 字符。

#table(
  columns: (auto, auto, auto, 1fr),
  stroke: none,
  fill: (row, col) => if row == 0 { rgb("#e8e8e8") } else { none },
  
  table.header()[实现方案][静态存储大小][查找速度][核心数据结构],
  table.hline(),
  [`unicode-ident`], [10.4 K], [1.66 ns], [双层 Trie + 512-bit 位图块，双属性联合压缩],
  [`unicode-xid`],   [11.8 K], [9.35 ns], [排序后的字符区间数组 + 二分查找],
  [`ucd-trie`],      [10.3 K], [2.53 ns], [三层 Trie + 64-bit 位图块],
  [`roaring`],       [66.1 K], [5.12 ns], [压缩位图 (Roaring Bitmap)],
)


== Lexer and Parser 

Typst 文档从文本内容到 PDF 文档导出这一个整个流程中，最前期的阶段就是文本解析工作：

+ 源代码：\*.typ 中编写的代码（字符串）。
+ Lexer (词法分析器) 做扫描工作，读取字符串，根据规则切分，忽略注释和空白，输出 Token 流。
+ Parser (语法分析器) 做解析工作，接收 Token 流，从形式语言语法定义的起始符号开始，按照语法规则构建出语法树（AST, Abstract Syntax Tree）。

这里使用到的概念是解析器 (Parser) 和分析器 (Analyzer / Parser)。解析器特指进行语法分析 (Syntax Analysis) 的程序，也就是依据形式语言文法规则进行解析工作。分析器概念更广，既可特指解析器 (Parser)，也可泛指编译器前端所有分析阶段的组件，如词法分析器 (Lexer)、语法分析器 (Parser)、语义分析器 (Semantic Analyzer) 等等。

简单来说，Typst 编译器的初期工作核心任务是读懂文本中的单词，将源代码的字符流，转换成一个个有意义的、最小的词法单元（Token）。读懂句子意思就是根据语言的语法规则，检查 Token 流的结构是否符合规则定义，保证语法上的正确性，并将其组合成抽象的语法树（AST）以便后续工作的开展。

#figure(
  caption:[Typst High-Level Architecture]
  )[
  #include "typst_architecture.typ" 
] <architecture>

编译器算法大多是以 LR 或 LL 命名，这两组字母不仅仅是“左右”的区别，更是两种分析代码文本（解析器的工作）的两种思维的碰撞，也是形式语言理论中用于描述语法分析器（Parser）行为的两个核心缩写。它们的命名本身就精确地揭示了分析器的运行方式。LR 算法是开创编译器时代的标志，命名中第一个字母 L 表示输入符号流（Input）的读取方向——Left-to-right，即从左到右读取源代码文本。这个规则几乎适用一切编译器算法，无论是 LR 还是 LL 系列算法，第一个字母的 L 都表示编译器程序从左到右读入代码文本。第二个字母代表是解析器算法的核心思维差异，也就是如何解析代码文本，L / R 分别代表 Leftmost / Rightmost derivation，即最左/最右#tblue[推导]的构建方式。所谓#tblue[推导]就在读取源代码字符过程中如何判断它是否符合语言语法定义，又属于何种表达。简单来说，就是判断当前所读取的字符是否是有效的符合语法规范的。

这些解析算法命名中还用到第三个字母，就是用 k 表示确定分析策略所需的向前查看（Lookahead）符号数量，字母 k 的本意是“偷瞄”（Lookup），理论意义是解析能力的指标，工程意义是性能与功能的权衡（trade-off），在代码中的意义就是 Lexer 类型的 next() 方法中根据读取到的字符选择相应的流程控制。这个数字（预读取字符数量）指示了分析器在做出决策时，需要提前查看输入流中后续的多少个符号。常见的实现中选取 k=1，k 值越大，预读取符合数量越多确定性越高，分析器能处理的语法就越复杂，但是解释器的状态表和构造过程也会变得更庞大和复杂，需要消耗更大量的内存。因此这些衍生算法通常简称为 LR(1) 或 LL(1)，而 LR(k) 或 LL(k) 是这两类算法的泛称。

在计算机编译器发展历史上的节点：

- 1956 年：Chomsky 给出上下文无关文法，奠定形式语言基础
- 1965 年：Knuth 27 岁，在加州理工任教，发表本论文。给出 LR(k) 定义 + 等价定理 + 构造算法。当时被认为“理论漂亮但表太大不实用”
- 1969 年：DeRemer 提出 SLR(1)，状态表大小可接受
- 1971 年：DeRemer 又提出 LALR(1)，识别力强于 SLR、状态表小于 LR(1)
- 1975 年：Stephen Johnson 在 AT&T Bell Labs 基于 LALR(1) 实现 yacc。从此 Unix 工具链 + C 编译器全用上 LR 思想
- 1980 年代起：bison 兼容 yacc，进入 GNU；2000 年后 menhir / ocamlyacc / GLR 各家变体百花齐放

Donald Knuth 开创性发明了 LR(k) 解析算法（On the translation of languages from left to right, Information and Control vol.8 issues 6: 607–639, Knuth 1965)，证明了给一个 LR(k) 文法，可以机械地构造一个解析器，扫一遍输入就能判断对错并产出语法树，后续衍生出一系列的优化算法。LR 语法解析器，从左往右读取输入流，进行最右推导，它可以在线性时间里识别任何确定性的上下文无关的语言（context-free language）。然而，最右推导需要大的内存消耗，由于当时计算机内存有限，实现一个 LR 解析器并不实用。为了解决这个缺点，Frank DeRemer 在 1969 年提出了两种简化版本的 LR解 析器，即Look-Ahead LR 和 Simple LR，分别简写为 LALR 和 SLR。这两个简化版本以降低语言识别能力为代价，获取更少的内存消耗（降低硬件依赖）。其中 LALR 是能力最强的一个选择，之后，1977 年，发明了对 LR 解析器的内存优化，但 LR 解析器依然没有简化的版本的内存效率高。

1979 年，Frank DeRemer 和 Tom Pennello 宣布了一系列对 LALR 的优化，进一步提高了内存效率，使得 LALR 得到了广泛的应用，是 Yacc、Bison 等经典工具的基础。像其他类型的 LR 解析器一样，在对输入字符串从左往右扫描一遍的情况下，LALR 解析器对于查找单个正确的自底向上的解析器是非常高效的，因为它不需要回溯。像定义描述的，作为一个向前看的解析器，它使用向前看的机制，LALR(1) 是最常用的情况。

实现上的问题
因为LALR解析器使用自右推导，而不是更加直观的自左推导，要理解它如何工作有些困难。这使得找到一个正确的和高效的LALR语法非常迫切和耗时。基于同样的原因，错误报告会很难，因为LALR解析器的错误不能转换成对用户有意义的信息。因为这个原因，递归下降解析器(recursive descent parser)有时是比LALR解析器更好的选择。它需要更多的手写代码，因为它语言识别能力不够强大，但是它没有LALR解析其的特殊难题，因为它执行自左推导。


L 在 LL 中：代表 Leftmost derivation，即最左推导。这意味着分析器会尝试按照最左推导的方式，从起始符号开始，逐步展开语法规则，试图匹配输入的符号串。
R 在 LR 中：代表 Rightmost derivation，即最右推导。不过，LR 分析器的实际工作方式是“反向”的最右推导，即通过规范归约（Canonical Reductions），从输入串开始，逐步归约回起始符号。这个过程可以被看作是反向的最右推导。


一般上讲，解析程序是一个可以解析使用形式语言（formal language）编写的语法规则的程序。语言学大佬乔姆斯基（Chomsky）的形式语言理论在计算机科学中得到普遍的应用，形式语言在编译程序中是一个极其核心的概念。简单来说，它是为了特定目的而设计的、带有严格规则的符号系统。简单来说，人类使用的自然语言，如中文、英语，是自然演化、充满例外和歧义的，不能直接用来表达计算机的严密的系统逻辑。而形式语言是一套是人为设计的语言，规则精确、无歧义，每一个符号的含义都严格定义，比如各种编程语言、数学公式都是符合某种形式语言规则的形式语言。计算机领域中常用严格 BNF/EBNF 形式给出的形式语法规则定义，可惜目前 Typst 官方文档没有正式提供相应的文档，的是语法元素速查表，而非完整的文法定义。

可以通过 typst-syntax 模块的源代码来反推 Typst 形式语言的大概结构，其中主要是 lexer.rs 源代码文件，这是 Typst 编译器前端词法分析器的实现，它定义了 Typst 形式语言中最底层、最具体的词法规则。这些规则将源代码的字符流转换为有意义的词法单元——记号（Token），代码中使用 _SyntaxKind_ 类型表示不同的记号。从这份代码文件中可以看到 Typst 支持 Shebang 功能，也就是在 Typst 源代码文件首行中使用 `#!` 开头的内容，源自 Unix 时代的概念，用于 shell 环境中执行指定的程序。对应 Typst 就可以像以下这样使用：

```typ
#!/usr/bin/env -S bash
typst eval "sys.version"
typst --version
```

从一个高度简化的形式语言结构角度看，Typst 的语法设计可以简化为以下 EBNF 规则，这里定义的形式语言起始符号是 _Source_，从人类阅读习惯上讲，起始符号是形式语言的起点。这里可以看到 _Source_ 这条规则可以包含以下三种顶级元素，分别对应 Typst 的三种工作模式：标记内容 (Markup Content) 是文档的主体，默认的模式，如普通文本、标题 (= ...)、子弹头列表 (- ...)、有序列表 (+ ...) 等等；代码表达式 (Code Expression) 是以 `#` 开头进入对应的代码模式 (Code Mode)，例如 `#let x = 1`；数学公式 (Math Expression) 由 `$...$` 或者 `$ ... $` (block) 包裹的数学模式内容。这是一个简单的 .typ 文件的结构的顶层视角，服务于讲解解析程序的基本原理，并没有深入定义这三种模式下的形式语法规则，只是有选择地给出标识符、标签的语法规则。

```ebnf
Source ::= MarkupContent | CodeExpression | MathExpression
...
Identifier ::= (XID_Start | '_') (XID_Continue | '_' | '-')*
...
LabelName ::= (XID_Start | '_') (XID_Continue | '_' | '-' | ':' | '.')*
Label ::= '<' LabelName '>'
```

简单来说，这两大类解析算法的具体思维差异差别：LL 分析器是一个自顶向下（Top-down）的预测程序，LR 分析器是一个自底向上（Bottom-up）的侦探程序。注意，自顶向下（Top-down）和自底向上（Bottom-up）是两种工程思维，不是区分 LL 或 LR 的基本要素。可以用 `#let a = 1 + 2` 这个数学表达式的解析过程来说明。

LL 分析器从语法的起始符号开始，尝试根据当前的输入符号来预测应该使用哪条产生式规则。如果预测错误，就发生回溯，LL(1) 通过查看一个符号来避免回溯。例如，解析器程序在处理到 `if` 这两个字符时就可以预测到是 if-stmt，这个匹配过程是：起始符号 ➜ 展开 ➜ 匹配输入，也就是 Top-down 的含义：从形式语言的顶部（起始符号）开始，逐步预测走向更深层的规则的过程。

LR 解析器是确定性的，这意味着它在每个状态下，对于给定的一个向前看符号，分析表中至多只有一个动作（移进或归约）。这种确定性来源于其预构建的分析表，该表确保了解析过程无需回溯。LR 解析器（以及其变体 LALR、SLR）在用于无二义性文法 (Unambiguous Grammar) 时，才能保证确定性解析，也就没有文法二义性 (Ambiguity)。而这就会导致这类解析器的工程实现中，需要的状态数量巨大，可能呈指数级增长，意味着内存需求巨大。


下面从原理、匹配机制和与二义性文法的冲突来为你拆解。

⚖️ 二义性文法会如何影响 LR 解析？
如果 LR 解析器直接用于二义性文法 (Ambiguous Grammar)，其确定性会被破坏。所谓的“二义性”，意味着对于同一段输入，可以构造出多棵不同的语法树，这会导致分析表构建时出现冲突 (Conflict)，即对于某个状态和向前看符号的组合，分析表中出现了多个可行的动作，使得解析器无法确定唯一的解析路径。


LR 分析器它从输入符号着手，将它们逐一移入一个栈里，移入（Shift）的内涵。

然后，它会查看栈顶的一串符号，看是否匹配某条语法规则的右部，如果匹配，就“归约”为该规则的左部非终结符。

例如，看到 1 和 +，再看到 2，一旦发现栈顶的 1 + 2 匹配了 expr + expr 的规则，就归约为更大的 expr。匹配过程是：输入 -> 移入 -> 归约 -> 起始符号。

🎯 总结
LL 的关键词是 推导（Derivation），它模仿了语言生成的“展开”过程。

LR 的关键词是 归约（Reduction），它模仿了逆向的“组合”过程。

这个命名差异直接反映了两种分析策略的根本不同：LL 是主动预测，而 LR 是被动识别与归纳。这也解释了为什么 LL 解析器通常需要更明确的语法规则（以避免歧义），而 LR 解析器可以处理更广泛的语法，但构建和理解起来更复杂。



= Typst CLI

Welcome to Typst, we are glad to have you here! ❤️

If you are new to Typst, start with the tutorial at https://typst.app/docs/tutorial/.
To get a quick start with your first project, choose a template on https://typst.app/universe/.

Here are the most important commands you will be using:

- Compile a file once: typst compile file.typ
- Compile a file on every change: typst watch file.typ
- Set up a project from a template: typst init `@preview/<TEMPLATE>`

Learn more about these commands by running typst help.

If you have a question, we and our community would be glad to help you out on
the Typst Forum at https://forum.typst.app/.

Happy Typsting!

#let cli-table(header, child, ..opts) = {
  let cols = ()
  let len = header.len()
  for (key, value) in header.enumerate() {
    if key == len - 1 { cols.push(70%) } else { cols.push(1fr) }
  }
  return table(
    // columns: (10%, 50%), 
    columns: (..cols), 
    stroke: none, row-gutter: 2pt,
    fill: (x,y) => if y == 0 { aqua } else 
      if calc.rem(y, 2) == 0 { olive.lighten(85%) },
    table.header(..(header.map(it => 
      text(stroke:0.86pt + blue, fill: white.transparentize(0%), it)))),
    table.hline(stroke: 0.4pt, ), table.vline(stroke: 0.4pt, x: 1),
    ..opts,
    ..child,
  )}

#let lk(l) = link(l)[#repr(l).slice(1,-1)]
#let pdfversions = grid(columns: 3, column-gutter: 2.251em, row-gutter: 1em,
    [1.4:  PDF 1.4]  ,  [1.5:  PDF 1.5]  ,  [1.6:  PDF 1.6]  ,  [1.7:  PDF 1.7]  ,
    [2.0:  PDF 2.0]  ,  [a-1b: PDF/A-1b] ,  [a-1a: PDF/A-1a] ,  [a-2b: PDF/A-2b] ,
    [a-2u: PDF/A-2u] ,  [a-2a: PDF/A-2a] ,  [a-3b: PDF/A-3b] ,  [a-3u: PDF/A-3u] ,
    [a-3a: PDF/A-3a] ,  [a-4:  PDF/A-4]  ,  [a-4f: PDF/A-4f] ,  [a-4e: PDF/A-4e] ,
    [ua-1: PDF/UA-1] ,
  )

== Typst CLI summary

Typst 0.15.1 (9dfd3a08)

Usage: typst.exe [OPTIONS] `<COMMAND>`

#cli-table(([Commands],[Notes]),(
  [*#lk(<compile>)*],     [Compiles an input file into a supported output format [aliases: c]],
  [*#lk(<watch>)*],       [Watches an input file and recompiles on changes [aliases: w]],
  [*#lk(<init>)*],        [Initializes a new project from a template],
  [*#lk(<eval>)*],        [Evaluates a piece of Typst code, optionally in the context of a document],
  [*#lk(<fonts>)*],       [Lists all discovered fonts in system and custom font paths],
  [*#lk(<update>)*],      [Self update the Typst CLI],
  [*#lk(<completions>)*], [Generates shell completion scripts],
  [*#lk(<info>)*],        [Displays debugging information about Typst],
  [*#lk(<query>)*],       [Processes an input file to extract provided metadata (deprecated, use `eval` instead)],
  [*#lk(<help>)*],        [Print this message or the help of the given subcommand(s)],
))

#cli-table(([Options],[Notes]),(
  [    --color `<COLOR>`], [Whether to use color. When set to `auto` if the terminal to supports it [default: auto] [possible values: auto, always, never]],
  [    --cert `<CERT>`  ], [Path to a custom CA certificate to use when making network requests [env: TYPST_CERT=]],
  [-h, --help           ], [Print help],
  [-V, --version        ], [Print version],
))

WARNING:  #lk(<query>) is deprecated, use `eval` instead.

Resources:

-  Tutorial:                 https://typst.app/docs/tutorial/
-  Reference documentation:  https://typst.app/docs/reference/
-  Templates & Packages:     https://typst.app/universe/
-  Forum for questions:      https://forum.typst.app/


== command help <help>

Print this message or the help of the given subcommand(s)

Usage: typst.exe help [COMMAND]...


#cli-table(([Arguments],[Notes]),(
  [[COMMAND]...], [ Print help for the subcommand(s)],
  [-h, --help],   [ Print help (see a summary with '-h')],
))


== Typst CLI Options

#text(size:8pt, cli-table(columns: (auto, auto, auto), ([Options],[Commands], [Notes]),(
[-f, --format `<FORMAT>`  ],[compile, watch, info              ],[输出格式 [pdf, png, svg, html, bundle]],
[--root `<DIR>`           ],[compile, eval, query, watch       ],[配置项目根目录],
[--input `<key=value>`    ],[compile, eval, query, watch       ],[添加键值对，通过 sys.inputs 访问],
[--font-path `<DIR>`      ],[compile, eval, fonts, query, watch],[添加字体搜索目录],
[--ignore-system-fonts    ],[compile, eval, fonts, query, watch],[忽略系统字体],
[--ignore-embedded-fonts  ],[compile, eval, fonts, query, watch],[忽略 Typst 嵌入字体],
[--package-path `<DIR>`   ],[compile, eval, init, query, watch ],[本地包路径],
[--package-cache-path ..  ],[compile, eval, init, query, watch ],[包缓存路径],
[--creation-timestamp ..  ],[compile, eval, query, watch       ],[文档创建时间（UNIX 时间戳）],
[--pretty                 ],[compile, eval, info, query        ],[美化输出（JSON/HTML/SVG/PDF）],
[--pages `<PAGES>`        ],[compile, watch                    ],[导出指定页面（逗号分隔，支持范围如 2,3-6,8-）],
[--pdf-standard ..        ],[compile, watch                    ],[PDF 标准合规性 [见下方列表]],
[--no-pdf-tags            ],[compile, watch                    ],[禁用 PDF 标签（降低无障碍性）],
[--ppi `<PPI>`            ],[compile, watch                    ],[PNG 导出的像素密度 [默认: 144]],
[--deps `<PATH>`          ],[compile, watch                    ],[输出依赖列表文件路径（- 表示 stdout）],
[--deps-format ..         ],[compile, watch                    ],[依赖列表格式 [json, zero, make]],
[-j, --jobs `<JOBS>`      ],[compile, eval, query, watch       ],[并行编译任务数],
[--features `<FEATURES>`  ],[compile, eval, query, watch       ],[启用实验性功能 [html, bundle, a11y-extras]],
[--diagnostic-format ..   ],[compile, eval, query, watch       ],[诊断信息格式 [human, short]],
[--open [`<VIEWER>`]      ],[compile, watch                    ],[编译后打开输出文件],
[--timings `<OUTPUT_JSON>`],[compile, watch                    ],[输出性能分析数据（实验性）],
[--in `<IN>`              ],[eval                              ],[在指定文件上下文中执行代码],
[--target `<TARGET>`      ],[eval, query                       ],[编译目标 [paged, html, bundle]],
[--field `<FIELD>`        ],[query                             ],[提取指定字段],
[--one                    ],[query                             ],[仅提取一个元素],
[--format `<FORMAT>`      ],[eval, info, query                 ],[序列化格式 [json, yaml]],
[--variants               ],[fonts                             ],[列出字体族的样式变体],
[--force                  ],[update                            ],[强制降级到旧版本],
[--revert                 ],[update                            ],[回滚到上次更新前的版本],
[--backup-path `<FILE>`   ],[update                            ],[备份文件路径],
[--no-serve               ],[watch                             ],[禁用 HTML 导出的内置 HTTP 服务器],
[--no-reload              ],[watch                             ],[禁用 HTML 导出的热重载脚本],
[--port `<PORT>`          ],[watch                             ],[HTML 服务器端口（默认 3000-3005 中第一个空闲端口）],
)))

== command info <info>

Displays debugging information about Typst

Usage: typst.exe info [OPTIONS]

#cli-table(([Options],[Notes]),(
  [-f, --format `<FORMAT>`], [
          The format to serialize in, if it should be machine-readable.
          
          If no format is passed the output is displayed human-readable. Note
          that human-readable format truncates the build commit hash value.
          
          [possible values: json, yaml]],

      [--pretty], [
          Whether to pretty-print the serialized output.
          
          Only applies to JSON format.],
))


== command init <init>

Initializes a new project from a template

Usage: typst.exe init [OPTIONS] `<TEMPLATE>` [DIR]

#cli-table(([Arguments],[Notes]),(
  [`<TEMPLATE>`], [
          The template to use, e.g. `@preview/charged-ieee`.
          
          You can specify the version by appending e.g. `:0.1.0`. If no version
          is specified, Typst will default to the latest version.
          
          Supports both local and published templates.],

  [[DIR]], [The project directory, defaults to the template's name.]
))


#cli-table(([Options],[Notes]),(
      [--package-path `<DIR>`], [
          Custom path to local packages, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_PATH=]],

      [--package-cache-path `<DIR>`], [
          Custom path to package cache, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_CACHE_PATH=]],
))


== command compile <compile>

Compiles an input file into a supported output format

Usage: typst.exe compile [OPTIONS] `<INPUT>` [OUTPUT]

#cli-table(([Arguments],[Notes]),(
  [`<INPUT>`], [Path to input Typst file. Use `-` to read input from stdin],
  [[OUTPUT]],  [Path to output file (PDF, PNG, SVG, or HTML). Use `-` to write output to stdout.],
))

For output formats emitting one file per page (PNG & SVG), a page number template must be present if the source document renders to multiple pages. Use `{p}` for page numbers, `{0p}` for zero padded page numbers and `{t}` for page count. For example, `page-{0p}-of-{t}.png` creates `page-01-of-10.png`, `page-02-of-10.png`, and so on.


#cli-table(([Options],[Notes]),(
  [-f, --format `<FORMAT>`], [
          The format of the output file, inferred from the extension by default
          
          [possible values: pdf, png, svg, html, bundle]],

      [--root `<DIR>`], [
          Configures the project root (for absolute paths)
          
          [env: TYPST_ROOT=]],

      [--input `<key=value>`], [
          Add a string key-value pair visible through `sys.inputs`],

      [--font-path `<DIR>`], [
          Adds additional directories that are recursively searched for fonts.
          
          If multiple paths are specified, they are separated by the system's
          path separator (`:` on Unix-like systems and `;` on Windows).
          
          [env: TYPST_FONT_PATHS=]],

      [--ignore-system-fonts], [
          Ensures system fonts won't be searched, unless explicitly included via
          `--font-path`
          
          [env: TYPST_IGNORE_SYSTEM_FONTS=]],

      [--ignore-embedded-fonts], [
          Ensures fonts embedded into Typst won't be considered
          
          [env: TYPST_IGNORE_EMBEDDED_FONTS=]],

      [--package-path `<DIR>`], [
          Custom path to local packages, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_PATH=]],

      [--package-cache-path `<DIR>`], [
          Custom path to package cache, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_CACHE_PATH=]],

      [--creation-timestamp `<UNIX_TIMESTAMP>`], [
          The document's creation date formatted as a UNIX timestamp.
          
          For more information, see
          \<https://reproducible-builds.org/specs/source-date-epoch/>.
          
          [env: SOURCE_DATE_EPOCH=]],

      [--pretty], [
          Whether to pretty-print produced output.
          
          This formats the output in a more human-readable, but less
          space-efficient way. Affects HTML, SVG, and PDF export, but not PNG
          export.],

      [--pages `<PAGES>`], [
          Which pages to export. When unspecified, all pages are exported.
          
          Pages to export are separated by commas, and can be either simple page
          numbers (e.g. '2,5' to export only pages 2 and 5) or page ranges (e.g.
          '2,3-6,8-' to export page 2, pages 3 to 6 (inclusive), page 8 and any
          pages after it).
          
          Page numbers are one-indexed and correspond to physical page numbers
          in the document (therefore not being affected by the document's page
          counter).],

      [--pdf-standard `<PDF_STANDARD>`], [
          One (or multiple comma-separated) PDF standards that Typst will
          enforce conformance with

          Possible values: #pdfversions],

      [--no-pdf-tags], [
          By default, even when not producing a `PDF/UA-1` document, a tagged
          PDF document is written to provide a baseline of accessibility. In
          some circumstances (for example when trying to reduce the size of a
          document) it can be desirable to disable tagged PDF],

      [--ppi `<PPI>`], [
          The PPI (pixels per inch) to use for PNG export
          
          [default: 144]],

      [--deps `<PATH>`], [
          File path to which a list of current compilation's dependencies will
          be written. Use `-` to write to stdout],

      [--deps-format `<DEPS_FORMAT>`], [
          File format to use for dependencies
          
          [default: json]

          Possible values:
          - json: Encodes as JSON, failing for non-Unicode paths
          - zero: Separates paths with NULL bytes and can express all paths
          - make: Emits in Make format, omitting inexpressible paths],

  [-j, --jobs `<JOBS>`], [
          Number of parallel jobs spawned during compilation. Defaults to number
          of CPUs. Setting it to 1 disables parallelism],

      [--features `<FEATURES>`], [
          Enables in-development features that may be changed or removed at any
          time
          
          [env: TYPST_FEATURES=]
          [possible values: html, bundle, a11y-extras]],

      [--diagnostic-format `<DIAGNOSTIC_FORMAT>`], [
          The format to emit diagnostics in
          
          [default: human]
          [possible values: human, short]],

      [--open [`<VIEWER>`]], [
          Opens the output file with the default viewer or a specific program
          after compilation. Ignored if output is stdout],

      [--timings `<OUTPUT_JSON>`], [
          Produces performance timings of the compilation process.
          (experimental)
          
          The resulting JSON file can be loaded into a tracing tool such as
          https://ui.perfetto.dev. It does not contain any sensitive information
          apart from file names and line numbers.],
))


== command completions <completions>

Generates shell completion scripts

Usage: typst.exe completions `<SHELL>`


#cli-table(([Arguments],[Notes]),(
  [`<SHELL>`], [The shell to generate completions for [possible values: bash, elvish, fish, powershell, zsh]],
))


== command eval <eval>

Evaluates a piece of Typst code, optionally in the context of a document

Usage: typst.exe eval [OPTIONS] `<EXPRESSION>`


#cli-table(([Arguments],[Notes]),(
  [`<EXPRESSION>`], [The piece of Typst code to evaluate],
))


#cli-table(([Options],[Notes]),(
      [--in `<IN>`], [
          A file in whose context to evaluate the code. Can be used to
          introspect the document. Use `-` to read input from stdin],

      [--target `<TARGET>`], [
          The target to compile for
          
          [default: paged]

          Possible values:
          - paged:  PDF and image formats
          - html:   HTML
          - bundle: Bundle],

      [--format `<FORMAT>`], [
          The format to serialize in
          
          [default: json]
          [possible values: json, yaml]],

      [--pretty], [
          Whether to pretty-print the serialized output.
          
          Only applies to JSON format.],

      [--root `<DIR>`], [
          Configures the project root (for absolute paths)
          
          [env: TYPST_ROOT=]],

      [--input `<key=value>`], [
          Add a string key-value pair visible through `sys.inputs`],

      [--font-path `<DIR>`], [
          Adds additional directories that are recursively searched for fonts.
          
          If multiple paths are specified, they are separated by the system's
          path separator (`:` on Unix-like systems and `;` on Windows).
          
          [env: TYPST_FONT_PATHS=]],

      [--ignore-system-fonts], [
          Ensures system fonts won't be searched, unless explicitly included via
          `--font-path`
          
          [env: TYPST_IGNORE_SYSTEM_FONTS=]],

      [--ignore-embedded-fonts], [
          Ensures fonts embedded into Typst won't be considered
          
          [env: TYPST_IGNORE_EMBEDDED_FONTS=]],

      [--package-path `<DIR>`], [
          Custom path to local packages, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_PATH=]],

      [--package-cache-path `<DIR>`], [
          Custom path to package cache, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_CACHE_PATH=]],

      [--creation-timestamp `<UNIX_TIMESTAMP>`], [
          The document's creation date formatted as a UNIX timestamp.
          
          For more information, see
          \<https://reproducible-builds.org/specs/source-date-epoch/>.
          
          [env: SOURCE_DATE_EPOCH=]],

  [-j, --jobs `<JOBS>`], [
          Number of parallel jobs spawned during compilation. Defaults to number
          of CPUs. Setting it to 1 disables parallelism],

      [--features `<FEATURES>`], [
          Enables in-development features that may be changed or removed at any
          time
          
          [env: TYPST_FEATURES=]
          [possible values: html, bundle, a11y-extras]],

      [--diagnostic-format `<DIAGNOSTIC_FORMAT>`], [
          The format to emit diagnostics in
          
          [default: human]
          [possible values: human, short]],
))


== command fonts <fonts>

Lists all discovered fonts in system and custom font paths

Usage: typst.exe fonts [OPTIONS]


#cli-table(([Options],[Notes]),(
      [--font-path `<DIR>`], [
          Adds additional directories that are recursively searched for fonts.
          
          If multiple paths are specified, they are separated by the system's
          path separator (`:` on Unix-like systems and `;` on Windows).
          
          [env: TYPST_FONT_PATHS=]],

      [--ignore-system-fonts], [
          Ensures system fonts won't be searched, unless explicitly included via
          `--font-path`
          
          [env: TYPST_IGNORE_SYSTEM_FONTS=]],

      [--ignore-embedded-fonts], [
          Ensures fonts embedded into Typst won't be considered
          
          [env: TYPST_IGNORE_EMBEDDED_FONTS=]],

      [--variants], [
          Also lists style variants of each font family],
))


== command query <query>

Processes an input file to extract provided metadata (deprecated, use `eval` instead)

Usage: typst.exe query [OPTIONS] `<INPUT>` `<SELECTOR>`

#cli-table(([Arguments],[Notes]),(
  [`<INPUT>`],    [Path to input Typst file. Use `-` to read input from stdin],
  [`<SELECTOR>`], [Defines which elements to retrieve],
))


#cli-table(([Options],[Notes]),(
      [--field `<FIELD>`], [Extracts just one field from all retrieved elements],

      [--one], [Expects and retrieves exactly one element],

      [--format `<FORMAT>`], [The format to serialize in
          
          [default: json]
          [possible values: json, yaml]],

      [--pretty], [Whether to pretty-print the serialized output.
          
          Only applies to JSON format.],

      [--target `<TARGET>`], [The target to compile for
          
          [default: paged]

          Possible values:
          - paged:  PDF and image formats
          - html:   HTML
          - bundle: Bundle],

      [--root `<DIR>`], [
          Configures the project root (for absolute paths)
          
          [env: TYPST_ROOT=]],

      [--input `<key=value>`], [
          Add a string key-value pair visible through `sys.inputs`],

      [--font-path `<DIR>`], [
          Adds additional directories that are recursively searched for fonts.
          
          If multiple paths are specified, they are separated by the system's
          path separator (`:` on Unix-like systems and `;` on Windows).
          
          [env: TYPST_FONT_PATHS=]],

      [--ignore-system-fonts], [
          Ensures system fonts won't be searched, unless explicitly included via
          `--font-path`
          
          [env: TYPST_IGNORE_SYSTEM_FONTS=]],

      [--ignore-embedded-fonts], [
          Ensures fonts embedded into Typst won't be considered
          
          [env: TYPST_IGNORE_EMBEDDED_FONTS=]],

      [--package-path `<DIR>`], [
          Custom path to local packages, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_PATH=]],

      [--package-cache-path `<DIR>`], [
          Custom path to package cache, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_CACHE_PATH=]],

      [--creation-timestamp `<UNIX_TIMESTAMP>`], [
          The document's creation date formatted as a UNIX timestamp.
          
          For more information, see
          \<https://reproducible-builds.org/specs/source-date-epoch/>.
          
          [env: SOURCE_DATE_EPOCH=]],

  [-j, --jobs `<JOBS>`], [
          Number of parallel jobs spawned during compilation. Defaults to number
          of CPUs. Setting it to 1 disables parallelism],

      [--features `<FEATURES>`], [
          Enables in-development features that may be changed or removed at any
          time
          
          [env: TYPST_FEATURES=]
          [possible values: html, bundle, a11y-extras]],

      [--diagnostic-format `<DIAGNOSTIC_FORMAT>`], [
          The format to emit diagnostics in
          
          [default: human]
          [possible values: human, short]],
))


== command update <update>

Self update the Typst CLI

Usage: typst.exe update [OPTIONS] [VERSION]


#cli-table(([Arguments],[Notes]),(
  [[VERSION]],  [Which version to update to (defaults to latest)]
))


#cli-table(([Options],[Notes]),(
      [--force], [Forces a downgrade to an older version (required for downgrading)],
      [--revert],[Reverts to the version from before the last update
                            (only possible if `typst update` has previously ran)],
      [--backup-path `<FILE>`], [Custom path to the backup file created on update and
                            used by `--revert`, defaults to system-dependent
                            location [env: TYPST_UPDATE_BACKUP_PATH=]],
))

== command watch <watch>

Watches an input file and recompiles on changes

Usage: typst.exe watch [OPTIONS] `<INPUT>` [OUTPUT]

#cli-table(([Arguments],[Notes]),(
  [`<INPUT>`], [Path to input Typst file. Use `-` to read input from stdin],
  [[OUTPUT]],  [Path to output file (PDF, PNG, SVG, or HTML). Use `-` to write output to stdout.],
))
          
For output formats emitting one file per page (PNG & SVG), a page number template must be present if the source document renders to multiple pages. Use `{p}` for page numbers, `{0p}` for zero padded page numbers and `{t}` for page count. For example, `page-{0p}-of-{t}.png` creates `page-01-of-10.png`, `page-02-of-10.png`, and so on.


#cli-table(([Options],[Notes]),(
  [-f, --format `<FORMAT>`], [
          The format of the output file, inferred from the extension by default
          
          [possible values: pdf, png, svg, html, bundle]],

      [--root `<DIR>`], [
          Configures the project root (for absolute paths)
          
          [env: TYPST_ROOT=]],

      [--input `<key=value>`], [
          Add a string key-value pair visible through `sys.inputs`],

      [--font-path `<DIR>`], [
          Adds additional directories that are recursively searched for fonts.
          
          If multiple paths are specified, they are separated by the system's
          path separator (`:` on Unix-like systems and `;` on Windows).
          
          [env: TYPST_FONT_PATHS=]],

      [--ignore-system-fonts], [
          Ensures system fonts won't be searched, unless explicitly included via
          `--font-path`
          
          [env: TYPST_IGNORE_SYSTEM_FONTS=]],

      [--ignore-embedded-fonts], [
          Ensures fonts embedded into Typst won't be considered
          
          [env: TYPST_IGNORE_EMBEDDED_FONTS=]],

      [--package-path `<DIR>`], [
          Custom path to local packages, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_PATH=]],

      [--package-cache-path `<DIR>`], [
          Custom path to package cache, defaults to system-dependent location
          
          [env: TYPST_PACKAGE_CACHE_PATH=]],

      [--creation-timestamp `<UNIX_TIMESTAMP>`], [
          The document's creation date formatted as a UNIX timestamp.
          
          For more information, see
          \<https://reproducible-builds.org/specs/source-date-epoch/>.
          
          [env: SOURCE_DATE_EPOCH=]],

      [--pretty], [
          Whether to pretty-print produced output.
          
          This formats the output in a more human-readable, but less
          space-efficient way. Affects HTML, SVG, and PDF export, but not PNG
          export.],

      [--pages `<PAGES>`], [
          Which pages to export. When unspecified, all pages are exported.
          
          Pages to export are separated by commas, and can be either simple page
          numbers (e.g. '2,5' to export only pages 2 and 5) or page ranges (e.g.
          '2,3-6,8-' to export page 2, pages 3 to 6 (inclusive), page 8 and any
          pages after it).
          
          Page numbers are one-indexed and correspond to physical page numbers
          in the document (therefore not being affected by the document's page
          counter).],

      [--pdf-standard `<PDF_STANDARD>`], [
          One (or multiple comma-separated) PDF standards that Typst will
          enforce conformance with

          Possible values: #pdfversions ],

      [--no-pdf-tags], [
          By default, even when not producing a `PDF/UA-1` document, a tagged
          PDF document is written to provide a baseline of accessibility. In
          some circumstances (for example when trying to reduce the size of a
          document) it can be desirable to disable tagged PDF],

      [--ppi `<PPI>`], [
          The PPI (pixels per inch) to use for PNG export
          
          [default: 144]],

      [--deps `<PATH>`], [
          File path to which a list of current compilation's dependencies will
          be written. Use `-` to write to stdout],

      [--deps-format `<DEPS_FORMAT>`], [
          File format to use for dependencies
          
          [default: json]

          Possible values:
          - json: Encodes as JSON, failing for non-Unicode paths
          - zero: Separates paths with NULL bytes and can express all paths
          - make: Emits in Make format, omitting inexpressible paths],

  [-j, --jobs `<JOBS>`], [
          Number of parallel jobs spawned during compilation. Defaults to number
          of CPUs. Setting it to 1 disables parallelism],

      [--features `<FEATURES>`], [
          Enables in-development features that may be changed or removed at any time
          
          [env: TYPST_FEATURES=]
          [possible values: html, bundle, a11y-extras]],

      [--diagnostic-format `<DIAGNOSTIC_FORMAT>`], [
          The format to emit diagnostics in
          
          [default: human]
          [possible values: human, short]],

      [--open [`<VIEWER>`]], [
          Opens the output file with the default viewer or a specific program
          after compilation. Ignored if output is stdout],

      [--timings `<OUTPUT_JSON>`], [
          Produces performance timings of the compilation process.
          (experimental)
          
          The resulting JSON file can be loaded into a tracing tool such as
          https://ui.perfetto.dev. It does not contain any sensitive information
          apart from file names and line numbers.],

      [--no-serve], [
          Disables the built-in HTTP server for HTML export],

      [--no-reload], [
          Disables the injected live reload script for HTML export. The HTML
          that is written to disk isn't affected either way],

      [--port `<PORT>`], [
          The port where HTML is served.
          
          Defaults to the first free port in the range 3000-3005.],
))


= Typest Libraries TOC


== Foundations
<datatype_definitions>

Foundational types and functions.

Here, you'll find documentation for basic data types like #link("https://typst.app/docs/reference/foundations/int/")[integers] and #link("https://typst.app/docs/reference/foundations/str/")[strings] as well as details about core computational functions.

- #link("https://typst.app/docs/reference/foundations/type/")[`type`] -- Describes a kind of value.
- #link("https://typst.app/docs/reference/foundations/assert/")[`assert`] -- Ensures that a condition is fulfilled.
- #link("https://typst.app/docs/reference/foundations/calc/")[`calc`] -- Module for calculations and processing of numeric values.
- #link("https://typst.app/docs/reference/foundations/eval/")[`eval`] -- Evaluates a string as Typst code.
- #link("https://typst.app/docs/reference/foundations/label/")[`label`] -- A label for an element.
- #link("https://typst.app/docs/reference/foundations/panic/")[`panic`] -- Fails with an error.
- #link("https://typst.app/docs/reference/foundations/repr/")[`repr`] -- Returns the string representation of a value.
- #link("https://typst.app/docs/reference/foundations/target/")[`target`] -- Returns the current export target.
- #link("https://typst.app/docs/reference/foundations/selector/")[`selector`] -- A filter for selecting elements within the document.
- #link("https://typst.app/docs/reference/foundations/module/")[`module`] -- A collection of variables and functions that are commonly related to a single theme.
- #link("https://typst.app/docs/reference/foundations/plugin/")[`plugin`] -- Loads a WebAssembly module.
- #link("https://typst.app/docs/reference/foundations/std/")[`std`] -- A module that contains all globally accessible items.
- #link("https://typst.app/docs/reference/foundations/symbol/")[`symbol`] -- A Unicode symbol.
- #link("https://typst.app/docs/reference/foundations/sys/")[`sys`] -- Module for system interactions.

Data Types:

- #dt_arguments -- Captured arguments to a function.
- #dt_array -- A sequence of values.
- #dt_auto -- A value that indicates a smart default.
- #dt_bool -- A type with two states.
- #dt_bytes -- A sequence of bytes.
- #dt_content -- A piece of document content.
- #dt_datetime -- Represents a date, a time, or a combination of both.
- #dt_decimal -- A fixed-point decimal number type.
- #dt_dictionary -- A map from string keys to values.
- #dt_duration -- Represents a positive or negative span of time.
- #dt_float -- A floating-point number.
- #dt_function -- A mapping from argument values to a return value.
- #dt_int -- An integer: a positive whole number, a negative whole number, or zero.
- #dt_none -- A value that indicates the absence of any other value.
- #dt_path -- A file system path.
- #dt_regex -- A regular expression.
- #dt_str -- A sequence of Unicode codepoints.
- #dt_version -- A version with an arbitrary number of components.


== Model (Document structuring)
<model_definitions>

Here, you can find functions to structure your document and interact with that structure. This includes section headings, figures, bibliography management, cross-referencing and more.

- #link("https://typst.app/docs/reference/model/asset/")[`asset`] -- Adds a custom file to a bundle.
- #link("https://typst.app/docs/reference/model/bibliography/")[`bibliography`] -- A bibliography / reference listing.
- #link("https://typst.app/docs/reference/model/list/")[`list`] -- A bullet list.
- #link("https://typst.app/docs/reference/model/cite/")[`cite`] -- Cite a work from the bibliography.
- #link("https://typst.app/docs/reference/model/divider/")[`divider`] -- A thematic break that separates sections of content.
- #link("https://typst.app/docs/reference/model/document/")[`document`] -- Manages metadata and is used to add a document file to a bundle.
- #link("https://typst.app/docs/reference/model/emph/")[`emph`] -- Emphasizes content by toggling italics.
- #link("https://typst.app/docs/reference/model/figure/")[`figure`] -- A figure with an optional caption.
- #link("https://typst.app/docs/reference/model/footnote/")[`footnote`] -- A footnote.
- #link("https://typst.app/docs/reference/model/heading/")[`heading`] -- A section heading.
- #link("https://typst.app/docs/reference/model/link/")[`link`] -- Links to a URL or a location in the document.
- #link("https://typst.app/docs/reference/model/enum/")[`enum`] -- A numbered list.
- #link("https://typst.app/docs/reference/model/numbering/")[`numbering`] -- Applies a numbering to a sequence of numbers.
- #link("https://typst.app/docs/reference/model/outline/")[`outline`] -- A table of contents, figures, or other elements.
- #link("https://typst.app/docs/reference/model/par/")[`par`] -- A logical subdivison of textual content.
- #link("https://typst.app/docs/reference/model/parbreak/")[`parbreak`] -- A paragraph break.
- #link("https://typst.app/docs/reference/model/quote/")[`quote`] -- Displays a quote alongside an optional attribution.
- #link("https://typst.app/docs/reference/model/ref/")[`ref`] -- A reference to a label or bibliography.
- #link("https://typst.app/docs/reference/model/strong/")[`strong`] -- Strongly emphasizes content by increasing the font weight.
- #link("https://typst.app/docs/reference/model/table/")[`table`] -- A table of items.
- #link("https://typst.app/docs/reference/model/terms/")[`terms`] -- A list of terms and their descriptions.
- #link("https://typst.app/docs/reference/model/title/")[`title`] -- A document title.

== Text styling
<text_definitions>

Text styling. The \#text function is of particular interest.

- #link("https://typst.app/docs/reference/text/highlight/")[`highlight`] -- Highlights text with a background color.
- #link("https://typst.app/docs/reference/text/linebreak/")[`linebreak`] -- Inserts a line break.
- #link("https://typst.app/docs/reference/text/lorem/")[`lorem`] -- Creates blind text.
- #link("https://typst.app/docs/reference/text/lower/")[`lower`] -- Converts a string or content to lowercase.
- #link("https://typst.app/docs/reference/text/overline/")[`overline`] -- Adds a line over text.
- #link("https://typst.app/docs/reference/text/raw/")[`raw`] -- Raw text with optional syntax highlighting.
- #link("https://typst.app/docs/reference/text/smallcaps/")[`smallcaps`] -- Displays text in small capitals.
- #link("https://typst.app/docs/reference/text/smartquote/")[`smartquote`] -- A language-aware quote that reacts to its context.
- #link("https://typst.app/docs/reference/text/strike/")[`strike`] -- Strikes through text.
- #link("https://typst.app/docs/reference/text/sub/")[`sub`] -- Renders text in subscript.
- #link("https://typst.app/docs/reference/text/super/")[`super`] -- Renders text in superscript.
- #link("https://typst.app/docs/reference/text/text/")[`text`] -- Customizes the look and layout of text in a variety of ways.
- #link("https://typst.app/docs/reference/text/underline/")[`underline`] -- Underlines text.
- #link("https://typst.app/docs/reference/text/upper/")[`upper`] -- Converts a string or content to uppercase.

== Math formulas
<math_definitions>

Typst has special #link("https://typst.app/docs/reference/syntax/#math")[syntax] and library functions to typeset mathematical formulas. Math formulas can be displayed inline with text or as separate blocks. They will be typeset into their own block if they start and end with at least one space (e.g. `$ x^2 $`).

=== Variables
<math_variables>
In math, single letters are always displayed as is. Multiple letters, however, are interpreted as variables and functions. To display multiple letters verbatim, you can place them into quotes and to access single letter variables, you can use the #link("https://typst.app/docs/reference/scripting/#expressions")[hash syntax].

#example(```typ
$ A = pi r^2 $
$ "area" = pi dot "radius"^2 $
$ cal(A) :=
    { x in RR | x "is natural" } $
#let x = 5
$ #x < 17 $
```, fontsize: (10pt, 9pt), size: (60%, 30%))


=== Symbols
<math_symbols>

Math mode makes a wide selection of #link("https://typst.app/docs/reference/symbols/sym/")[symbols] like `pi`, `dot`, or `RR` available. Many mathematical symbols are available in different variants. You can select between different variants by applying #link("https://typst.app/docs/reference/foundations/symbol/")[modifiers] to the symbol. Typst further recognizes a number of shorthand sequences like `=>` that approximate a symbol. When such a shorthand exists, the symbol's documentation lists it.

#example(```typ
$ x < y => x gt.eq.not y $
```, fontsize: (10pt, 9pt), size: (60%, 30%))


=== Line Breaks
<math_line-breaks>

Formulas can also contain line breaks -- a \\ at the end of line. Each line can contain one or multiple _alignment points_ (`&`) which are then aligned.

#example(`
$ sum_(k=0)^n k
    &= 1 + ... + n \
    &= (n(n+1)) / 2 $
`, fontsize: (10pt, 9pt), size: (60%, 30%))


=== Function calls
<math_function-calls>

Math mode supports special function calls without the hash prefix. In these "math calls", the argument list works a little differently than in code:

- Within them, Typst is still in "math mode". Thus, you can write math directly into them, but need to use hash syntax to pass code expressions (except for strings, which are available in the math syntax).
- They support positional and named arguments, as well as argument spreading, but don't support trailing content blocks.
- They provide additional syntax for 2-dimensional argument lists. The semicolon (`;`) merges preceding arguments separated by commas into an array argument.

#example(```typ
$ frac(a^2, 2) $

$ vec(1, 2, delim: "[") $

$ mat(1, 2; 3, 4) $

$ mat(..#range(1, 5).chunks(2)) $

$ lim_x =
    op("lim", limits: #true)_x $
```, fontsize: (10pt, 8pt), size: (60%, 30%))

To write a verbatim comma or semicolon in a math call, escape it with a backslash. The colon on the other hand is only recognized in a special way if directly preceded by an identifier, so to display it verbatim in those cases, you can just insert a space before it.

Functions calls preceded by a hash are normal code function calls and not affected by these rules.

=== Alignment
<math_alignment>

When equations include multiple _alignment points_ (`&`), this creates blocks of alternatingly right- and left-aligned columns. In the example below, the expression `(3x + y) / 7` is right-aligned and `= 9` is left-aligned. The word "given" is also left-aligned because `&&` creates two alignment points in a row, alternating the alignment twice. `& &` and `&&` behave exactly the same way. Meanwhile, "multiply by 7" is right-aligned because just one `&` precedes it. Each alignment point simply alternates between right-aligned/left-aligned.

#example(```typ
$ (3x + y) / 7 &= 9 & "given" \
  3x + y &= 63 & "multiply by 7" \
  3x &= 63 - y & "subtract y" \
  x  &= 21 - y/3 & "divide by 3" $
```, fontsize: (10pt, 9pt), size: (60%, 30%))


=== Math fonts
<math_fonts>

You can set the math font by with a #link("https://typst.app/docs/reference/styling/#show-rules")[show-set rule] as demonstrated below. Note that only special OpenType math fonts are suitable for typesetting maths.

#set math.equation(numbering: "(a)")

#example(`
#show math.equation: set text(font: "Pennstander Math")
$ sum_(i in NN) 1 + i $
`, fontsize: (10pt, 9pt), size: (60%, 30%))


=== Math module
<math_module>

All math functions are part of the `math` #link("https://typst.app/docs/reference/scripting/#modules")[module], which is available by default in equations. Outside of equations, they can be accessed with the `math.` prefix.

=== Accessibility
<math_accessibility>

To make math accessible, you must provide alternative descriptions of equations in natural language using the #link("https://typst.app/docs/reference/math/equation/#parameters-alt")[`alt` parameter of `math.equation`]. For more information, see the #link("https://typst.app/docs/guides/accessibility/#textual-representations")[Textual Representations section of the Accessibility Guide].

In the future, Typst will automatically make equations without alternative descriptions accessible in HTML and PDF 2.0 export.

- #link("https://typst.app/docs/reference/math/accent/")[`accent`] -- Attaches an accent to a base.
- #link("https://typst.app/docs/reference/math/attach/")[attach] -- Subscript, superscripts, and limits.
- #link("https://typst.app/docs/reference/math/binom/")[`binom`] -- A binomial expression.
- #link("https://typst.app/docs/reference/math/cancel/")[`cancel`] -- Displays a diagonal line over a part of an equation.
- #link("https://typst.app/docs/reference/math/cases/")[`cases`] -- A case distinction.
- #link("https://typst.app/docs/reference/math/class/")[`class`] -- Forced use of a certain math class.
- #link("https://typst.app/docs/reference/math/equation/")[`equation`] -- A mathematical equation.
- #link("https://typst.app/docs/reference/math/frac/")[`frac`] -- A mathematical fraction.
- #link("https://typst.app/docs/reference/math/lr/")[lr] -- Delimiter matching.
- #link("https://typst.app/docs/reference/math/mat/")[`mat`] -- A matrix.
- #link("https://typst.app/docs/reference/math/primes/")[`primes`] -- Grouped primes.
- #link("https://typst.app/docs/reference/math/roots/")[roots] -- Square and non-square roots.
- #link("https://typst.app/docs/reference/math/sizes/")[sizes] -- Forced size styles for expressions within formulas.
- #link("https://typst.app/docs/reference/math/stretch/")[`stretch`] -- Stretches a glyph.
- #link("https://typst.app/docs/reference/math/styles/")[styles] -- Alternate letterforms within formulas.
- #link("https://typst.app/docs/reference/math/op/")[`op`] -- A text operator in an equation.
- #link("https://typst.app/docs/reference/math/underover/")[underover] -- Delimiters above or below parts of an equation.
- #link("https://typst.app/docs/reference/math/variants/")[variants] -- Alternate typefaces within formulas.
- #link("https://typst.app/docs/reference/math/vec/")[`vec`] -- A column vector.

#example(```
  $grave(a) = accent(a, `)$ 
  $arrow(a) = accent(a, arrow)$ 
  $tilde(a) = accent(a, \u{0303})$

  $ attach(
    Pi, t: alpha, b: beta,
    tl: 1, tr: 2+3, bl: 4+5, br: 6,
  ) $

  $ binom(n, k) $
  $ binom(n, k_1, k_2, k_3, ..., k_m) $

  $ (a dot b dot cancel(x)) / cancel(x) $

  $ f(x, y) := cases(
    1 "if" (x dot y)/2 <= 0,
    2 "if" x "is even",
    3 "if" x in NN,
    4 "else",
  ) $
```, fontsize: (10pt, 10pt), size: (60%, 30%))

#example(```
  #let loves = math.class(
    "relation", sym.suit.heart,
  )
  $x loves y and y loves 5$

  Let $a$, $b$, and $c$ be the side
  lengths of a right-angled triangle.
  Then, we know that:

  $ a^2 + b^2 = c^2 $

  Prove by induction:

  $ sum_(k=1)^n k = (n(n+1)) / 2 $

  $ 1/2 < (x+1)/2 $

  $ ((x+1)) / 2 = frac(a, b) $

  $ [a, b/2] $

  $ lr(]sum_(x=1)^n], size: #50%) x $

  $ abs((x + y) / 2) $

  $ \{ (x / y) \} $

  #set math.lr(size: 1em)

  $ { (a / b), a, b in (0; 1/2] } $
```, fontsize: (10pt, 9pt), size: (50%, 45%), alignment: top+right)


#example(`
$ mat(
  1, 2, ..., 10;
  2, 2, ..., 10;
  dots.v,dots.v, dots.down, dots.v;
  10, 10, ..., 10;
) $

$ a'''_b = a^'''_b $

$ sqrt(3 - 2 sqrt(2)) = sqrt(2) - 1 $

$ sum_i x_i/2 = display(sum_i x_i/2)
  = inline(sum_i x_i/2)
  = script(sum_i x_i/2)
  = sscript(sum_i x_i/2) $

$ f : X stretch(->>, size: #150%)_"surjective" Y $
$ x stretch(harpoons.ltrb, size: #3em) y
    stretch(\[, size: #150%) z $

$ bold(A) := B^+， quad  upright(A) != A $

$ tan x = (sin x)/(cos x) $
$ op("custom", limits: #true)_(n->oo) n $

$ overparen(0+1+ dots.c+n,n+1 "nums") 
  underparen(0+1+ dots.c+n,n+1 "nums") $
$ overbracket(0+1+ dots.c+n,n+1 "nums") 
  underbracket(0+1+ dots.c+n,n+1 "nums") $
$ undershell(0+1+ dots.c+n,n+1 "nums") 
  overshell(0+1+ dots.c+n,n+1 "nums") $
$ underbrace(0+1+ dots.c+n,n+1 "nums") 
  overbrace(0+1+ dots.c+n,n+1 "nums") $

$ vec(a,b,c) dot vec(1,2,3) = a + 2b + 3c $

$bb(b), quad bb(N) = NN, quad f: NN -> RR, quad 
  frak(P), quad  sans(A B C), quad mono(x + y) $

#let scr(it) = text(
  stylistic-set: 1,
  $cal(it)$,
)
We establish $cal(P) != scr(P)$.
`, fontsize: (9pt, 8pt), size: (60%, 35%))


== Symbols
<symbols_definitions>

The #link("https://typst.app/docs/reference/symbols/sym/")[General Symbols] and #link("https://typst.app/docs/reference/symbols/emoji/")[Emoji] modules give names to symbols and emoji to make them easy to insert with a normal keyboard. Alternatively, you can also always directly enter Unicode symbols into your text and formulas. In addition to the symbols listed below, math mode defines `dif` and `Dif`. These are not normal symbol values because they also affect spacing and font style.

You can define custom symbols with the constructor function of the #link("https://typst.app/docs/reference/foundations/symbol/")[`symbol`] type.

=== Shorthands
<shorthands>
Shorthands are concise sequences of characters that evoke specific glyphs. Shorthands and other ways to produce symbols can be used interchangeably. You can use different sets of shorthands in math and markup mode. Some shorthands, like `~` for a non-breaking space produce non-printing symbols, which are indicated with gray placeholder text.

You can deactivate a shorthand's interpretation by escaping any of its characters. If you escape a single character in a shorthand, the remaining unescaped characters may form a different shorthand.

=== Within Markup Mode
<within-markup-mode>

#block(width: 100%, grid(
  align: center, columns: 6,
  fill: (rgb("#f2f7f020"), rgb("#f2f7f060")),
  inset: (x: 1.825em, y: 1em),
  ..(
    [ #raw(lang:"math", "...") #lb  …    ],
    [ #raw(lang:"math", "~")   #lb  nbsp ],
    [ #raw(lang:"math", "-")   #lb  −    ],
    [ #raw(lang:"math", "--")  #lb  --   ],
    [ #raw(lang:"math", "---") #lb  ---  ],
    [ #raw(lang:"math", "-?")  #lb  shy  ],
  )
))

+ nbsp = non-breaking space
+ shy = Soft Hyphen，Unicode U+00AD。

=== Within Math Mode
<within-math-mode>

#block(width: 100%, grid(
  align: center, columns: 10,
  fill: (rgb("#f2f7f020"), rgb("#f2f7f060")),
  inset: (x: 0.825em, y: 1em),
  ..(
    [ #raw(lang:"math", "...")  #lb ​… ],
    [ #raw(lang:"math", "-")    #lb ​− ],
    [ #raw(lang:"math", "*")    #lb ​∗ ],
    [ #raw(lang:"math", "~")    #lb ​∼ ],
    [ #raw(lang:"math", "!=")   #lb ​≠ ],
    [ #raw(lang:"math", ":=")   #lb ​≔ ],
    [ #raw(lang:"math", "::=")  #lb ​⩴ ],
    [ #raw(lang:"math", "=:")   #lb ​≕ ],
    [ #raw(lang:"math", "<<")   #lb ​≪ ],
    [ #raw(lang:"math", "<<<")  #lb ​⋘ ],
    [ #raw(lang:"math", ">>")   #lb ​≫ ],
    [ #raw(lang:"math", ">>>")  #lb ​⋙ ],
    [ #raw(lang:"math", "<=")   #lb ​≤ ],
    [ #raw(lang:"math", ">=")   #lb ​≥ ],
    [ #raw(lang:"math", "->")   #lb ​→ ],
    [ #raw(lang:"math", "-->")  #lb ​⟶ ],
    [ #raw(lang:"math", "|->")  #lb ​↦ ],
    [ #raw(lang:"math", ">->")  #lb ​↣ ],
    [ #raw(lang:"math", "->>")  #lb ​↠ ],
    [ #raw(lang:"math", "<-")   #lb ​← ],
    [ #raw(lang:"math", "<--")  #lb ​⟵ ],
    [ #raw(lang:"math", "<-<")  #lb ​↢ ],
    [ #raw(lang:"math", "<<-")  #lb ​↞ ],
    [ #raw(lang:"math", "<->")  #lb ​↔ ],
    [ #raw(lang:"math", "<-->") #lb ​⟷ ],
    [ #raw(lang:"math", "~>")   #lb ​⇝ ],
    [ #raw(lang:"math", "~~>")  #lb ​⟿ ],
    [ #raw(lang:"math", "<~")   #lb ​⇜ ],
    [ #raw(lang:"math", "<~~")  #lb ​⬳ ],
    [ #raw(lang:"math", "=>")   #lb ​⇒ ],
    [ #raw(lang:"math", "|=>")  #lb ​⤇ ],
    [ #raw(lang:"math", "==>")  #lb ​⟹ ],
    [ #raw(lang:"math", "<==")  #lb ​⟸ ],
    [ #raw(lang:"math", "<=>")  #lb ​⇔ ],
    [ #raw(lang:"math", "<==>") #lb ​⟺ ],
    [ #raw(lang:"math", "[|")   #lb ​⟦ ],
    [ #raw(lang:"math", "|]")   #lb ​⟧ ],
    [ #raw(lang:"math", "||")   #lb ​‖ ],
  )
))

/* 
=== General Symbols
<general-symbols>

Named general symbols.

For example, `#``sym``.``arrow` produces the → symbol. Within #link("https://typst.app/docs/reference/math/")[math], these symbols can be used without the `#``sym``.` prefix.

The `d` in an integral's `dx` can be written as `$``dif`` x``$`. Outside math formulas, `dif` can be accessed as `math.dif`.

#let sm(body) = text(size: 7pt, body)

#text(font: "Consolas", grid(
  align: left, columns: (36pt,1fr,36pt,1fr,36pt,1fr,),
  fill: (rgb("#f2f7f020"), rgb("#f2f7f060")),
  inset: (x: 0.025em, y: 0.25em),
  ..(
    [​𝔸], [#sm(`AA`)],
    [​𝔹], [#sm(`BB`)],
    [​ℂ], [#sm(`CC`)],
    [​𝔻], [#sm(`DD`)],
    [​𝔼], [#sm(`EE`)],
    [​𝔽], [#sm(`FF`)],
    [​𝔾], [#sm(`GG`)],
    [​ℍ], [#sm(`HH`)],
    [​𝕀], [#sm(`II`)],
    [​𝕁], [#sm(`JJ`)],
    [​𝕂], [#sm(`KK`)],
    [​𝕃], [#sm(`LL`)],
    [​𝕄], [#sm(`MM`)],
    [​ℕ], [#sm(`NN`)],
    [​𝕆], [#sm(`OO`)],
    [​ℙ], [#sm(`PP`)],
    [​ℚ], [#sm(`QQ`)],
    [​ℝ], [#sm(`RR`)],
    [​𝕊], [#sm(`SS`)],
    [​𝕋], [#sm(`TT`)],
    [​𝕌], [#sm(`UU`)],
    [​𝕍], [#sm(`VV`)],
    [​𝕎], [#sm(`WW`)],
    [​𝕏], [#sm(`XX`)],
    [​𝕐], [#sm(`YY`)],
    [​ℤ], [#sm(`ZZ`)],
    [​Α], [#sm(`Alpha`)],
    [​Β], [#sm(`Beta`)],
    [​Χ], [#sm(`Chi`)],
    [​Δ], [#sm(`Delta`)],
    [​Ϝ], [#sm(`Digamma`)],
    [​Ε], [#sm(`Epsilon`)],
    [​Η], [#sm(`Eta`)],
    [​Γ], [#sm(`Gamma`)],
    [​ℑ], [#sm(`Im`)],
    [​Ι], [#sm(`Iota`)],
    [​Κ], [#sm(`Kappa`)],
    [​Λ], [#sm(`Lambda`)],
    [​Μ], [#sm(`Mu`)],
    [​Ν], [#sm(`Nu`)],
    [​Ω], [#sm(`Omega`)],
    [​℧], [#sm(`Omega.inv`)],
    [​Ο], [#sm(`Omicron`)],
    [​Φ], [#sm(`Phi`)],
    [​Π], [#sm(`Pi`)],
    [​Ψ], [#sm(`Psi`)],
    [​ℜ], [#sm(`Re`)],
    [​Ρ], [#sm(`Rho`)],
    [​Ш], [#sm(`Sha`)],
    [​Σ], [#sm(`Sigma`)],
    [​Τ], [#sm(`Tau`)],
    [​Θ], [#sm(`Theta`)],
    [​ϴ], [#sm(`Theta.alt`)],
    [​Υ], [#sm(`Upsilon`)],
    [​Ξ], [#sm(`Xi`)],
    [​Ζ], [#sm(`Zeta`)],
    [​´], [#sm(`acute`)],
    [​˝], [#sm(`acute.double`)],
    [​؋], [#sm(`afghani`)],
    [​א], [#sm(`aleph`)],
    [​α], [#sm(`alpha`)],
    [​&], [#sm(`amp`)],
    [​⅋], [#sm(`amp.inv`)],
    [​∧], [#sm(`and`)],
    [​⋀], [#sm(`and.big`)],
    [​⋏], [#sm(`and.curly`)],
    [​⟑], [#sm(`and.dot`)],
    [​⩓], [#sm(`and.double`)],
    [​∠], [#sm(`angle`)],
    [​⦟], [#sm(`angle.acute`)],
    [​∡], [#sm(`angle.arc`)],
    [​⦛], [#sm(`angle.arc.rev`)],
    [​⍼], [#sm(`angle.azimuth`)],
    [​⦦], [#sm(`angle.obtuse`)],
    [​⦣], [#sm(`angle.rev`)],
    [​∟], [#sm(`angle.right`)],
    [​⯾], [#sm(`angle.right.rev`)],
    [​⊾], [#sm(`angle.right.arc`)],
    [​⦝], [#sm(`angle.right.dot`)],
    [​⦜], [#sm(`angle.right.square`)],
    [​⦞], [#sm(`angle.s`)],
    [​⟀], [#sm(`angle.spatial`)],
    [​∢], [#sm(`angle.spheric`)],
    [​⦠], [#sm(`angle.spheric.rev`)],
    [​⦡], [#sm(`angle.spheric.t`)],
    [​Å], [#sm(`angstrom`)],
    [​⍼], [#sm(`angzarr`)],
    [​≈], [#sm(`approx`)],
    [​≊], [#sm(`approx.eq`)],
    [​≉], [#sm(`approx.not`)],
    [​⩯], [#sm(`approx.hat`)],
    [​→], [#sm(`arrow.r`)],
    [​⟼], [#sm(`arrow.r.long.bar`)],
    [​↦], [#sm(`arrow.r.bar`)],
    [​⤷], [#sm(`arrow.r.curve`)],
    [​⮎], [#sm(`arrow.r.turn`)],
    [​⇢], [#sm(`arrow.r.dashed`)],
    [​⤑], [#sm(`arrow.r.dotted`)],
    [​⇒], [#sm(`arrow.r.double`)],
    [​⤇], [#sm(`arrow.r.double.bar`)],
    [​⟹], [#sm(`arrow.r.double.long`)],
    [​⟾], [#sm(`arrow.r.double.long.bar`)],
    [​⇏], [#sm(`arrow.r.double.not`)],
    [​⤃], [#sm(`arrow.r.double.struck`)],
    [​➡︎], [#sm(`arrow.r.filled`)],
    [​↪︎], [#sm(`arrow.r.hook`)],
    [​⟶], [#sm(`arrow.r.long`)],
    [​⟿], [#sm(`arrow.r.long.squiggly`)],
    [​↬], [#sm(`arrow.r.loop`)],
    [​↛], [#sm(`arrow.r.not`)],
    [​⭆], [#sm(`arrow.r.quad`)],
    [​⇝], [#sm(`arrow.r.squiggly`)],
    [​⇥], [#sm(`arrow.r.stop`)],
    [​⇨], [#sm(`arrow.r.stroked`)],
    [​⇸], [#sm(`arrow.r.struck`)],
    [​⇻], [#sm(`arrow.r.dstruck`)],
    [​↣], [#sm(`arrow.r.tail`)],
    [​⤔], [#sm(`arrow.r.tail.struck`)],
    [​⤕], [#sm(`arrow.r.tail.dstruck`)],
    [​⥲], [#sm(`arrow.r.tilde`)],
    [​⇛], [#sm(`arrow.r.triple`)],
    [​↠], [#sm(`arrow.r.twohead`)],
    [​⤅], [#sm(`arrow.r.twohead.bar`)],
    [​⤀], [#sm(`arrow.r.twohead.struck`)],
    [​⤁], [#sm(`arrow.r.twohead.dstruck`)],
    [​⤖], [#sm(`arrow.r.twohead.tail`)],
    [​⤗], [#sm(`arrow.r.twohead.tail.struck`)],
    [​⤘], [#sm(`arrow.r.twohead.tail.dstruck`)],
    [​⇾], [#sm(`arrow.r.open`)],
    [​↝], [#sm(`arrow.r.wave`)],
    [​←], [#sm(`arrow.l`)],
    [​↤], [#sm(`arrow.l.bar`)],
    [​⤶], [#sm(`arrow.l.curve`)],
    [​⮌], [#sm(`arrow.l.turn`)],
    [​⇠], [#sm(`arrow.l.dashed`)],
    [​⬸], [#sm(`arrow.l.dotted`)],
    [​⇐], [#sm(`arrow.l.double`)],
    [​⤆], [#sm(`arrow.l.double.bar`)],
    [​⟸], [#sm(`arrow.l.double.long`)],
    [​⟽], [#sm(`arrow.l.double.long.bar`)],
    [​⇍], [#sm(`arrow.l.double.not`)],
    [​⤂], [#sm(`arrow.l.double.struck`)],
    [​⬅︎], [#sm(`arrow.l.filled`)],
    [​↩︎], [#sm(`arrow.l.hook`)],
    [​⟵], [#sm(`arrow.l.long`)],
    [​⟻], [#sm(`arrow.l.long.bar`)],
    [​⬳], [#sm(`arrow.l.long.squiggly`)],
    [​↫], [#sm(`arrow.l.loop`)],
    [​↚], [#sm(`arrow.l.not`)],
    [​⭅], [#sm(`arrow.l.quad`)],
    [​⇜], [#sm(`arrow.l.squiggly`)],
    [​⇤], [#sm(`arrow.l.stop`)],
    [​⇦], [#sm(`arrow.l.stroked`)],
    [​⇷], [#sm(`arrow.l.struck`)],
    [​⇺], [#sm(`arrow.l.dstruck`)],
    [​↢], [#sm(`arrow.l.tail`)],
    [​⬹], [#sm(`arrow.l.tail.struck`)],
    [​⬺], [#sm(`arrow.l.tail.dstruck`)],
    [​⭉], [#sm(`arrow.l.tilde`)],
    [​⇚], [#sm(`arrow.l.triple`)],
    [​↞], [#sm(`arrow.l.twohead`)],
    [​⬶], [#sm(`arrow.l.twohead.bar`)],
    [​⬴], [#sm(`arrow.l.twohead.struck`)],
    [​⬵], [#sm(`arrow.l.twohead.dstruck`)],
    [​⬻], [#sm(`arrow.l.twohead.tail`)],
    [​⬼], [#sm(`arrow.l.twohead.tail.struck`)],
    [​⬽], [#sm(`arrow.l.twohead.tail.dstruck`)],
    [​⇽], [#sm(`arrow.l.open`)],
    [​↜], [#sm(`arrow.l.wave`)],
    [​↑], [#sm(`arrow.t`)],
    [​↥], [#sm(`arrow.t.bar`)],
    [​⤴︎], [#sm(`arrow.t.curve`)],
    [​⮍], [#sm(`arrow.t.turn`)],
    [​⇡], [#sm(`arrow.t.dashed`)],
    [​⇑], [#sm(`arrow.t.double`)],
    [​⬆︎], [#sm(`arrow.t.filled`)],
    [​⟰], [#sm(`arrow.t.quad`)],
    [​⤒], [#sm(`arrow.t.stop`)],
    [​⇧], [#sm(`arrow.t.stroked`)],
    [​⤉], [#sm(`arrow.t.struck`)],
    [​⇞], [#sm(`arrow.t.dstruck`)],
    [​⤊], [#sm(`arrow.t.triple`)],
    [​↟], [#sm(`arrow.t.twohead`)],
    [​↓], [#sm(`arrow.b`)],
    [​↧], [#sm(`arrow.b.bar`)],
    [​⤵︎], [#sm(`arrow.b.curve`)],
    [​⮏], [#sm(`arrow.b.turn`)],
    [​⇣], [#sm(`arrow.b.dashed`)],
    [​⇓], [#sm(`arrow.b.double`)],
    [​⬇︎], [#sm(`arrow.b.filled`)],
    [​⟱], [#sm(`arrow.b.quad`)],
    [​⤓], [#sm(`arrow.b.stop`)],
    [​⇩], [#sm(`arrow.b.stroked`)],
    [​⤈], [#sm(`arrow.b.struck`)],
    [​⇟], [#sm(`arrow.b.dstruck`)],
    [​⤋], [#sm(`arrow.b.triple`)],
    [​↡], [#sm(`arrow.b.twohead`)],
    [​↔︎], [#sm(`arrow.l.r`)],
    [​⇔], [#sm(`arrow.l.r.double`)],
    [​⟺], [#sm(`arrow.l.r.double.long`)],
    [​⇎], [#sm(`arrow.l.r.double.not`)],
    [​⤄], [#sm(`arrow.l.r.double.struck`)],
    [​⬌], [#sm(`arrow.l.r.filled`)],
    [​⟷], [#sm(`arrow.l.r.long`)],
    [​↮], [#sm(`arrow.l.r.not`)],
    [​⬄], [#sm(`arrow.l.r.stroked`)],
    [​⇹], [#sm(`arrow.l.r.struck`)],
    [​⇼], [#sm(`arrow.l.r.dstruck`)],
    [​⇿], [#sm(`arrow.l.r.open`)],
    [​↭], [#sm(`arrow.l.r.wave`)],
    [​↕︎], [#sm(`arrow.t.b`)],
    [​⇕], [#sm(`arrow.t.b.double`)],
    [​⬍], [#sm(`arrow.t.b.filled`)],
    [​⇳], [#sm(`arrow.t.b.stroked`)],
    [​↗︎], [#sm(`arrow.tr`)],
    [​🢹], [#sm(`arrow.tr.bar`)],
    [​⇗], [#sm(`arrow.tr.double`)],
    [​⬈], [#sm(`arrow.tr.filled`)],
    [​⤤], [#sm(`arrow.tr.hook`)],
    [​⬀], [#sm(`arrow.tr.stroked`)],
    [​↘︎], [#sm(`arrow.br`)],
    [​🢺], [#sm(`arrow.br.bar`)],
    [​⇘], [#sm(`arrow.br.double`)],
    [​⬊], [#sm(`arrow.br.filled`)],
    [​⤥], [#sm(`arrow.br.hook`)],
    [​⬂], [#sm(`arrow.br.stroked`)],
    [​↖︎], [#sm(`arrow.tl`)],
    [​🢸], [#sm(`arrow.tl.bar`)],
    [​⇖], [#sm(`arrow.tl.double`)],
    [​⬉], [#sm(`arrow.tl.filled`)],
    [​⤣], [#sm(`arrow.tl.hook`)],
    [​⬁], [#sm(`arrow.tl.stroked`)],
    [​↙︎], [#sm(`arrow.bl`)],
    [​🢻], [#sm(`arrow.bl.bar`)],
    [​⇙], [#sm(`arrow.bl.double`)],
    [​⬋], [#sm(`arrow.bl.filled`)],
    [​⤦], [#sm(`arrow.bl.hook`)],
    [​⬃], [#sm(`arrow.bl.stroked`)],
    [​⤡], [#sm(`arrow.tl.br`)],
    [​⤢], [#sm(`arrow.tr.bl`)],
    [​↺], [#sm(`arrow.ccw`)],
    [​↶], [#sm(`arrow.ccw.half`)],
    [​↻], [#sm(`arrow.cw`)],
    [​↷], [#sm(`arrow.cw.half`)],
    [​↯], [#sm(`arrow.zigzag`)],
    [​⌃], [#sm(`arrowhead.t`)],
    [​⌄], [#sm(`arrowhead.b`)],
    [​⇉], [#sm(`arrows.rr`)],
    [​⇇], [#sm(`arrows.ll`)],
    [​⇈], [#sm(`arrows.tt`)],
    [​⇊], [#sm(`arrows.bb`)],
    [​⇆], [#sm(`arrows.lr`)],
    [​↹], [#sm(`arrows.lr.stop`)],
    [​⇄], [#sm(`arrows.rl`)],
    [​🣐], [#sm(`arrows.rl.long`)],
    [​⇅], [#sm(`arrows.tb`)],
    [​⇵], [#sm(`arrows.bt`)],
    [​⇶], [#sm(`arrows.rrr`)],
    [​⬱], [#sm(`arrows.lll`)],
    [​∗], [#sm(`ast.op`)],
    [​⊛], [#sm(`ast.op.o`)],
    [​\*︎], [#sm(`ast.basic`)],
    [​⁎], [#sm(`ast.low`)],
    [​⁑], [#sm(`ast.double`)],
    [​⁂], [#sm(`ast.triple`)],
    [​⧆], [#sm(`ast.square`)],
    [​≍], [#sm(`asymp`)],
    [​≭], [#sm(`asymp.not`)],
    [​\@], [#sm(`at`)],
    [​\\], [#sm(`backslash`)],
    [​⦸], [#sm(`backslash.o`)],
    [​⧷], [#sm(`backslash.not`)],
    [​⟅], [#sm(`bag.l`)],
    [​⟆], [#sm(`bag.r`)],
    [​฿], [#sm(`baht`)],
    [​☐], [#sm(`ballot`)],
    [​☒], [#sm(`ballot.cross`)],
    [​☑︎], [#sm(`ballot.check`)],
    [​🗹], [#sm(`ballot.check.heavy`)],
    [​|], [#sm(`bar.v`)],
    [​‖], [#sm(`bar.v.double`)],
    [​⦀], [#sm(`bar.v.triple`)],
    [​¦], [#sm(`bar.v.broken`)],
    [​⦶], [#sm(`bar.v.o`)],
    [​―], [#sm(`bar.h`)],
    [​∵], [#sm(`because`)],
    [​β], [#sm(`beta`)],
    [​ϐ], [#sm(`beta.alt`)],
    [​ב], [#sm(`beth`)],
    [​₿], [#sm(`bitcoin`)],
    [​⊥], [#sm(`bot`)],
    [​⋈], [#sm(`bowtie.stroked`)],
    [​⨝], [#sm(`bowtie.stroked.big`)],
    [​⟕], [#sm(`bowtie.stroked.big.l`)],
    [​⟖], [#sm(`bowtie.stroked.big.r`)],
    [​⟗], [#sm(`bowtie.stroked.big.l.r`)],
    [​⧓], [#sm(`bowtie.filled`)],
    [​⧑], [#sm(`bowtie.filled.l`)],
    [​⧒], [#sm(`bowtie.filled.r`)],
    [​{], [#sm(`brace.l`)],
    [​⦃], [#sm(`brace.l.stroked`)],
    [​}], [#sm(`brace.r`)],
    [​⦄], [#sm(`brace.r.stroked`)],
    [​⏞], [#sm(`brace.t`)],
    [​⏟], [#sm(`brace.b`)],
    [​\[], [#sm(`bracket.l`)],
    [​⦍], [#sm(`bracket.l.tick.t`)],
    [​⦏], [#sm(`bracket.l.tick.b`)],
    [​⟦], [#sm(`bracket.l.stroked`)],
    [​\]], [#sm(`bracket.r`)],
    [​⦐], [#sm(`bracket.r.tick.t`)],
    [​⦎], [#sm(`bracket.r.tick.b`)],
    [​⟧], [#sm(`bracket.r.stroked`)],
    [​⎴], [#sm(`bracket.t`)],
    [​⎵], [#sm(`bracket.b`)],
    [​˘], [#sm(`breve`)],
    [​•], [#sm(`bullet`)],
    [​∙], [#sm(`bullet.op`)],
    [​⦿], [#sm(`bullet.o`)],
    [​◦], [#sm(`bullet.stroked`)],
    [​⦾], [#sm(`bullet.stroked.o`)],
    [​◘], [#sm(`bullet.hole`)],
    [​⁃], [#sm(`bullet.hyph`)],
    [​‣], [#sm(`bullet.tri`)],
    [​⁌], [#sm(`bullet.l`)],
    [​⁍], [#sm(`bullet.r`)],
    [​‸], [#sm(`caret`)],
    [​ˇ], [#sm(`caron`)],
    [​🅭], [#sm(`cc`)],
    [​🅯], [#sm(`cc.by`)],
    [​🄏], [#sm(`cc.nc`)],
    [​⊜], [#sm(`cc.nd`)],
    [​🅮], [#sm(`cc.public`)],
    [​🄎], [#sm(`cc.sa`)],
    [​🄍], [#sm(`cc.zero`)],
    [​₵], [#sm(`cedi`)],
    [​⌈], [#sm(`ceil.l`)],
    [​⌉], [#sm(`ceil.r`)],
    [​¢], [#sm(`cent`)],
    [​✓], [#sm(`checkmark`)],
    [​🗸], [#sm(`checkmark.light`)],
    [​✔︎], [#sm(`checkmark.heavy`)],
    [​⟨], [#sm(`chevron.l`)],
    [​⧼], [#sm(`chevron.l.curly`)],
    [​⦑], [#sm(`chevron.l.dot`)],
    [​⦉], [#sm(`chevron.l.closed`)],
    [​⟪], [#sm(`chevron.l.double`)],
    [​⟩], [#sm(`chevron.r`)],
    [​⧽], [#sm(`chevron.r.curly`)],
    [​⦒], [#sm(`chevron.r.dot`)],
    [​⦊], [#sm(`chevron.r.closed`)],
    [​⟫], [#sm(`chevron.r.double`)],
    [​χ], [#sm(`chi`)],
    [​○], [#sm(`circle.stroked`)],
    [​∘], [#sm(`circle.stroked.tiny`)],
    [​⚬], [#sm(`circle.stroked.small`)],
    [​◯], [#sm(`circle.stroked.big`)],
    [​●], [#sm(`circle.filled`)],
    [​⦁], [#sm(`circle.filled.tiny`)],
    [​∙], [#sm(`circle.filled.small`)],
    [​⬤], [#sm(`circle.filled.big`)],
    [​◌], [#sm(`circle.dotted`)],
    [​℅], [#sm(`co`)],
    [​:], [#sm(`colon`)],
    [​₡], [#sm(`colon.currency`)],
    [​∷], [#sm(`colon.double`)],
    [​⁝], [#sm(`colon.tri`)],
    [​⫶], [#sm(`colon.tri.op`)],
    [​≔], [#sm(`colon.eq`)],
    [​⩴], [#sm(`colon.double.eq`)],
    [​,], [#sm(`comma`)],
    [​⸲], [#sm(`comma.inv`)],
    [​⹁], [#sm(`comma.rev`)],
    [​∁], [#sm(`complement`)],
    [​∘], [#sm(`compose`)],
    [​⊚], [#sm(`compose.o`)],
    [​␆], [#sm(`control.ack`)],
    [​␇], [#sm(`control.bel`)],
    [​␈], [#sm(`control.bs`)],
    [​␘], [#sm(`control.can`)],
    [​␍], [#sm(`control.cr`)],
    [​␑], [#sm(`control.dc.one`)],
    [​␒], [#sm(`control.dc.two`)],
    [​␓], [#sm(`control.dc.three`)],
    [​␔], [#sm(`control.dc.four`)],
    [​␡], [#sm(`control.del`)],
    [​␐], [#sm(`control.dle`)],
    [​␙], [#sm(`control.em`)],
    [​␅], [#sm(`control.enq`)],
    [​␄], [#sm(`control.eot`)],
    [​␛], [#sm(`control.esc`)],
    [​␗], [#sm(`control.etb`)],
    [​␃], [#sm(`control.etx`)],
    [​␌], [#sm(`control.ff`)],
    [​␜], [#sm(`control.fs`)],
    [​␝], [#sm(`control.gs`)],
    [​␉], [#sm(`control.ht`)],
    [​␊], [#sm(`control.lf`)],
    [​␕], [#sm(`control.nak`)],
    [​␤], [#sm(`control.nl`)],
    [​␀], [#sm(`control.nul`)],
    [​␞], [#sm(`control.rs`)],
    [​␏], [#sm(`control.si`)],
    [​␎], [#sm(`control.so`)],
    [​␁], [#sm(`control.soh`)],
    [​␠], [#sm(`control.sp`)],
    [​␂], [#sm(`control.stx`)],
    [​␚], [#sm(`control.sub`)],
    [​␖], [#sm(`control.syn`)],
    [​␟], [#sm(`control.us`)],
    [​␋], [#sm(`control.vt`)],
    [​∗], [#sm(`convolve`)],
    [​⊛], [#sm(`convolve.o`)],
    [​🄯], [#sm(`copyleft`)],
    [​©︎], [#sm(`copyright`)],
    [​℗], [#sm(`copyright.sound`)],
    [​⌜], [#sm(`corner.l.t`)],
    [​⌞], [#sm(`corner.l.b`)],
    [​⌝], [#sm(`corner.r.t`)],
    [​⌟], [#sm(`corner.r.b`)],
    [​✗], [#sm(`crossmark`)],
    [​✘], [#sm(`crossmark.heavy`)],
    [​¤], [#sm(`currency`)],
    [​†], [#sm(`dagger`)],
    [​‡], [#sm(`dagger.double`)],
    [​⹋], [#sm(`dagger.triple`)],
    [​⸶], [#sm(`dagger.l`)],
    [​⸷], [#sm(`dagger.r`)],
    [​⸸], [#sm(`dagger.inv`)],
    [​ד], [#sm(`daleth`)],
    [​--], [#sm(`dash.en`)],
    [​---], [#sm(`dash.em`)],
    [​⸺], [#sm(`dash.em.two`)],
    [​⸻], [#sm(`dash.em.three`)],
    [​‒], [#sm(`dash.fig`)],
    [​∹], [#sm(`dash.colon`)],
    [​⊝], [#sm(`dash.o`)],
    [​〜], [#sm(`dash.wave`)],
    [​〰︎], [#sm(`dash.wave.double`)],
    [​°], [#sm(`degree`)],
    [​δ], [#sm(`delta`)],
    [​¨], [#sm(`diaer`)],
    [​⌀], [#sm(`diameter`)],
    [​◇], [#sm(`diamond.stroked`)],
    [​⋄], [#sm(`diamond.stroked.small`)],
    [​⬦], [#sm(`diamond.stroked.medium`)],
    [​⟐], [#sm(`diamond.stroked.dot`)],
    [​◆], [#sm(`diamond.filled`)],
    [​⬥], [#sm(`diamond.filled.medium`)],
    [​⬩], [#sm(`diamond.filled.small`)],
    [​⚅], [#sm(`die.six`)],
    [​⚄], [#sm(`die.five`)],
    [​⚃], [#sm(`die.four`)],
    [​⚂], [#sm(`die.three`)],
    [​⚁], [#sm(`die.two`)],
    [​⚀], [#sm(`die.one`)],
    [​ϝ], [#sm(`digamma`)],
    [​÷], [#sm(`div`)],
    [​⨸], [#sm(`div.o`)],
    [​⦼], [#sm(`div.slanted.o`)],
    [​∣], [#sm(`divides`)],
    [​∤], [#sm(`divides.not`)],
    [​⫮], [#sm(`divides.not.rev`)],
    [​⟊], [#sm(`divides.struck`)],
    [​\$], [#sm(`dollar`)],
    [​₫], [#sm(`dong`)],
    [​߾], [#sm(`dorome`)],
    [​⋅], [#sm(`dot.op`)],
    [​.], [#sm(`dot.basic`)],
    [​·], [#sm(`dot.c`)],
    [​⊙], [#sm(`dot.o`)],
    [​⨀], [#sm(`dot.o.big`)],
    [​⊡], [#sm(`dot.square`)],
    [​¨], [#sm(`dot.double`)],
    [​⃛], [#sm(`dot.triple`)],
    [​⃜], [#sm(`dot.quad`)],
    [​ı], [#sm(`dotless.i`)],
    [​ȷ], [#sm(`dotless.j`)],
    [​⋯], [#sm(`dots.h.c`)],
    [​…], [#sm(`dots.h`)],
    [​⋮], [#sm(`dots.v`)],
    [​⋱], [#sm(`dots.down`)],
    [​⋰], [#sm(`dots.up`)],
    [​֏], [#sm(`dram`)],
    [​🜨], [#sm(`earth`)],
    [​♁], [#sm(`earth.alt`)],
    [​ℓ], [#sm(`ell`)],
    [​⬭], [#sm(`ellipse.stroked.h`)],
    [​⬯], [#sm(`ellipse.stroked.v`)],
    [​⬬], [#sm(`ellipse.filled.h`)],
    [​⬮], [#sm(`ellipse.filled.v`)],
    [​∅], [#sm(`emptyset`)],
    [​∅︀], [#sm(`emptyset.zero`)],
    [​⦳], [#sm(`emptyset.arrow.r`)],
    [​⦴], [#sm(`emptyset.arrow.l`)],
    [​⦱], [#sm(`emptyset.bar`)],
    [​⦲], [#sm(`emptyset.circle`)],
    [​⦰], [#sm(`emptyset.rev`)],
    [​ε], [#sm(`epsilon`)],
    [​ϵ], [#sm(`epsilon.alt`)],
    [​϶], [#sm(`epsilon.alt.rev`)],
    [​=], [#sm(`eq`)],
    [​⩮], [#sm(`eq.ast`)],
    [​≛], [#sm(`eq.star`)],
    [​⊜], [#sm(`eq.o`)],
    [​≕], [#sm(`eq.colon`)],
    [​≐], [#sm(`eq.dot`)],
    [​≑], [#sm(`eq.dots`)],
    [​≒], [#sm(`eq.dots.down`)],
    [​≓], [#sm(`eq.dots.up`)],
    [​≝], [#sm(`eq.def`)],
    [​≜], [#sm(`eq.delta`)],
    [​≚], [#sm(`eq.equi`)],
    [​≙], [#sm(`eq.est`)],
    [​⋝], [#sm(`eq.gt`)],
    [​⋜], [#sm(`eq.lt`)],
    [​≞], [#sm(`eq.m`)],
    [​≠], [#sm(`eq.not`)],
    [​⋞], [#sm(`eq.prec`)],
    [​≟], [#sm(`eq.quest`)],
    [​⋟], [#sm(`eq.succ`)],
    [​≡], [#sm(`eq.triple`)],
    [​≢], [#sm(`eq.triple.not`)],
    [​≣], [#sm(`eq.quad`)],
    [​≡], [#sm(`equiv`)],
    [​≢], [#sm(`equiv.not`)],
    [​⧮], [#sm(`errorbar.square.stroked`)],
    [​⧯], [#sm(`errorbar.square.filled`)],
    [​⧰], [#sm(`errorbar.diamond.stroked`)],
    [​⧱], [#sm(`errorbar.diamond.filled`)],
    [​⧲], [#sm(`errorbar.circle.stroked`)],
    [​⧳], [#sm(`errorbar.circle.filled`)],
    [​η], [#sm(`eta`)],
    [​€], [#sm(`euro`)],
    [​!], [#sm(`excl`)],
    [​‼︎], [#sm(`excl.double`)],
    [​¡], [#sm(`excl.inv`)],
    [​⁉︎], [#sm(`excl.quest`)],
    [​∃], [#sm(`exists`)],
    [​∄], [#sm(`exists.not`)],
    [​⧘], [#sm(`fence.l`)],
    [​⧚], [#sm(`fence.l.double`)],
    [​⧙], [#sm(`fence.r`)],
    [​⧛], [#sm(`fence.r.double`)],
    [​⦙], [#sm(`fence.dotted`)],
    [​♭], [#sm(`flat`)],
    [​𝄬], [#sm(`flat.t`)],
    [​𝄭], [#sm(`flat.b`)],
    [​𝄫], [#sm(`flat.double`)],
    [​𝄳], [#sm(`flat.quarter`)],
    [​⌊], [#sm(`floor.l`)],
    [​⌋], [#sm(`floor.r`)],
    [​❦], [#sm(`floral`)],
    [​☙], [#sm(`floral.l`)],
    [​❧], [#sm(`floral.r`)],
    [​∀], [#sm(`forall`)],
    [​⊩], [#sm(`forces`)],
    [​⊮], [#sm(`forces.not`)],
    [​⌢], [#sm(`frown`)],
    [​γ], [#sm(`gamma`)],
    [​♀︎], [#sm(`gender.female`)],
    [​⚢], [#sm(`gender.female.double`)],
    [​⚤], [#sm(`gender.female.male`)],
    [​⚥], [#sm(`gender.intersex`)],
    [​♂︎], [#sm(`gender.male`)],
    [​⚣], [#sm(`gender.male.double`)],
    [​⚤], [#sm(`gender.male.female`)],
    [​⚦], [#sm(`gender.male.stroke`)],
    [​⚨], [#sm(`gender.male.stroke.t`)],
    [​⚩], [#sm(`gender.male.stroke.r`)],
    [​⚲], [#sm(`gender.neuter`)],
    [​⚧︎], [#sm(`gender.trans`)],
    [​ג], [#sm(`gimel`)],
    [​∇], [#sm(`gradient`)],
    [​\`], [#sm(`grave`)],
    [​\>], [#sm(`gt`)],
    [​⧁], [#sm(`gt.o`)],
    [​⋗], [#sm(`gt.dot`)],
    [​⩼], [#sm(`gt.quest`)],
    [​⪆], [#sm(`gt.approx`)],
    [​⪧], [#sm(`gt.arc`)],
    [​⪩], [#sm(`gt.arc.eq`)],
    [​⊳], [#sm(`gt.closed`)],
    [​⊵], [#sm(`gt.closed.eq`)],
    [​⋭], [#sm(`gt.closed.eq.not`)],
    [​⋫], [#sm(`gt.closed.not`)],
    [​≫], [#sm(`gt.double`)],
    [​⪢], [#sm(`gt.double.nested`)],
    [​≥], [#sm(`gt.eq`)],
    [​⩾], [#sm(`gt.eq.slant`)],
    [​⋛], [#sm(`gt.eq.lt`)],
    [​≱], [#sm(`gt.eq.not`)],
    [​≧], [#sm(`gt.equiv`)],
    [​≷], [#sm(`gt.lt`)],
    [​≹], [#sm(`gt.lt.not`)],
    [​⪈], [#sm(`gt.neq`)],
    [​⪊], [#sm(`gt.napprox`)],
    [​≩], [#sm(`gt.nequiv`)],
    [​≯], [#sm(`gt.not`)],
    [​⋧], [#sm(`gt.ntilde`)],
    [​≳], [#sm(`gt.tilde`)],
    [​≵], [#sm(`gt.tilde.not`)],
    [​⊳], [#sm(`gt.tri`)],
    [​⊵], [#sm(`gt.tri.eq`)],
    [​⋭], [#sm(`gt.tri.eq.not`)],
    [​⋫], [#sm(`gt.tri.not`)],
    [​⋙], [#sm(`gt.triple`)],
    [​⫸], [#sm(`gt.triple.nested`)],
    [​₲], [#sm(`guarani`)],
    [​⇀], [#sm(`harpoon.rt`)],
    [​⥛], [#sm(`harpoon.rt.bar`)],
    [​⥓], [#sm(`harpoon.rt.stop`)],
    [​⇁], [#sm(`harpoon.rb`)],
    [​⥟], [#sm(`harpoon.rb.bar`)],
    [​⥗], [#sm(`harpoon.rb.stop`)],
    [​↼], [#sm(`harpoon.lt`)],
    [​⥚], [#sm(`harpoon.lt.bar`)],
    [​⥒], [#sm(`harpoon.lt.stop`)],
    [​↽], [#sm(`harpoon.lb`)],
    [​⥞], [#sm(`harpoon.lb.bar`)],
    [​⥖], [#sm(`harpoon.lb.stop`)],
    [​↿], [#sm(`harpoon.tl`)],
    [​⥠], [#sm(`harpoon.tl.bar`)],
    [​⥘], [#sm(`harpoon.tl.stop`)],
    [​↾], [#sm(`harpoon.tr`)],
    [​⥜], [#sm(`harpoon.tr.bar`)],
    [​⥔], [#sm(`harpoon.tr.stop`)],
    [​⇃], [#sm(`harpoon.bl`)],
    [​⥡], [#sm(`harpoon.bl.bar`)],
    [​⥙], [#sm(`harpoon.bl.stop`)],
    [​⇂], [#sm(`harpoon.br`)],
    [​⥝], [#sm(`harpoon.br.bar`)],
    [​⥕], [#sm(`harpoon.br.stop`)],
    [​⥎], [#sm(`harpoon.lt.rt`)],
    [​⥐], [#sm(`harpoon.lb.rb`)],
    [​⥋], [#sm(`harpoon.lb.rt`)],
    [​⥊], [#sm(`harpoon.lt.rb`)],
    [​⥑], [#sm(`harpoon.tl.bl`)],
    [​⥏], [#sm(`harpoon.tr.br`)],
    [​⥍], [#sm(`harpoon.tl.br`)],
    [​⥌], [#sm(`harpoon.tr.bl`)],
    [​⥤], [#sm(`harpoons.rtrb`)],
    [​⥥], [#sm(`harpoons.blbr`)],
    [​⥯], [#sm(`harpoons.bltr`)],
    [​⥧], [#sm(`harpoons.lbrb`)],
    [​⥢], [#sm(`harpoons.ltlb`)],
    [​⇋], [#sm(`harpoons.ltrb`)],
    [​⥦], [#sm(`harpoons.ltrt`)],
    [​⥩], [#sm(`harpoons.rblb`)],
    [​⇌], [#sm(`harpoons.rtlb`)],
    [​⥨], [#sm(`harpoons.rtlt`)],
    [​⥮], [#sm(`harpoons.tlbr`)],
    [​⥣], [#sm(`harpoons.tltr`)],
    [​\#︎], [#sm(`hash`)],
    [​^], [#sm(`hat`)],
    [​⬡], [#sm(`hexa.stroked`)],
    [​⬢], [#sm(`hexa.filled`)],
    [​⧖], [#sm(`hourglass.stroked`)],
    [​⧗], [#sm(`hourglass.filled`)],
    [​₴], [#sm(`hryvnia`)],
    [​‐], [#sm(`hyph`)],
    [​-], [#sm(`hyph.minus`)],
    [​‑], [#sm(`hyph.nobreak`)],
    [​‧], [#sm(`hyph.point`)],
    [​shy], [#sm(`hyph.soft`)],
    [​⊷], [#sm(`image`)],
    [​∈], [#sm(`in`)],
    [​∉], [#sm(`in.not`)],
    [​∋], [#sm(`in.rev`)],
    [​∌], [#sm(`in.rev.not`)],
    [​∍], [#sm(`in.rev.small`)],
    [​∊], [#sm(`in.small`)],
    [​∞], [#sm(`infinity`)],
    [​⧞], [#sm(`infinity.bar`)],
    [​⧜], [#sm(`infinity.incomplete`)],
    [​⧝], [#sm(`infinity.tie`)],
    [​∫], [#sm(`integral`)],
    [​⨗], [#sm(`integral.arrow.hook`)],
    [​⨑], [#sm(`integral.ccw`)],
    [​∮], [#sm(`integral.cont`)],
    [​∳], [#sm(`integral.cont.ccw`)],
    [​∲], [#sm(`integral.cont.cw`)],
    [​∱], [#sm(`integral.cw`)],
    [​⨍], [#sm(`integral.dash`)],
    [​⨎], [#sm(`integral.dash.double`)],
    [​∬], [#sm(`integral.double`)],
    [​⨌], [#sm(`integral.quad`)],
    [​⨙], [#sm(`integral.inter`)],
    [​⨏], [#sm(`integral.slash`)],
    [​⨖], [#sm(`integral.square`)],
    [​∯], [#sm(`integral.surf`)],
    [​⨘], [#sm(`integral.times`)],
    [​∭], [#sm(`integral.triple`)],
    [​⨚], [#sm(`integral.union`)],
    [​∰], [#sm(`integral.vol`)],
    [​∩], [#sm(`inter`)],
    [​∩︀], [#sm(`inter.serif`)],
    [​⩄], [#sm(`inter.and`)],
    [​⋂], [#sm(`inter.big`)],
    [​⩀], [#sm(`inter.dot`)],
    [​⋒], [#sm(`inter.double`)],
    [​⊓], [#sm(`inter.sq`)],
    [​⊓︀], [#sm(`inter.sq.serif`)],
    [​⨅], [#sm(`inter.sq.big`)],
    [​⩎], [#sm(`inter.sq.double`)],
    [​⫴], [#sm(`interleave`)],
    [​⫼], [#sm(`interleave.big`)],
    [​⫵], [#sm(`interleave.struck`)],
    [​‽], [#sm(`interrobang`)],
    [​⸘], [#sm(`interrobang.inv`)],
    [​ι], [#sm(`iota`)],
    [​℩], [#sm(`iota.inv`)],
    [​⨝], [#sm(`join`)],
    [​⟖], [#sm(`join.r`)],
    [​⟕], [#sm(`join.l`)],
    [​⟗], [#sm(`join.l.r`)],
    [​♃], [#sm(`jupiter`)],
    [​κ], [#sm(`kappa`)],
    [​ϰ], [#sm(`kappa.alt`)],
    [​₭], [#sm(`kip`)],
    [​λ], [#sm(`lambda`)],
    [​∆], [#sm(`laplace`)],
    [​₾], [#sm(`lari`)],
    [​⪫], [#sm(`lat`)],
    [​⪭], [#sm(`lat.eq`)],
    [​₺], [#sm(`lira`)],
    [​◊], [#sm(`lozenge.stroked`)],
    [​⬫], [#sm(`lozenge.stroked.small`)],
    [​⬨], [#sm(`lozenge.stroked.medium`)],
    [​⧫], [#sm(`lozenge.filled`)],
    [​⬪], [#sm(`lozenge.filled.small`)],
    [​⬧], [#sm(`lozenge.filled.medium`)],
    [​lrm], [#sm(`lrm`)],
    [​\<], [#sm(`lt`)],
    [​⧀], [#sm(`lt.o`)],
    [​⋖], [#sm(`lt.dot`)],
    [​⩻], [#sm(`lt.quest`)],
    [​⪅], [#sm(`lt.approx`)],
    [​⪦], [#sm(`lt.arc`)],
    [​⪨], [#sm(`lt.arc.eq`)],
    [​⊲], [#sm(`lt.closed`)],
    [​⊴], [#sm(`lt.closed.eq`)],
    [​⋬], [#sm(`lt.closed.eq.not`)],
    [​⋪], [#sm(`lt.closed.not`)],
    [​≪], [#sm(`lt.double`)],
    [​⪡], [#sm(`lt.double.nested`)],
    [​≤], [#sm(`lt.eq`)],
    [​⩽], [#sm(`lt.eq.slant`)],
    [​⋚], [#sm(`lt.eq.gt`)],
    [​≰], [#sm(`lt.eq.not`)],
    [​≦], [#sm(`lt.equiv`)],
    [​≶], [#sm(`lt.gt`)],
    [​≸], [#sm(`lt.gt.not`)],
    [​⪇], [#sm(`lt.neq`)],
    [​⪉], [#sm(`lt.napprox`)],
    [​≨], [#sm(`lt.nequiv`)],
    [​≮], [#sm(`lt.not`)],
    [​⋦], [#sm(`lt.ntilde`)],
    [​≲], [#sm(`lt.tilde`)],
    [​≴], [#sm(`lt.tilde.not`)],
    [​⊲], [#sm(`lt.tri`)],
    [​⊴], [#sm(`lt.tri.eq`)],
    [​⋬], [#sm(`lt.tri.eq.not`)],
    [​⋪], [#sm(`lt.tri.not`)],
    [​⋘], [#sm(`lt.triple`)],
    [​⫷], [#sm(`lt.triple.nested`)],
    [​¯], [#sm(`macron`)],
    [​✠], [#sm(`maltese`)],
    [​₼], [#sm(`manat`)],
    [​↤], [#sm(`mapsfrom`)],
    [​⟻], [#sm(`mapsfrom.long`)],
    [​↦], [#sm(`mapsto`)],
    [​⟼], [#sm(`mapsto.long`)],
    [​♂︎], [#sm(`mars`)],
    [​☿], [#sm(`mercury`)],
    [​−], [#sm(`minus`)],
    [​⊖], [#sm(`minus.o`)],
    [​∸], [#sm(`minus.dot`)],
    [​∓], [#sm(`minus.plus`)],
    [​⊟], [#sm(`minus.square`)],
    [​≂], [#sm(`minus.tilde`)],
    [​⨺], [#sm(`minus.triangle`)],
    [​⧿], [#sm(`miny`)],
    [​⊧], [#sm(`models`)],
    [​μ], [#sm(`mu`)],
    [​⊸], [#sm(`multimap`)],
    [​⧟], [#sm(`multimap.double`)],
    [​⎰], [#sm(`mustache.l`)],
    [​⎱], [#sm(`mustache.r`)],
    [​∇], [#sm(`nabla`)],
    [​₦], [#sm(`naira`)],
    [​♮], [#sm(`natural`)],
    [​𝄮], [#sm(`natural.t`)],
    [​𝄯], [#sm(`natural.b`)],
    [​♆], [#sm(`neptune`)],
    [​⯉], [#sm(`neptune.alt`)],
    [​¬], [#sm(`not`)],
    [​🎜], [#sm(`note.up`)],
    [​🎝], [#sm(`note.down`)],
    [​𝅝], [#sm(`note.whole`)],
    [​𝅗𝅥], [#sm(`note.half`)],
    [​𝅘𝅥], [#sm(`note.quarter`)],
    [​♩], [#sm(`note.quarter.alt`)],
    [​𝅘𝅥𝅮], [#sm(`note.eighth`)],
    [​♪], [#sm(`note.eighth.alt`)],
    [​♫], [#sm(`note.eighth.beamed`)],
    [​𝅘𝅥𝅯], [#sm(`note.sixteenth`)],
    [​♬], [#sm(`note.sixteenth.beamed`)],
    [​𝆕], [#sm(`note.grace`)],
    [​𝆔], [#sm(`note.grace.slash`)],
    [​∅], [#sm(`nothing`)],
    [​∅︀], [#sm(`nothing.zero`)],
    [​⦳], [#sm(`nothing.arrow.r`)],
    [​⦴], [#sm(`nothing.arrow.l`)],
    [​⦱], [#sm(`nothing.bar`)],
    [​⦲], [#sm(`nothing.circle`)],
    [​⦰], [#sm(`nothing.rev`)],
    [​ν], [#sm(`nu`)],
    [​№], [#sm(`numero`)],
    [​ω], [#sm(`omega`)],
    [​ο], [#sm(`omicron`)],
    [​∞], [#sm(`oo`)],
    [​∨], [#sm(`or`)],
    [​⋁], [#sm(`or.big`)],
    [​⋎], [#sm(`or.curly`)],
    [​⟇], [#sm(`or.dot`)],
    [​⩔], [#sm(`or.double`)],
    [​⊶], [#sm(`original`)],
    [​∥], [#sm(`parallel`)],
    [​⫲], [#sm(`parallel.struck`)],
    [​⦷], [#sm(`parallel.o`)],
    [​⋕], [#sm(`parallel.eq`)],
    [​⩨], [#sm(`parallel.equiv`)],
    [​∦], [#sm(`parallel.not`)],
    [​⧣], [#sm(`parallel.slanted.eq`)],
    [​⧤], [#sm(`parallel.slanted.eq.tilde`)],
    [​⧥], [#sm(`parallel.slanted.equiv`)],
    [​⫳], [#sm(`parallel.tilde`)],
    [​▱], [#sm(`parallelogram.stroked`)],
    [​▰], [#sm(`parallelogram.filled`)],
    [​\(], [#sm(`paren.l`)],
    [​⟮], [#sm(`paren.l.flat`)],
    [​⦇], [#sm(`paren.l.closed`)],
    [​⦅], [#sm(`paren.l.stroked`)],
    [​)], [#sm(`paren.r`)],
    [​⟯], [#sm(`paren.r.flat`)],
    [​⦈], [#sm(`paren.r.closed`)],
    [​⦆], [#sm(`paren.r.stroked`)],
    [​⏜], [#sm(`paren.t`)],
    [​⏝], [#sm(`paren.b`)],
    [​∂], [#sm(`partial`)],
    [​\$], [#sm(`pataca`)],
    [​℘], [#sm(`pee`)],
    [​⬠], [#sm(`penta.stroked`)],
    [​⬟], [#sm(`penta.filled`)],
    [​%], [#sm(`percent`)],
    [​‰], [#sm(`permille`)],
    [​‱], [#sm(`permyriad`)],
    [​⟂], [#sm(`perp`)],
    [​⦹], [#sm(`perp.o`)],
    [​\$], [#sm(`peso`)],
    [​₱], [#sm(`peso.philippine`)],
    [​φ], [#sm(`phi`)],
    [​ϕ], [#sm(`phi.alt`)],
    [​π], [#sm(`pi`)],
    [​ϖ], [#sm(`pi.alt`)],
    [​¶], [#sm(`pilcrow`)],
    [​⁋], [#sm(`pilcrow.rev`)],
    [​ħ], [#sm(`planck`)],
    [​+], [#sm(`plus`)],
    [​⊕], [#sm(`plus.o`)],
    [​⨭], [#sm(`plus.o.l`)],
    [​⨮], [#sm(`plus.o.r`)],
    [​⟴], [#sm(`plus.o.arrow`)],
    [​⨁], [#sm(`plus.o.big`)],
    [​∔], [#sm(`plus.dot`)],
    [​⧺], [#sm(`plus.double`)],
    [​±], [#sm(`plus.minus`)],
    [​⊞], [#sm(`plus.square`)],
    [​⨹], [#sm(`plus.triangle`)],
    [​⧻], [#sm(`plus.triple`)],
    [​⨣], [#sm(`plus.hat`)],
    [​£], [#sm(`pound`)],
    [​⏻], [#sm(`power.standby`)],
    [​⏽], [#sm(`power.on`)],
    [​⭘], [#sm(`power.off`)],
    [​⏼], [#sm(`power.on.off`)],
    [​⏾], [#sm(`power.sleep`)],
    [​≺], [#sm(`prec`)],
    [​⪷], [#sm(`prec.approx`)],
    [​≼], [#sm(`prec.curly.eq`)],
    [​⋠], [#sm(`prec.curly.eq.not`)],
    [​⪻], [#sm(`prec.double`)],
    [​⪯], [#sm(`prec.eq`)],
    [​⪳], [#sm(`prec.equiv`)],
    [​⪹], [#sm(`prec.napprox`)],
    [​⪱], [#sm(`prec.neq`)],
    [​⪵], [#sm(`prec.nequiv`)],
    [​⊀], [#sm(`prec.not`)],
    [​⋨], [#sm(`prec.ntilde`)],
    [​≾], [#sm(`prec.tilde`)],
    [​′], [#sm(`prime`)],
    [​‵], [#sm(`prime.rev`)],
    [​″], [#sm(`prime.double`)],
    [​‶], [#sm(`prime.double.rev`)],
    [​‴], [#sm(`prime.triple`)],
    [​‷], [#sm(`prime.triple.rev`)],
    [​⁗], [#sm(`prime.quad`)],
    [​∏], [#sm(`product`)],
    [​∐], [#sm(`product.co`)],
    [​∝], [#sm(`prop`)],
    [​ψ], [#sm(`psi`)],
    [​∎], [#sm(`qed`)],
    [​?], [#sm(`quest`)],
    [​⁇], [#sm(`quest.double`)],
    [​⁈], [#sm(`quest.excl`)],
    [​¿], [#sm(`quest.inv`)],
    [​\"], [#sm(`quote.double`)],
    [​\'], [#sm(`quote.single`)],
    [​"], [#sm(`quote.l.double`)],
    [​'], [#sm(`quote.l.single`)],
    [​"], [#sm(`quote.r.double`)],
    [​'], [#sm(`quote.r.single`)],
    [​«], [#sm(`quote.chevron.l.double`)],
    [​‹], [#sm(`quote.chevron.l.single`)],
    [​»], [#sm(`quote.chevron.r.double`)],
    [​›], [#sm(`quote.chevron.r.single`)],
    [​‟], [#sm(`quote.high.double`)],
    [​‛], [#sm(`quote.high.single`)],
    [​„], [#sm(`quote.low.double`)],
    [​‚], [#sm(`quote.low.single`)],
    [​∶], [#sm(`ratio`)],
    [​▭], [#sm(`rect.stroked.h`)],
    [​▯], [#sm(`rect.stroked.v`)],
    [​▬], [#sm(`rect.filled.h`)],
    [​▮], [#sm(`rect.filled.v`)],
    [​※], [#sm(`refmark`)],
    [​𝄻], [#sm(`rest.whole`)],
    [​𝄺], [#sm(`rest.multiple`)],
    [​𝄩], [#sm(`rest.multiple.measure`)],
    [​𝄼], [#sm(`rest.half`)],
    [​𝄽], [#sm(`rest.quarter`)],
    [​𝄾], [#sm(`rest.eighth`)],
    [​𝄿], [#sm(`rest.sixteenth`)],
    [​ρ], [#sm(`rho`)],
    [​ϱ], [#sm(`rho.alt`)],
    [​៛], [#sm(`riel`)],
    [​⃁], [#sm(`riyal`)],
    [​rlm], [#sm(`rlm`)],
    [​₽], [#sm(`ruble`)],
    [​₹], [#sm(`rupee.indian`)],
    [​₨], [#sm(`rupee.generic`)],
    [​௹], [#sm(`rupee.tamil`)],
    [​𞋿], [#sm(`rupee.wancho`)],
    [​♄], [#sm(`saturn`)],
    [​§], [#sm(`section`)],
    [​\;], [#sm(`semi`)],
    [​⸵], [#sm(`semi.inv`)],
    [​⁏], [#sm(`semi.rev`)],
    [​ш], [#sm(`sha`)],
    [​♯], [#sm(`sharp`)],
    [​𝄰], [#sm(`sharp.t`)],
    [​𝄱], [#sm(`sharp.b`)],
    [​𝄪], [#sm(`sharp.double`)],
    [​𝄲], [#sm(`sharp.quarter`)],
    [​₪], [#sm(`shekel`)],
    [​❲], [#sm(`shell.l`)],
    [​⟬], [#sm(`shell.l.stroked`)],
    [​⦗], [#sm(`shell.l.filled`)],
    [​❳], [#sm(`shell.r`)],
    [​⟭], [#sm(`shell.r.stroked`)],
    [​⦘], [#sm(`shell.r.filled`)],
    [​⏠], [#sm(`shell.t`)],
    [​⏡], [#sm(`shell.b`)],
    [​σ], [#sm(`sigma`)],
    [​ς], [#sm(`sigma.alt`)],
    [​/], [#sm(`slash`)],
    [​⊘], [#sm(`slash.o`)],
    [​⫽], [#sm(`slash.double`)],
    [​⫻], [#sm(`slash.triple`)],
    [​⧸], [#sm(`slash.big`)],
    [​⨳], [#sm(`smash`)],
    [​⌣], [#sm(`smile`)],
    [​⪪], [#sm(`smt`)],
    [​⪬], [#sm(`smt.eq`)],
    [​⃀], [#sm(`som`)],
    [​␣], [#sm(`space`)],
    [​nbsp], [#sm(`space.nobreak`)],
    [​nnbsp], [#sm(`space.nobreak.narrow`)],
    [​ensp], [#sm(`space.en`)],
    [​emsp], [#sm(`space.quad`)],
    [​⅓emsp], [#sm(`space.third`)],
    [​¼emsp], [#sm(`space.quarter`)],
    [​⅙emsp], [#sm(`space.sixth`)],
    [​mmsp], [#sm(`space.med`)],
    [​numsp], [#sm(`space.fig`)],
    [​puncsp], [#sm(`space.punct`)],
    [​thinsp], [#sm(`space.thin`)],
    [​hairsp], [#sm(`space.hair`)],
    [​␣], [#sm(`spacebar`)],
    [​□], [#sm(`square.stroked`)],
    [​▫︎], [#sm(`square.stroked.tiny`)],
    [​◽︎], [#sm(`square.stroked.small`)],
    [​◻︎], [#sm(`square.stroked.medium`)],
    [​⬜︎], [#sm(`square.stroked.big`)],
    [​⬚], [#sm(`square.stroked.dotted`)],
    [​▢], [#sm(`square.stroked.rounded`)],
    [​■], [#sm(`square.filled`)],
    [​▪︎], [#sm(`square.filled.tiny`)],
    [​◾︎], [#sm(`square.filled.small`)],
    [​◼︎], [#sm(`square.filled.medium`)],
    [​⬛︎], [#sm(`square.filled.big`)],
    [​⋆], [#sm(`star.op`)],
    [​☆], [#sm(`star.stroked`)],
    [​★], [#sm(`star.filled`)],
    [​⊂], [#sm(`subset`)],
    [​⫉], [#sm(`subset.approx`)],
    [​⫏], [#sm(`subset.closed`)],
    [​⫑], [#sm(`subset.closed.eq`)],
    [​⪽], [#sm(`subset.dot`)],
    [​⋐], [#sm(`subset.double`)],
    [​⊆], [#sm(`subset.eq`)],
    [​⫃], [#sm(`subset.eq.dot`)],
    [​⊈], [#sm(`subset.eq.not`)],
    [​⊑], [#sm(`subset.eq.sq`)],
    [​⋢], [#sm(`subset.eq.sq.not`)],
    [​⫅], [#sm(`subset.equiv`)],
    [​⊊], [#sm(`subset.neq`)],
    [​⫋], [#sm(`subset.nequiv`)],
    [​⊄], [#sm(`subset.not`)],
    [​⪿], [#sm(`subset.plus`)],
    [​⊏], [#sm(`subset.sq`)],
    [​⋤], [#sm(`subset.sq.neq`)],
    [​⫇], [#sm(`subset.tilde`)],
    [​⫁], [#sm(`subset.times`)],
    [​≻], [#sm(`succ`)],
    [​⪸], [#sm(`succ.approx`)],
    [​≽], [#sm(`succ.curly.eq`)],
    [​⋡], [#sm(`succ.curly.eq.not`)],
    [​⪼], [#sm(`succ.double`)],
    [​⪰], [#sm(`succ.eq`)],
    [​⪴], [#sm(`succ.equiv`)],
    [​⪺], [#sm(`succ.napprox`)],
    [​⪲], [#sm(`succ.neq`)],
    [​⪶], [#sm(`succ.nequiv`)],
    [​⊁], [#sm(`succ.not`)],
    [​⋩], [#sm(`succ.ntilde`)],
    [​≿], [#sm(`succ.tilde`)],
    [​♣︎], [#sm(`suit.club.filled`)],
    [​♧], [#sm(`suit.club.stroked`)],
    [​♦︎], [#sm(`suit.diamond.filled`)],
    [​♢], [#sm(`suit.diamond.stroked`)],
    [​♥︎], [#sm(`suit.heart.filled`)],
    [​♡], [#sm(`suit.heart.stroked`)],
    [​♠︎], [#sm(`suit.spade.filled`)],
    [​♤], [#sm(`suit.spade.stroked`)],
    [​∑], [#sm(`sum`)],
    [​⨋], [#sm(`sum.integral`)],
    [​☉], [#sm(`sun`)],
    [​⊃], [#sm(`supset`)],
    [​⫊], [#sm(`supset.approx`)],
    [​⫐], [#sm(`supset.closed`)],
    [​⫒], [#sm(`supset.closed.eq`)],
    [​⪾], [#sm(`supset.dot`)],
    [​⋑], [#sm(`supset.double`)],
    [​⊇], [#sm(`supset.eq`)],
    [​⫄], [#sm(`supset.eq.dot`)],
    [​⊉], [#sm(`supset.eq.not`)],
    [​⊒], [#sm(`supset.eq.sq`)],
    [​⋣], [#sm(`supset.eq.sq.not`)],
    [​⫆], [#sm(`supset.equiv`)],
    [​⊋], [#sm(`supset.neq`)],
    [​⫌], [#sm(`supset.nequiv`)],
    [​⊅], [#sm(`supset.not`)],
    [​⫀], [#sm(`supset.plus`)],
    [​⊐], [#sm(`supset.sq`)],
    [​⋥], [#sm(`supset.sq.neq`)],
    [​⫈], [#sm(`supset.tilde`)],
    [​⫂], [#sm(`supset.times`)],
    [​⊢], [#sm(`tack.r`)],
    [​⊬], [#sm(`tack.r.not`)],
    [​⟝], [#sm(`tack.r.long`)],
    [​⊦], [#sm(`tack.r.short`)],
    [​⊨], [#sm(`tack.r.double`)],
    [​⊨], [#sm(`tack.rr`)],
    [​⊭], [#sm(`tack.r.double.not`)],
    [​⊭], [#sm(`tack.rr.not`)],
    [​⫢], [#sm(`tack.rrr`)],
    [​⊣], [#sm(`tack.l`)],
    [​⟞], [#sm(`tack.l.long`)],
    [​⫞], [#sm(`tack.l.short`)],
    [​⫤], [#sm(`tack.l.double`)],
    [​⫤], [#sm(`tack.ll`)],
    [​⊥], [#sm(`tack.t`)],
    [​⟘], [#sm(`tack.t.big`)],
    [​⫫], [#sm(`tack.t.double`)],
    [​⫫], [#sm(`tack.tt`)],
    [​⫠], [#sm(`tack.t.short`)],
    [​⊤], [#sm(`tack.b`)],
    [​⟙], [#sm(`tack.b.big`)],
    [​⫪], [#sm(`tack.b.double`)],
    [​⫪], [#sm(`tack.bb`)],
    [​⫟], [#sm(`tack.b.short`)],
    [​⟛], [#sm(`tack.l.r`)],
    [​৳], [#sm(`taka`)],
    [​߿], [#sm(`taman`)],
    [​τ], [#sm(`tau`)],
    [​₸], [#sm(`tenge`)],
    [​∴], [#sm(`therefore`)],
    [​θ], [#sm(`theta`)],
    [​ϑ], [#sm(`theta.alt`)],
    [​∼], [#sm(`tilde.op`)],
    [​\~], [#sm(`tilde.basic`)],
    [​⩪], [#sm(`tilde.dot`)],
    [​≃], [#sm(`tilde.eq`)],
    [​≄], [#sm(`tilde.eq.not`)],
    [​⋍], [#sm(`tilde.eq.rev`)],
    [​≅], [#sm(`tilde.equiv`)],
    [​≇], [#sm(`tilde.equiv.not`)],
    [​≆], [#sm(`tilde.nequiv`)],
    [​≁], [#sm(`tilde.not`)],
    [​∽], [#sm(`tilde.rev`)],
    [​≌], [#sm(`tilde.rev.equiv`)],
    [​≋], [#sm(`tilde.triple`)],
    [​×], [#sm(`times`)],
    [​⨉], [#sm(`times.big`)],
    [​⊗], [#sm(`times.o`)],
    [​⨴], [#sm(`times.o.l`)],
    [​⨵], [#sm(`times.o.r`)],
    [​⨶], [#sm(`times.o.hat`)],
    [​⨂], [#sm(`times.o.big`)],
    [​⋇], [#sm(`times.div`)],
    [​⋋], [#sm(`times.three.l`)],
    [​⋌], [#sm(`times.three.r`)],
    [​⋉], [#sm(`times.l`)],
    [​⋊], [#sm(`times.r`)],
    [​⊠], [#sm(`times.square`)],
    [​⨻], [#sm(`times.triangle`)],
    [​⧾], [#sm(`tiny`)],
    [​₮], [#sm(`togrog`)],
    [​⊤], [#sm(`top`)],
    [​™︎], [#sm(`trademark`)],
    [​®︎], [#sm(`trademark.registered`)],
    [​℠], [#sm(`trademark.service`)],
    [​△], [#sm(`triangle.stroked.t`)],
    [​▽], [#sm(`triangle.stroked.b`)],
    [​▷], [#sm(`triangle.stroked.r`)],
    [​◁], [#sm(`triangle.stroked.l`)],
    [​◺], [#sm(`triangle.stroked.bl`)],
    [​◿], [#sm(`triangle.stroked.br`)],
    [​◸], [#sm(`triangle.stroked.tl`)],
    [​◹], [#sm(`triangle.stroked.tr`)],
    [​▵], [#sm(`triangle.stroked.small.t`)],
    [​▿], [#sm(`triangle.stroked.small.b`)],
    [​▹], [#sm(`triangle.stroked.small.r`)],
    [​◃], [#sm(`triangle.stroked.small.l`)],
    [​🛆], [#sm(`triangle.stroked.rounded`)],
    [​⟁], [#sm(`triangle.stroked.nested`)],
    [​◬], [#sm(`triangle.stroked.dot`)],
    [​▲], [#sm(`triangle.filled.t`)],
    [​▼], [#sm(`triangle.filled.b`)],
    [​▶︎], [#sm(`triangle.filled.r`)],
    [​◀︎], [#sm(`triangle.filled.l`)],
    [​◣], [#sm(`triangle.filled.bl`)],
    [​◢], [#sm(`triangle.filled.br`)],
    [​◤], [#sm(`triangle.filled.tl`)],
    [​◥], [#sm(`triangle.filled.tr`)],
    [​▴], [#sm(`triangle.filled.small.t`)],
    [​▾], [#sm(`triangle.filled.small.b`)],
    [​▸], [#sm(`triangle.filled.small.r`)],
    [​◂], [#sm(`triangle.filled.small.l`)],
    [​\_], [#sm(`underscore`)],
    [​∪], [#sm(`union`)],
    [​∪︀], [#sm(`union.serif`)],
    [​⊌], [#sm(`union.arrow`)],
    [​⋃], [#sm(`union.big`)],
    [​⊍], [#sm(`union.dot`)],
    [​⨃], [#sm(`union.dot.big`)],
    [​⋓], [#sm(`union.double`)],
    [​⩁], [#sm(`union.minus`)],
    [​⩅], [#sm(`union.or`)],
    [​⊎], [#sm(`union.plus`)],
    [​⨄], [#sm(`union.plus.big`)],
    [​⊔], [#sm(`union.sq`)],
    [​⊔︀], [#sm(`union.sq.serif`)],
    [​⨆], [#sm(`union.sq.big`)],
    [​⩏], [#sm(`union.sq.double`)],
    [​υ], [#sm(`upsilon`)],
    [​⛢], [#sm(`uranus`)],
    [​♅], [#sm(`uranus.alt`)],
    [​♀︎], [#sm(`venus`)],
    [​∖], [#sm(`without`)],
    [​wjoin], [#sm(`wj`)],
    [​₩], [#sm(`won`)],
    [​≀], [#sm(`wreath`)],
    [​ξ], [#sm(`xi`)],
    [​⊕], [#sm(`xor`)],
    [​⨁], [#sm(`xor.big`)],
    [​¥], [#sm(`yen`)],
    [​¥], [#sm(`yuan`)],
    [​0︎], [#sm(`zero`)],
    [​0︀], [#sm(`zero.slashed`)],
    [​ζ], [#sm(`zeta`)],
    [zwj], [#sm(`zwj`)],
    [zwnj], [#sm(`zwnj`)],
    [zwsp], [#sm(`zws`)],
  )
))

=== Emoji
<emoji_symbols>

Named emojis.

For example, `#``emoji``.``face` produces the 😀 emoji. If you frequently use certain emojis, you can also import them from the `emoji` module (`#``import`` emoji: face`) to use them without the `emoji.` prefix.

#text(font: "Segoe UI Emoji", grid(
  align: left, columns: (24pt,1fr,24pt,1fr,24pt,1fr,),
  fill: (rgb("#f2f7f020"), rgb("#f2f7f060")),
  inset: (x: 0.025em, y: 0.38em),
  ..(
    [​🔠], [#sm(`ABCD`)],
    [​🅰️], [#sm(`a`)],
    [​🆎], [#sm(`ab`)],
    [​🧮], [#sm(`abacus`)],
    [​🔤], [#sm(`abc`)],
    [​🔡], [#sm(`abcd`)],
    [​🪗], [#sm(`accordion`)],
    [​⚕️], [#sm(`aesculapius`)],
    [​✈️], [#sm(`airplane`)],
    [​🛬], [#sm(`airplane.landing`)],
    [​🛩️], [#sm(`airplane.small`)],
    [​🛫], [#sm(`airplane.takeoff`)],
    [​⚗️], [#sm(`alembic`)],
    [​👽️], [#sm(`alien`)],
    [​👾], [#sm(`alien.monster`)],
    [​🚑️], [#sm(`ambulance`)],
    [​🏺], [#sm(`amphora`)],
    [​⚓️], [#sm(`anchor`)],
    [​💢], [#sm(`anger`)],
    [​🐜], [#sm(`ant`)],
    [​🍏], [#sm(`apple.green`)],
    [​🍎], [#sm(`apple.red`)],
    [​🦾], [#sm(`arm.mech`)],
    [​💪], [#sm(`arm.muscle`)],
    [​🤳], [#sm(`arm.selfie`)],
    [​➡️], [#sm(`arrow.r.filled`)],
    [​↪️], [#sm(`arrow.r.hook`)],
    [​🔜], [#sm(`arrow.r.soon`)],
    [​⬅️], [#sm(`arrow.l.filled`)],
    [​↩️], [#sm(`arrow.l.hook`)],
    [​🔙], [#sm(`arrow.l.back`)],
    [​🔚], [#sm(`arrow.l.end`)],
    [​⬆️], [#sm(`arrow.t.filled`)],
    [​⤴️], [#sm(`arrow.t.curve`)],
    [​🔝], [#sm(`arrow.t.top`)],
    [​⬇️], [#sm(`arrow.b.filled`)],
    [​⤵️], [#sm(`arrow.b.curve`)],
    [​↔️], [#sm(`arrow.l.r`)],
    [​🔛], [#sm(`arrow.l.r.on`)],
    [​↕️], [#sm(`arrow.t.b`)],
    [​↙️], [#sm(`arrow.bl`)],
    [​↘️], [#sm(`arrow.br`)],
    [​↖️], [#sm(`arrow.tl`)],
    [​↗️], [#sm(`arrow.tr`)],
    [​🔄], [#sm(`arrows.cycle`)],
    [\*️], [#sm(`ast`)],
    [​✳️], [#sm(`ast.box`)],
    [​🏧], [#sm(`atm`)],
    [​⚛️], [#sm(`atom`)],
    [​🍆], [#sm(`aubergine`)],
    [​🥑], [#sm(`avocado`)],
    [​🪓], [#sm(`axe`)],
    [​🅱️], [#sm(`b`)],
    [​👶], [#sm(`baby`)],
    [​👼], [#sm(`baby.angel`)],
    [​🚼️], [#sm(`baby.box`)],
    [​🍼], [#sm(`babybottle`)],
    [​🎒], [#sm(`backpack`)],
    [​🥓], [#sm(`bacon`)],
    [​🦡], [#sm(`badger`)],
    [​🏸], [#sm(`badminton`)],
    [​🥯], [#sm(`bagel`)],
    [​🛄], [#sm(`baggageclaim`)],
    [​🥖], [#sm(`baguette`)],
    [​🎈], [#sm(`balloon`)],
    [​☑️], [#sm(`ballot.check`)],
    [​🗳️], [#sm(`ballotbox`)],
    [​🍌], [#sm(`banana`)],
    [​🪕], [#sm(`banjo`)],
    [​🏦], [#sm(`bank`)],
    [​💈], [#sm(`barberpole`)],
    [​⚾️], [#sm(`baseball`)],
    [​🧢], [#sm(`basecap`)],
    [​🧺], [#sm(`basket`)],
    [​⛹️], [#sm(`basketball`)],
    [​🏀], [#sm(`basketball.ball`)],
    [​🦇], [#sm(`bat`)],
    [​🛀], [#sm(`bathtub`)],
    [​🛁], [#sm(`bathtub.foam`)],
    [​🔋], [#sm(`battery`)],
    [​🪫], [#sm(`battery.low`)],
    [​🏝️], [#sm(`beach.palm`)],
    [​🏖️], [#sm(`beach.umbrella`)],
    [​📿], [#sm(`beads`)],
    [​🫘], [#sm(`beans`)],
    [​🐻], [#sm(`bear`)],
    [​🦫], [#sm(`beaver`)],
    [​🛏️], [#sm(`bed`)],
    [​🛌], [#sm(`bed.person`)],
    [​🐝], [#sm(`bee`)],
    [​🍺], [#sm(`beer`)],
    [​🍻], [#sm(`beer.clink`)],
    [​🫜], [#sm(`beet`)],
    [​🪲], [#sm(`beetle`)],
    [​🐞], [#sm(`beetle.lady`)],
    [​🔔], [#sm(`bell`)],
    [​🛎️], [#sm(`bell.ding`)],
    [​🔕], [#sm(`bell.not`)],
    [​🍱], [#sm(`bento`)],
    [​🚴], [#sm(`bicyclist`)],
    [​🚵], [#sm(`bicyclist.mountain`)],
    [​🫈], [#sm(`bigfoot`)],
    [​🚲️], [#sm(`bike`)],
    [​🚳], [#sm(`bike.not`)],
    [​👙], [#sm(`bikini`)],
    [​🎱], [#sm(`billiards`)],
    [​🗑️], [#sm(`bin`)],
    [​☣️], [#sm(`biohazard`)],
    [​🐦️], [#sm(`bird`)],
    [​🦬], [#sm(`bison`)],
    [​🩸], [#sm(`blood`)],
    [​👚], [#sm(`blouse`)],
    [​🐡], [#sm(`blowfish`)],
    [​🫐], [#sm(`blueberries`)],
    [​🐗], [#sm(`boar`)],
    [​⛵️], [#sm(`boat.sail`)],
    [​🚣], [#sm(`boat.row`)],
    [​🛥️], [#sm(`boat.motor`)],
    [​🚤], [#sm(`boat.speed`)],
    [​🛶], [#sm(`boat.canoe`)],
    [​🔩], [#sm(`bolt`)],
    [​💣️], [#sm(`bomb`)],
    [​🦴], [#sm(`bone`)],
    [​📕], [#sm(`book.red`)],
    [​📘], [#sm(`book.blue`)],
    [​📗], [#sm(`book.green`)],
    [​📙], [#sm(`book.orange`)],
    [​📒], [#sm(`book.spiral`)],
    [​📖], [#sm(`book.open`)],
    [​🔖], [#sm(`bookmark`)],
    [​📚️], [#sm(`books`)],
    [​🪃], [#sm(`boomerang`)],
    [​🛂], [#sm(`bordercontrol`)],
    [​💐], [#sm(`bouquet`)],
    [​🏹], [#sm(`bow`)],
    [​🥣], [#sm(`bowl.spoon`)],
    [​🍜], [#sm(`bowl.steam`)],
    [​🎳], [#sm(`bowling`)],
    [​🥊], [#sm(`boxing`)],
    [​👦], [#sm(`boy`)],
    [​🧠], [#sm(`brain`)],
    [​🍞], [#sm(`bread`)],
    [​🧱], [#sm(`brick`)],
    [​👰], [#sm(`bride`)],
    [​🌁], [#sm(`bridge.fog`)],
    [​🌉], [#sm(`bridge.night`)],
    [​💼], [#sm(`briefcase`)],
    [​🩲], [#sm(`briefs`)],
    [​🔆], [#sm(`brightness.high`)],
    [​🔅], [#sm(`brightness.low`)],
    [​🥦], [#sm(`broccoli`)],
    [​🧹], [#sm(`broom`)],
    [​🖌️], [#sm(`brush`)],
    [​💬], [#sm(`bubble.speech.r`)],
    [​🗨️], [#sm(`bubble.speech.l`)],
    [​💭], [#sm(`bubble.thought`)],
    [​🗯️], [#sm(`bubble.anger.r`)],
    [​🫧], [#sm(`bubbles`)],
    [​🧋], [#sm(`bubbletea`)],
    [​🪣], [#sm(`bucket`)],
    [​🐃], [#sm(`buffalo.water`)],
    [​🐛], [#sm(`bug`)],
    [​👷], [#sm(`builder`)],
    [​🍔], [#sm(`burger`)],
    [​🌯], [#sm(`burrito`)],
    [​🚌], [#sm(`bus`)],
    [​🚍️], [#sm(`bus.front`)],
    [​🚐], [#sm(`bus.small`)],
    [​🚏], [#sm(`bus.stop`)],
    [​🚎], [#sm(`bus.trolley`)],
    [​🧈], [#sm(`butter`)],
    [​🦋], [#sm(`butterfly`)],
    [​🔲], [#sm(`button`)],
    [​🔳], [#sm(`button.alt`)],
    [​🔘], [#sm(`button.radio`)],
    [​🗄️], [#sm(`cabinet.file`)],
    [​🚠], [#sm(`cablecar`)],
    [​🚡], [#sm(`cablecar.small`)],
    [​🌵], [#sm(`cactus`)],
    [​🎂], [#sm(`cake`)],
    [​🍥], [#sm(`cake.fish`)],
    [​🥮], [#sm(`cake.moon`)],
    [​🍰], [#sm(`cake.slice`)],
    [​📅], [#sm(`calendar`)],
    [​🗓️], [#sm(`calendar.spiral`)],
    [​📆], [#sm(`calendar.tearoff`)],
    [​🐫], [#sm(`camel`)],
    [​🐪], [#sm(`camel.dromedar`)],
    [​📷️], [#sm(`camera`)],
    [​📸], [#sm(`camera.flash`)],
    [​🎥], [#sm(`camera.movie`)],
    [​🎦], [#sm(`camera.movie.box`)],
    [​📹️], [#sm(`camera.video`)],
    [​🏕️], [#sm(`camping`)],
    [​🥫], [#sm(`can`)],
    [​🕯️], [#sm(`candle`)],
    [​🍬], [#sm(`candy`)],
    [​🦯], [#sm(`cane`)],
    [​🚗], [#sm(`car`)],
    [​🚘️], [#sm(`car.front`)],
    [​🛻], [#sm(`car.pickup`)],
    [​🚓], [#sm(`car.police`)],
    [​🚔️], [#sm(`car.police.front`)],
    [​🏎️], [#sm(`car.racing`)],
    [​🛺], [#sm(`car.rickshaw`)],
    [​🚙], [#sm(`car.suv`)],
    [​💳️], [#sm(`card.credit`)],
    [​🪪], [#sm(`card.id`)],
    [​📇], [#sm(`cardindex`)],
    [​🥕], [#sm(`carrot`)],
    [​🛒], [#sm(`cart`)],
    [​📼], [#sm(`cassette`)],
    [​🏰], [#sm(`castle.eu`)],
    [​🏯], [#sm(`castle.jp`)],
    [​🐈️], [#sm(`cat`)],
    [​🐱], [#sm(`cat.face`)],
    [​😾], [#sm(`cat.face.angry`)],
    [​😿], [#sm(`cat.face.cry`)],
    [​😻], [#sm(`cat.face.heart`)],
    [​😹], [#sm(`cat.face.joy`)],
    [​😽], [#sm(`cat.face.kiss`)],
    [​😸], [#sm(`cat.face.laugh`)],
    [​🙀], [#sm(`cat.face.shock`)],
    [​😺], [#sm(`cat.face.smile`)],
    [​😼], [#sm(`cat.face.smirk`)],
    [​🔗], [#sm(`chain`)],
    [​⛓️], [#sm(`chains`)],
    [​🪑], [#sm(`chair`)],
    [​🍾], [#sm(`champagne`)],
    [​📊], [#sm(`chart.bar`)],
    [​📈], [#sm(`chart.up`)],
    [​📉], [#sm(`chart.down`)],
    [​💹], [#sm(`chart.yen.up`)],
    [​✔️], [#sm(`checkmark.heavy`)],
    [​✅️], [#sm(`checkmark.box`)],
    [​🧀], [#sm(`cheese`)],
    [​🍒], [#sm(`cherries`)],
    [​♟️], [#sm(`chess`)],
    [​🌰], [#sm(`chestnut`)],
    [​🐔], [#sm(`chicken`)],
    [​🐥], [#sm(`chicken.baby`)],
    [​🐣], [#sm(`chicken.baby.egg`)],
    [​🐤], [#sm(`chicken.baby.head`)],
    [​🍗], [#sm(`chicken.leg`)],
    [​🐓], [#sm(`chicken.male`)],
    [​🧒], [#sm(`child`)],
    [​🐿️], [#sm(`chipmunk`)],
    [​🍫], [#sm(`chocolate`)],
    [​🥢], [#sm(`chopsticks`)],
    [​⛪️], [#sm(`church`)],
    [​💒], [#sm(`church.love`)],
    [​🚬], [#sm(`cigarette`)],
    [​🚭️], [#sm(`cigarette.not`)],
    [​⚫️], [#sm(`circle.black`)],
    [​🔵], [#sm(`circle.blue`)],
    [​🟤], [#sm(`circle.brown`)],
    [​🟢], [#sm(`circle.green`)],
    [​🟠], [#sm(`circle.orange`)],
    [​🟣], [#sm(`circle.purple`)],
    [​⚪️], [#sm(`circle.white`)],
    [​🔴], [#sm(`circle.red`)],
    [​🟡], [#sm(`circle.yellow`)],
    [​⭕️], [#sm(`circle.stroked`)],
    [​🎪], [#sm(`circus`)],
    [​🏙️], [#sm(`city`)],
    [​🌆], [#sm(`city.dusk`)],
    [​🌃], [#sm(`city.night`)],
    [​🌇], [#sm(`city.sunset`)],
    [​🆑], [#sm(`cl`)],
    [​🗜️], [#sm(`clamp`)],
    [​🎬️], [#sm(`clapperboard`)],
    [​🧗], [#sm(`climbing`)],
    [​📎], [#sm(`clip`)],
    [​📋️], [#sm(`clipboard`)],
    [​🖇️], [#sm(`clips`)],
    [​🕐️], [#sm(`clock.one`)],
    [​🕜️], [#sm(`clock.one.thirty`)],
    [​🕑️], [#sm(`clock.two`)],
    [​🕝️], [#sm(`clock.two.thirty`)],
    [​🕒️], [#sm(`clock.three`)],
    [​🕞️], [#sm(`clock.three.thirty`)],
    [​🕓️], [#sm(`clock.four`)],
    [​🕟️], [#sm(`clock.four.thirty`)],
    [​🕔️], [#sm(`clock.five`)],
    [​🕠️], [#sm(`clock.five.thirty`)],
    [​🕕️], [#sm(`clock.six`)],
    [​🕡️], [#sm(`clock.six.thirty`)],
    [​🕖️], [#sm(`clock.seven`)],
    [​🕢️], [#sm(`clock.seven.thirty`)],
    [​🕗️], [#sm(`clock.eight`)],
    [​🕣️], [#sm(`clock.eight.thirty`)],
    [​🕘️], [#sm(`clock.nine`)],
    [​🕤️], [#sm(`clock.nine.thirty`)],
    [​🕙️], [#sm(`clock.ten`)],
    [​🕥️], [#sm(`clock.ten.thirty`)],
    [​🕚️], [#sm(`clock.eleven`)],
    [​🕦️], [#sm(`clock.eleven.thirty`)],
    [​🕛️], [#sm(`clock.twelve`)],
    [​🕧️], [#sm(`clock.twelve.thirty`)],
    [​⏰️], [#sm(`clock.alarm`)],
    [​🕰️], [#sm(`clock.old`)],
    [​⏲️], [#sm(`clock.timer`)],
    [​☁️], [#sm(`cloud`)],
    [​💨], [#sm(`cloud.dust`)],
    [​🌧️], [#sm(`cloud.rain`)],
    [​🌨️], [#sm(`cloud.snow`)],
    [​⛈️], [#sm(`cloud.storm`)],
    [​⛅️], [#sm(`cloud.sun`)],
    [​🌥️], [#sm(`cloud.sun.hidden`)],
    [​🌦️], [#sm(`cloud.sun.rain`)],
    [​🌩️], [#sm(`cloud.thunder`)],
    [​🧥], [#sm(`coat`)],
    [​🥼], [#sm(`coat.lab`)],
    [​🪳], [#sm(`cockroach`)],
    [​🍸️], [#sm(`cocktail.martini`)],
    [​🍹], [#sm(`cocktail.tropical`)],
    [​🥥], [#sm(`coconut`)],
    [​☕️], [#sm(`coffee`)],
    [​⚰️], [#sm(`coffin`)],
    [​🪙], [#sm(`coin`)],
    [​☄️], [#sm(`comet`)],
    [​🧭], [#sm(`compass`)],
    [​🖥️], [#sm(`computer`)],
    [​🖱️], [#sm(`computermouse`)],
    [​🎊], [#sm(`confetti`)],
    [​🚧], [#sm(`construction`)],
    [​🎮️], [#sm(`controller`)],
    [​🍪], [#sm(`cookie`)],
    [​🥠], [#sm(`cookie.fortune`)],
    [​🍳], [#sm(`cooking`)],
    [​🆒], [#sm(`cool`)],
    [​©️], [#sm(`copyright`)],
    [​🪸], [#sm(`coral`)],
    [​🌽], [#sm(`corn`)],
    [​🛋️], [#sm(`couch`)],
    [​💑], [#sm(`couple`)],
    [​🐄], [#sm(`cow`)],
    [​🐮], [#sm(`cow.face`)],
    [​🦀], [#sm(`crab`)],
    [​🏗️], [#sm(`crane`)],
    [​🖍️], [#sm(`crayon`)],
    [​🦗], [#sm(`cricket`)],
    [​🏏], [#sm(`cricketbat`)],
    [​🐊], [#sm(`crocodile`)],
    [​🥐], [#sm(`croissant`)],
    [​❌️], [#sm(`crossmark`)],
    [​❎️], [#sm(`crossmark.box`)],
    [​👑], [#sm(`crown`)],
    [​🩼], [#sm(`crutch`)],
    [​🔮], [#sm(`crystal`)],
    [​🥒], [#sm(`cucumber`)],
    [​🥤], [#sm(`cup.straw`)],
    [​🧁], [#sm(`cupcake`)],
    [​🥌], [#sm(`curling`)],
    [​🍛], [#sm(`curry`)],
    [​🍮], [#sm(`custard`)],
    [​🛃], [#sm(`customs`)],
    [​🍴], [#sm(`cutlery`)],
    [​🌀], [#sm(`cyclone`)],
    [​🧑‍🩰], [#sm(`dancing.ballet`)],
    [​🕺], [#sm(`dancing.man`)],
    [​💃], [#sm(`dancing.woman`)],
    [​👯], [#sm(`dancing.bunny`)],
    [​👯‍♂], [#sm(`dancing.bunny.men`)],
    [​👯‍♀], [#sm(`dancing.bunny.women`)],
    [​🎯], [#sm(`darts`)],
    [​〰️], [#sm(`dash.wave.double`)],
    [​🦌], [#sm(`deer`)],
    [​🏜️], [#sm(`desert`)],
    [​🕵️], [#sm(`detective`)],
    [​🔷], [#sm(`diamond.blue`)],
    [​🔹], [#sm(`diamond.blue.small`)],
    [​🔶], [#sm(`diamond.orange`)],
    [​🔸], [#sm(`diamond.orange.small`)],
    [​💠], [#sm(`diamond.dot`)],
    [​🎲], [#sm(`die`)],
    [​🦕], [#sm(`dino.pod`)],
    [​🦖], [#sm(`dino.rex`)],
    [​💿️], [#sm(`disc.cd`)],
    [​📀], [#sm(`disc.dvd`)],
    [​💽], [#sm(`disc.mini`)],
    [​🪩], [#sm(`discoball`)],
    [​🤿], [#sm(`diving`)],
    [​🦤], [#sm(`dodo`)],
    [​🐕️], [#sm(`dog`)],
    [​🐶], [#sm(`dog.face`)],
    [​🦮], [#sm(`dog.guide`)],
    [​🐩], [#sm(`dog.poodle`)],
    [​💲], [#sm(`dollar`)],
    [​🐬], [#sm(`dolphin`)],
    [​🫏], [#sm(`donkey`)],
    [​🍩], [#sm(`donut`)],
    [​🚪], [#sm(`door`)],
    [​🕊️], [#sm(`dove.peace`)],
    [​🐉], [#sm(`dragon`)],
    [​🐲], [#sm(`dragon.face`)],
    [​👗], [#sm(`dress`)],
    [​👘], [#sm(`dress.kimono`)],
    [​🥻], [#sm(`dress.sari`)],
    [​💧], [#sm(`drop`)],
    [​💦], [#sm(`drops`)],
    [​🥁], [#sm(`drum`)],
    [​🪘], [#sm(`drum.big`)],
    [​🦆], [#sm(`duck`)],
    [​🥟], [#sm(`dumpling`)],
    [​🦅], [#sm(`eagle`)],
    [​👂️], [#sm(`ear`)],
    [​🦻], [#sm(`ear.aid`)],
    [​🥚], [#sm(`egg`)],
    [​🔞], [#sm(`eighteen.not`)],
    [​🐘], [#sm(`elephant`)],
    [​🛗], [#sm(`elevator`)],
    [​🧝], [#sm(`elf`)],
    [​📧], [#sm(`email`)],
    [​❗️], [#sm(`excl`)],
    [​❕️], [#sm(`excl.white`)],
    [​‼️], [#sm(`excl.double`)],
    [​⁉️], [#sm(`excl.quest`)],
    [​💥], [#sm(`explosion`)],
    [​🧯], [#sm(`extinguisher`)],
    [​👁️], [#sm(`eye`)],
    [​👀], [#sm(`eyes`)],
    [​😀], [#sm(`face.grin`)],
    [​😠], [#sm(`face.angry`)],
    [​😡], [#sm(`face.angry.red`)],
    [​😧], [#sm(`face.anguish`)],
    [​😲], [#sm(`face.astonish`)],
    [​🤕], [#sm(`face.bandage`)],
    [​😁], [#sm(`face.beam`)],
    [​😶], [#sm(`face.blank`)],
    [​🤡], [#sm(`face.clown`)],
    [​🥶], [#sm(`face.cold`)],
    [​😦], [#sm(`face.concern`)],
    [​😎], [#sm(`face.cool`)],
    [​🤭], [#sm(`face.cover`)],
    [​🤠], [#sm(`face.cowboy`)],
    [​😭], [#sm(`face.cry`)],
    [​😈], [#sm(`face.devil.smile`)],
    [​👿], [#sm(`face.devil.frown`)],
    [​🫤], [#sm(`face.diagonal`)],
    [​🥸], [#sm(`face.disguise`)],
    [​🫪], [#sm(`face.distorted`)],
    [​😫], [#sm(`face.distress`)],
    [​😵], [#sm(`face.dizzy`)],
    [​🫥], [#sm(`face.dotted`)],
    [​😞], [#sm(`face.down`)],
    [​😓], [#sm(`face.down.sweat`)],
    [​🤤], [#sm(`face.drool`)],
    [​🤯], [#sm(`face.explode`)],
    [​🙄], [#sm(`face.eyeroll`)],
    [​☺️], [#sm(`face.friendly`)],
    [​😨], [#sm(`face.fear`)],
    [​😰], [#sm(`face.fear.sweat`)],
    [​🤒], [#sm(`face.fever`)],
    [​😳], [#sm(`face.flush`)],
    [​☹️], [#sm(`face.frown`)],
    [​🙁], [#sm(`face.frown.slight`)],
    [​😣], [#sm(`face.frust`)],
    [​🤪], [#sm(`face.goofy`)],
    [​😇], [#sm(`face.halo`)],
    [​😊], [#sm(`face.happy`)],
    [​😍], [#sm(`face.heart`)],
    [​🥰], [#sm(`face.hearts`)],
    [​🥵], [#sm(`face.heat`)],
    [​🤗], [#sm(`face.hug`)],
    [​🙃], [#sm(`face.inv`)],
    [​😂], [#sm(`face.joy`)],
    [​😗], [#sm(`face.kiss`)],
    [​😙], [#sm(`face.kiss.smile`)],
    [​😘], [#sm(`face.kiss.heart`)],
    [​😚], [#sm(`face.kiss.blush`)],
    [​😋], [#sm(`face.lick`)],
    [​🤥], [#sm(`face.lie`)],
    [​😷], [#sm(`face.mask`)],
    [​😒], [#sm(`face.meh`)],
    [​🫠], [#sm(`face.melt`)],
    [​🤑], [#sm(`face.money`)],
    [​🧐], [#sm(`face.monocle`)],
    [​🤢], [#sm(`face.nausea`)],
    [​🤓], [#sm(`face.nerd`)],
    [​😐️], [#sm(`face.neutral`)],
    [​😃], [#sm(`face.open`)],
    [​🥳], [#sm(`face.party`)],
    [​🫣], [#sm(`face.peek`)],
    [​🥺], [#sm(`face.plead`)],
    [​😌], [#sm(`face.relief`)],
    [​🤣], [#sm(`face.rofl`)],
    [​😔], [#sm(`face.sad`)],
    [​🫡], [#sm(`face.salute`)],
    [​🫨], [#sm(`face.shaking`)],
    [​😱], [#sm(`face.shock`)],
    [​🤫], [#sm(`face.shush`)],
    [​🤨], [#sm(`face.skeptic`)],
    [​😴], [#sm(`face.sleep`)],
    [​😪], [#sm(`face.sleepy`)],
    [​😄], [#sm(`face.smile`)],
    [​🙂], [#sm(`face.smile.slight`)],
    [​😅], [#sm(`face.smile.sweat`)],
    [​🥲], [#sm(`face.smile.tear`)],
    [​😏], [#sm(`face.smirk`)],
    [​🤧], [#sm(`face.sneeze`)],
    [​🫢], [#sm(`face.speak.not`)],
    [​😆], [#sm(`face.squint`)],
    [​🤩], [#sm(`face.stars`)],
    [​😑], [#sm(`face.straight`)],
    [​😖], [#sm(`face.suffer`)],
    [​😯], [#sm(`face.surprise`)],
    [​🤬], [#sm(`face.symbols`)],
    [​😢], [#sm(`face.tear`)],
    [​😥], [#sm(`face.tear.relief`)],
    [​🥹], [#sm(`face.tear.withheld`)],
    [​😬], [#sm(`face.teeth`)],
    [​🤔], [#sm(`face.think`)],
    [​🫩], [#sm(`face.tired`)],
    [​😛], [#sm(`face.tongue`)],
    [​😝], [#sm(`face.tongue.squint`)],
    [​😜], [#sm(`face.tongue.wink`)],
    [​😤], [#sm(`face.triumph`)],
    [​😕], [#sm(`face.unhappy`)],
    [​🤮], [#sm(`face.vomit`)],
    [​😩], [#sm(`face.weary`)],
    [​😉], [#sm(`face.wink`)],
    [​🥴], [#sm(`face.woozy`)],
    [​😟], [#sm(`face.worry`)],
    [​😮], [#sm(`face.wow`)],
    [​🥱], [#sm(`face.yawn`)],
    [​🤐], [#sm(`face.zip`)],
    [​🏭️], [#sm(`factory`)],
    [​🧚], [#sm(`fairy`)],
    [​✝️], [#sm(`faith.christ`)],
    [​☸️], [#sm(`faith.dharma`)],
    [​🪯], [#sm(`faith.khanda`)],
    [​☪️], [#sm(`faith.islam`)],
    [​✡️], [#sm(`faith.judaism`)],
    [​🕎], [#sm(`faith.menorah`)],
    [​🕉️], [#sm(`faith.om`)],
    [​☦️], [#sm(`faith.orthodox`)],
    [​☮️], [#sm(`faith.peace`)],
    [​🔯], [#sm(`faith.star.dot`)],
    [​🛐], [#sm(`faith.worship`)],
    [​☯️], [#sm(`faith.yinyang`)],
    [​🧆], [#sm(`falafel`)],
    [​👪️], [#sm(`family`)],
    [​📠], [#sm(`fax`)],
    [​🪶], [#sm(`feather`)],
    [​🤱], [#sm(`feeding.breast`)],
    [​🤺], [#sm(`fencing`)],
    [​🎡], [#sm(`ferriswheel`)],
    [​🫯], [#sm(`fightcloud`)],
    [​🗃️], [#sm(`filebox`)],
    [​🗂️], [#sm(`filedividers`)],
    [​🎞️], [#sm(`film`)],
    [​👉️], [#sm(`finger.r`)],
    [​👈️], [#sm(`finger.l`)],
    [​👆️], [#sm(`finger.t`)],
    [​☝️], [#sm(`finger.t.alt`)],
    [​👇️], [#sm(`finger.b`)],
    [​🫵], [#sm(`finger.front`)],
    [​🖕], [#sm(`finger.m`)],
    [​🫆], [#sm(`fingerprint`)],
    [​🤞], [#sm(`fingers.cross`)],
    [​🤌], [#sm(`fingers.pinch`)],
    [​🫰], [#sm(`fingers.snap`)],
    [​🔥], [#sm(`fire`)],
    [​🧨], [#sm(`firecracker`)],
    [​🚒], [#sm(`fireengine`)],
    [​🎆], [#sm(`fireworks`)],
    [​🐟️], [#sm(`fish`)],
    [​🐠], [#sm(`fish.tropical`)],
    [​🎣], [#sm(`fishing`)],
    [​👊], [#sm(`fist.front`)],
    [​🤜], [#sm(`fist.r`)],
    [​🤛], [#sm(`fist.l`)],
    [​✊️], [#sm(`fist.raised`)],
    [​🏴], [#sm(`flag.black`)],
    [​🏳️], [#sm(`flag.white`)],
    [​🏁], [#sm(`flag.goal`)],
    [​⛳️], [#sm(`flag.golf`)],
    [​🚩], [#sm(`flag.red`)],
    [​🎌], [#sm(`flags.jp.crossed`)],
    [​🦩], [#sm(`flamingo`)],
    [​🔦], [#sm(`flashlight`)],
    [​🫓], [#sm(`flatbread`)],
    [​⚜️], [#sm(`fleur`)],
    [​💾], [#sm(`floppy`)],
    [​🌺], [#sm(`flower.hibiscus`)],
    [​🪻], [#sm(`flower.hyacinth`)],
    [​🪷], [#sm(`flower.lotus`)],
    [​🌸], [#sm(`flower.pink`)],
    [​🌹], [#sm(`flower.rose`)],
    [​🌻], [#sm(`flower.sun`)],
    [​🌷], [#sm(`flower.tulip`)],
    [​💮], [#sm(`flower.white`)],
    [​🥀], [#sm(`flower.wilted`)],
    [​🌼], [#sm(`flower.yellow`)],
    [​🪈], [#sm(`flute`)],
    [​🪰], [#sm(`fly`)],
    [​🌫️], [#sm(`fog`)],
    [​📁], [#sm(`folder`)],
    [​📂], [#sm(`folder.open`)],
    [​🫕], [#sm(`fondue`)],
    [​🦶], [#sm(`foot`)],
    [​⚽️], [#sm(`football`)],
    [​🏈], [#sm(`football.am`)],
    [​💱], [#sm(`forex`)],
    [​⛲️], [#sm(`fountain`)],
    [​🦊], [#sm(`fox`)],
    [​🆓], [#sm(`free`)],
    [​🍟], [#sm(`fries`)],
    [​🥏], [#sm(`frisbee`)],
    [​🐸], [#sm(`frog.face`)],
    [​⛽️], [#sm(`fuelpump`)],
    [​🈷️], [#sm(`gachi`)],
    [​🧄], [#sm(`garlic`)],
    [​⚙️], [#sm(`gear`)],
    [​💎], [#sm(`gem`)],
    [​🧞], [#sm(`genie`)],
    [​👻], [#sm(`ghost`)],
    [​🫚], [#sm(`ginger`)],
    [​🦒], [#sm(`giraffe`)],
    [​👧], [#sm(`girl`)],
    [​🥂], [#sm(`glass.clink`)],
    [​🥛], [#sm(`glass.milk`)],
    [​🫗], [#sm(`glass.pour`)],
    [​🥃], [#sm(`glass.tumbler`)],
    [​👓️], [#sm(`glasses`)],
    [​🕶️], [#sm(`glasses.sun`)],
    [​🌎️], [#sm(`globe.am`)],
    [​🌏️], [#sm(`globe.as.au`)],
    [​🌍️], [#sm(`globe.eu.af`)],
    [​🌐], [#sm(`globe.meridian`)],
    [​🧤], [#sm(`gloves`)],
    [​🈴], [#sm(`go`)],
    [​🥅], [#sm(`goal`)],
    [​🐐], [#sm(`goat`)],
    [​🥽], [#sm(`goggles`)],
    [​🏌️], [#sm(`golfing`)],
    [​🪿], [#sm(`goose`)],
    [​🦍], [#sm(`gorilla`)],
    [​🍇], [#sm(`grapes`)],
    [​💂], [#sm(`guard.man`)],
    [​🎸], [#sm(`guitar`)],
    [​🤸], [#sm(`gymnastics`)],
    [​💇], [#sm(`haircut`)],
    [​🪮], [#sm(`hairpick`)],
    [​🔨], [#sm(`hammer`)],
    [​⚒️], [#sm(`hammer.pick`)],
    [​🛠️], [#sm(`hammer.wrench`)],
    [​🪬], [#sm(`hamsa`)],
    [​🐹], [#sm(`hamster.face`)],
    [​✋️], [#sm(`hand.raised`)],
    [​🤚], [#sm(`hand.raised.alt`)],
    [​🫱], [#sm(`hand.r`)],
    [​🫲], [#sm(`hand.l`)],
    [​🫴], [#sm(`hand.t`)],
    [​🫳], [#sm(`hand.b`)],
    [​👌], [#sm(`hand.ok`)],
    [​🤙], [#sm(`hand.call`)],
    [​🤟], [#sm(`hand.love`)],
    [​🖖], [#sm(`hand.part`)],
    [​✌️], [#sm(`hand.peace`)],
    [​🤏], [#sm(`hand.pinch`)],
    [​🫷], [#sm(`hand.pushing.l`)],
    [​🫸], [#sm(`hand.pushing.r`)],
    [​🤘], [#sm(`hand.rock`)],
    [​🖐️], [#sm(`hand.splay`)],
    [​👋], [#sm(`hand.wave`)],
    [​✍️], [#sm(`hand.write`)],
    [​👜], [#sm(`handbag`)],
    [​🤾], [#sm(`handball`)],
    [​🪭], [#sm(`handfan`)],
    [​🧑‍🤝‍🧑], [#sm(`handholding`)],
    [​👬], [#sm(`handholding.man.man`)],
    [​👫], [#sm(`handholding.woman.man`)],
    [​👭], [#sm(`handholding.woman.woman`)],
    [​🙏], [#sm(`hands.folded`)],
    [​🤲], [#sm(`hands.palms`)],
    [​👏], [#sm(`hands.clap`)],
    [​🫶], [#sm(`hands.heart`)],
    [​👐], [#sm(`hands.open`)],
    [​🙌], [#sm(`hands.raised`)],
    [​🤝], [#sm(`hands.shake`)],
    [​🪉], [#sm(`harp`)],
    [​\#️], [#sm(`hash`)],
    [​👒], [#sm(`hat.ribbon`)],
    [​🎩], [#sm(`hat.top`)],
    [​🎧️], [#sm(`headphone`)],
    [​❤️], [#sm(`heart`)],
    [​💘], [#sm(`heart.arrow`)],
    [​💓], [#sm(`heart.beat`)],
    [​🖤], [#sm(`heart.black`)],
    [​💙], [#sm(`heart.blue`)],
    [​💟], [#sm(`heart.box`)],
    [​💔], [#sm(`heart.broken`)],
    [​🤎], [#sm(`heart.brown`)],
    [​💕], [#sm(`heart.double`)],
    [​❣️], [#sm(`heart.excl`)],
    [​🩶], [#sm(`heart.gray`)],
    [​💚], [#sm(`heart.green`)],
    [​💗], [#sm(`heart.grow`)],
    [​🩵], [#sm(`heart.lightblue`)],
    [​🧡], [#sm(`heart.orange`)],
    [​🩷], [#sm(`heart.pink`)],
    [​💜], [#sm(`heart.purple`)],
    [​🫀], [#sm(`heart.real`)],
    [​💞], [#sm(`heart.revolve`)],
    [​💝], [#sm(`heart.ribbon`)],
    [​💖], [#sm(`heart.spark`)],
    [​🤍], [#sm(`heart.white`)],
    [​💛], [#sm(`heart.yellow`)],
    [​🦔], [#sm(`hedgehog`)],
    [​🚁], [#sm(`helicopter`)],
    [​🧬], [#sm(`helix`)],
    [​⛑️], [#sm(`helmet.cross`)],
    [​🪖], [#sm(`helmet.military`)],
    [​㊙️], [#sm(`hi`)],
    [​🦛], [#sm(`hippo`)],
    [​🏑], [#sm(`hockey`)],
    [​🕳️], [#sm(`hole`)],
    [​🍯], [#sm(`honey`)],
    [​🧧], [#sm(`hongbao`)],
    [​🪝], [#sm(`hook`)],
    [​📯], [#sm(`horn.postal`)],
    [​🐎], [#sm(`horse`)],
    [​🎠], [#sm(`horse.carousel`)],
    [​🐴], [#sm(`horse.face`)],
    [​🏇], [#sm(`horse.race`)],
    [​🏥], [#sm(`hospital`)],
    [​🌭], [#sm(`hotdog`)],
    [​🏨], [#sm(`hotel`)],
    [​🏩], [#sm(`hotel.love`)],
    [​♨️], [#sm(`hotspring`)],
    [​⌛️], [#sm(`hourglass`)],
    [​⏳️], [#sm(`hourglass.flow`)],
    [​🏠️], [#sm(`house`)],
    [​🏚️], [#sm(`house.derelict`)],
    [​🏡], [#sm(`house.garden`)],
    [​🏘️], [#sm(`house.multiple`)],
    [​💯], [#sm(`hundred`)],
    [​🛖], [#sm(`hut`)],
    [​🧊], [#sm(`ice`)],
    [​🍨], [#sm(`icecream`)],
    [​🍧], [#sm(`icecream.shaved`)],
    [​🍦], [#sm(`icecream.soft`)],
    [​🏒], [#sm(`icehockey`)],
    [​🆔], [#sm(`id`)],
    [​ℹ️], [#sm(`info`)],
    [​🏮], [#sm(`izakaya`)],
    [​🫙], [#sm(`jar`)],
    [​👖], [#sm(`jeans`)],
    [​🪼], [#sm(`jellyfish`)],
    [​🧩], [#sm(`jigsaw`)],
    [​🕹️], [#sm(`joystick`)],
    [​🤹], [#sm(`juggling`)],
    [​🧃], [#sm(`juice`)],
    [​🉑], [#sm(`ka`)],
    [​🕋], [#sm(`kaaba`)],
    [​🈹], [#sm(`kachi`)],
    [​🎍], [#sm(`kadomatsu`)],
    [​🦘], [#sm(`kangaroo`)],
    [​🈳], [#sm(`kara`)],
    [​🥙], [#sm(`kebab`)],
    [​🔑], [#sm(`key`)],
    [​🗝️], [#sm(`key.old`)],
    [​⌨️], [#sm(`keyboard`)],
    [​💏], [#sm(`kiss`)],
    [​💋], [#sm(`kissmark`)],
    [​🪁], [#sm(`kite`)],
    [​🥝], [#sm(`kiwi`)],
    [​🔪], [#sm(`knife`)],
    [​🗡️], [#sm(`knife.dagger`)],
    [​🪢], [#sm(`knot`)],
    [​🐨], [#sm(`koala`)],
    [​🎏], [#sm(`koinobori`)],
    [​🈁], [#sm(`koko`)],
    [​🈲], [#sm(`kon`)],
    [​🏷️], [#sm(`label`)],
    [​🥍], [#sm(`lacrosse`)],
    [​🪜], [#sm(`ladder`)],
    [​🪔], [#sm(`lamp.diya`)],
    [​🛘], [#sm(`landslide`)],
    [​💻️], [#sm(`laptop`)],
    [​☘️], [#sm(`leaf.clover.three`)],
    [​🍀], [#sm(`leaf.clover.four`)],
    [​🍂], [#sm(`leaf.fall`)],
    [​🌿], [#sm(`leaf.herb`)],
    [​🍁], [#sm(`leaf.maple`)],
    [​🍃], [#sm(`leaf.wind`)],
    [​🛅], [#sm(`leftluggage`)],
    [​🦵], [#sm(`leg`)],
    [​🦿], [#sm(`leg.mech`)],
    [​🍋], [#sm(`lemon`)],
    [​🐆], [#sm(`leopard`)],
    [​💌], [#sm(`letter.love`)],
    [​🗽], [#sm(`liberty`)],
    [​💡], [#sm(`lightbulb`)],
    [​⚡️], [#sm(`lightning`)],
    [​🦁], [#sm(`lion`)],
    [​💄], [#sm(`lipstick`)],
    [​🚮], [#sm(`litter`)],
    [​🚯], [#sm(`litter.not`)],
    [​🦎], [#sm(`lizard`)],
    [​🦙], [#sm(`llama`)],
    [​🦞], [#sm(`lobster`)],
    [​🔒️], [#sm(`lock`)],
    [​🔐], [#sm(`lock.key`)],
    [​🔓️], [#sm(`lock.open`)],
    [​🔏], [#sm(`lock.pen`)],
    [​🍭], [#sm(`lollipop`)],
    [​🧴], [#sm(`lotion`)],
    [​🧳], [#sm(`luggage`)],
    [​🫁], [#sm(`lungs`)],
    [​🧙], [#sm(`mage`)],
    [​🧲], [#sm(`magnet`)],
    [​🔎], [#sm(`magnify.r`)],
    [​🔍️], [#sm(`magnify.l`)],
    [​🀄️], [#sm(`mahjong.dragon.red`)],
    [​✉️], [#sm(`mail`)],
    [​📩], [#sm(`mail.arrow`)],
    [​📪️], [#sm(`mailbox.closed.empty`)],
    [​📫️], [#sm(`mailbox.closed.full`)],
    [​📭️], [#sm(`mailbox.open.empty`)],
    [​📬️], [#sm(`mailbox.open.full`)],
    [​🦣], [#sm(`mammoth`)],
    [​👨], [#sm(`man`)],
    [​🚹️], [#sm(`man.box`)],
    [​🤴], [#sm(`man.crown`)],
    [​👲], [#sm(`man.guapimao`)],
    [​🕴️], [#sm(`man.levitate`)],
    [​👴], [#sm(`man.old`)],
    [​🫃], [#sm(`man.pregnant`)],
    [​👳], [#sm(`man.turban`)],
    [​🤵], [#sm(`man.tuxedo`)],
    [​🥭], [#sm(`mango`)],
    [​🗺️], [#sm(`map.world`)],
    [​🗾], [#sm(`map.jp`)],
    [​🪇], [#sm(`maracas`)],
    [​🥋], [#sm(`martialarts`)],
    [​🎭️], [#sm(`masks`)],
    [​🧉], [#sm(`mate`)],
    [​🪆], [#sm(`matryoshka`)],
    [​🥩], [#sm(`meat`)],
    [​🍖], [#sm(`meat.bone`)],
    [​🥇], [#sm(`medal.first`)],
    [​🥈], [#sm(`medal.second`)],
    [​🥉], [#sm(`medal.third`)],
    [​🏅], [#sm(`medal.sports`)],
    [​🎖️], [#sm(`medal.military`)],
    [​📢], [#sm(`megaphone`)],
    [​📣], [#sm(`megaphone.simple`)],
    [​🍈], [#sm(`melon`)],
    [​🧜], [#sm(`merperson`)],
    [​Ⓜ️], [#sm(`metro`)],
    [​🦠], [#sm(`microbe`)],
    [​🎤], [#sm(`microphone`)],
    [​🎙️], [#sm(`microphone.studio`)],
    [​🔬], [#sm(`microscope`)],
    [​🌌], [#sm(`milkyway`)],
    [​🪞], [#sm(`mirror`)],
    [​🎛️], [#sm(`mixer`)],
    [​💰️], [#sm(`money.bag`)],
    [​💵], [#sm(`money.dollar`)],
    [​💶], [#sm(`money.euro`)],
    [​💷], [#sm(`money.pound`)],
    [​💴], [#sm(`money.yen`)],
    [​💸], [#sm(`money.wings`)],
    [​🐒], [#sm(`monkey`)],
    [​🐵], [#sm(`monkey.face`)],
    [​🙉], [#sm(`monkey.hear.not`)],
    [​🙈], [#sm(`monkey.see.not`)],
    [​🙊], [#sm(`monkey.speak.not`)],
    [​🌙], [#sm(`moon.crescent`)],
    [​🌕️], [#sm(`moon.full`)],
    [​🌝], [#sm(`moon.full.face`)],
    [​🌑], [#sm(`moon.new`)],
    [​🌚], [#sm(`moon.new.face`)],
    [​🌖], [#sm(`moon.wane.one`)],
    [​🌗], [#sm(`moon.wane.two`)],
    [​🌜️], [#sm(`moon.wane.three.face`)],
    [​🌘], [#sm(`moon.wane.three`)],
    [​🌒], [#sm(`moon.wax.one`)],
    [​🌓], [#sm(`moon.wax.two`)],
    [​🌛], [#sm(`moon.wax.two.face`)],
    [​🌔], [#sm(`moon.wax.three`)],
    [​🫎], [#sm(`moose`)],
    [​🎓️], [#sm(`mortarboard`)],
    [​🕌], [#sm(`mosque`)],
    [​🦟], [#sm(`mosquito`)],
    [​🏍️], [#sm(`motorcycle`)],
    [​🛣️], [#sm(`motorway`)],
    [​⛰️], [#sm(`mountain`)],
    [​🗻], [#sm(`mountain.fuji`)],
    [​🏔️], [#sm(`mountain.snow`)],
    [​🌄], [#sm(`mountain.sunrise`)],
    [​🐁], [#sm(`mouse`)],
    [​🐭], [#sm(`mouse.face`)],
    [​🪤], [#sm(`mousetrap`)],
    [​👄], [#sm(`mouth`)],
    [​🫦], [#sm(`mouth.bite`)],
    [​🗿], [#sm(`moyai`)],
    [​🈚️], [#sm(`muryo`)],
    [​🏛️], [#sm(`museum`)],
    [​🍄], [#sm(`mushroom`)],
    [​🎼], [#sm(`musicalscore`)],
    [​💅], [#sm(`nails.polish`)],
    [​📛], [#sm(`namebadge`)],
    [​🧿], [#sm(`nazar`)],
    [​👔], [#sm(`necktie`)],
    [​🪡], [#sm(`needle`)],
    [​🪹], [#sm(`nest.empty`)],
    [​🪺], [#sm(`nest.eggs`)],
    [​🆕], [#sm(`new`)],
    [​📰], [#sm(`newspaper`)],
    [​🗞️], [#sm(`newspaper.rolled`)],
    [​🆖], [#sm(`ng`)],
    [​🎎], [#sm(`ningyo`)],
    [​🥷], [#sm(`ninja`)],
    [​⛔️], [#sm(`noentry`)],
    [​👃], [#sm(`nose`)],
    [​📓], [#sm(`notebook`)],
    [​📔], [#sm(`notebook.deco`)],
    [​🗒️], [#sm(`notepad`)],
    [​🎵], [#sm(`notes`)],
    [​🎶], [#sm(`notes.triple`)],
    [​🔢], [#sm(`numbers`)],
    [​🅾️], [#sm(`o`)],
    [​🐙], [#sm(`octopus`)],
    [​🏢], [#sm(`office`)],
    [​🛢️], [#sm(`oil`)],
    [​🆗], [#sm(`ok`)],
    [​🫒], [#sm(`olive`)],
    [​👹], [#sm(`oni`)],
    [​🧅], [#sm(`onion`)],
    [​🦧], [#sm(`orangutan`)],
    [​🫍], [#sm(`orca`)],
    [​🦦], [#sm(`otter`)],
    [​🦉], [#sm(`owl`)],
    [​🐂], [#sm(`ox`)],
    [​🦪], [#sm(`oyster`)],
    [​📦️], [#sm(`package`)],
    [​🥘], [#sm(`paella`)],
    [​📄], [#sm(`page`)],
    [​📃], [#sm(`page.curl`)],
    [​📝], [#sm(`page.pencil`)],
    [​📟️], [#sm(`pager`)],
    [​📑], [#sm(`pages.tabs`)],
    [​🖼️], [#sm(`painting`)],
    [​🎨], [#sm(`palette`)],
    [​🥞], [#sm(`pancakes`)],
    [​🐼], [#sm(`panda`)],
    [​🪂], [#sm(`parachute`)],
    [​🏞️], [#sm(`park`)],
    [​🅿️], [#sm(`parking`)],
    [​🦜], [#sm(`parrot`)],
    [​〽️], [#sm(`partalteration`)],
    [​🎉], [#sm(`party`)],
    [​🍑], [#sm(`peach`)],
    [​🦚], [#sm(`peacock`)],
    [​🥜], [#sm(`peanuts`)],
    [​🫛], [#sm(`peapod`)],
    [​🍐], [#sm(`pear`)],
    [​🚶], [#sm(`pedestrian`)],
    [​🚷], [#sm(`pedestrian.not`)],
    [​🖊️], [#sm(`pen.ball`)],
    [​🖋️], [#sm(`pen.fountain`)],
    [​✏️], [#sm(`pencil`)],
    [​🐧], [#sm(`penguin`)],
    [​🫑], [#sm(`pepper`)],
    [​🌶️], [#sm(`pepper.hot`)],
    [​🧑], [#sm(`person`)],
    [​🙎], [#sm(`person.angry`)],
    [​🧔], [#sm(`person.beard`)],
    [​👱], [#sm(`person.blonde`)],
    [​🙇], [#sm(`person.bow`)],
    [​🫅], [#sm(`person.crown`)],
    [​🧏], [#sm(`person.deaf`)],
    [​🤦], [#sm(`person.facepalm`)],
    [​🙍], [#sm(`person.frown`)],
    [​🧕], [#sm(`person.hijab`)],
    [​🧎], [#sm(`person.kneel`)],
    [​🧘], [#sm(`person.lotus`)],
    [​💆], [#sm(`person.massage`)],
    [​🙅], [#sm(`person.no`)],
    [​🙆], [#sm(`person.ok`)],
    [​🧓], [#sm(`person.old`)],
    [​🫄], [#sm(`person.pregnant`)],
    [​🙋], [#sm(`person.raise`)],
    [​💁], [#sm(`person.sassy`)],
    [​🤷], [#sm(`person.shrug`)],
    [​🧍], [#sm(`person.stand`)],
    [​🧖], [#sm(`person.steam`)],
    [​🧫], [#sm(`petri`)],
    [​📱], [#sm(`phone`)],
    [​📲], [#sm(`phone.arrow`)],
    [​☎️], [#sm(`phone.classic`)],
    [​📵], [#sm(`phone.not`)],
    [​📴], [#sm(`phone.off`)],
    [​📞], [#sm(`phone.receiver`)],
    [​📶], [#sm(`phone.signal`)],
    [​📳], [#sm(`phone.vibrate`)],
    [​🎹], [#sm(`piano`)],
    [​⛏️], [#sm(`pick`)],
    [​🥧], [#sm(`pie`)],
    [​🐖], [#sm(`pig`)],
    [​🐷], [#sm(`pig.face`)],
    [​🐽], [#sm(`pig.nose`)],
    [​💊], [#sm(`pill`)],
    [​📌], [#sm(`pin`)],
    [​📍], [#sm(`pin.round`)],
    [​🪅], [#sm(`pinata`)],
    [​🍍], [#sm(`pineapple`)],
    [​🏓], [#sm(`pingpong`)],
    [​🔫], [#sm(`pistol`)],
    [​🍕], [#sm(`pizza`)],
    [​🪧], [#sm(`placard`)],
    [​🪐], [#sm(`planet`)],
    [​🪴], [#sm(`plant`)],
    [​🩹], [#sm(`plaster`)],
    [​🍽️], [#sm(`plate.cutlery`)],
    [​⏬️], [#sm(`playback.down`)],
    [​⏏️], [#sm(`playback.eject`)],
    [​⏩️], [#sm(`playback.forward`)],
    [​⏸️], [#sm(`playback.pause`)],
    [​⏺️], [#sm(`playback.record`)],
    [​🔁], [#sm(`playback.repeat`)],
    [​🔂], [#sm(`playback.repeat.once`)],
    [​🔃], [#sm(`playback.repeat.v`)],
    [​⏮️], [#sm(`playback.restart`)],
    [​⏪️], [#sm(`playback.rewind`)],
    [​🔀], [#sm(`playback.shuffle`)],
    [​⏭️], [#sm(`playback.skip`)],
    [​⏹️], [#sm(`playback.stop`)],
    [​⏯️], [#sm(`playback.toggle`)],
    [​⏫️], [#sm(`playback.up`)],
    [​🎴], [#sm(`playingcard.flower`)],
    [​🃏], [#sm(`playingcard.joker`)],
    [​🪠], [#sm(`plunger`)],
    [​👮], [#sm(`policeofficer`)],
    [​💩], [#sm(`poo`)],
    [​🍿], [#sm(`popcorn`)],
    [​🏤], [#sm(`post.eu`)],
    [​🏣], [#sm(`post.jp`)],
    [​📮], [#sm(`postbox`)],
    [​🥔], [#sm(`potato`)],
    [​🍠], [#sm(`potato.sweet`)],
    [​👝], [#sm(`pouch`)],
    [​🔌], [#sm(`powerplug`)],
    [​🎁], [#sm(`present`)],
    [​🥨], [#sm(`pretzel`)],
    [​🖨️], [#sm(`printer`)],
    [​👣], [#sm(`prints.foot`)],
    [​🐾], [#sm(`prints.paw`)],
    [​🚫], [#sm(`prohibited`)],
    [​📽️], [#sm(`projector`)],
    [​🎃], [#sm(`pumpkin.lantern`)],
    [​👛], [#sm(`purse`)],
    [​❓️], [#sm(`quest`)],
    [​❔️], [#sm(`quest.white`)],
    [​🐇], [#sm(`rabbit`)],
    [​🐰], [#sm(`rabbit.face`)],
    [​🦝], [#sm(`raccoon`)],
    [​📻️], [#sm(`radio`)],
    [​☢️], [#sm(`radioactive`)],
    [​🛤️], [#sm(`railway`)],
    [​🌈], [#sm(`rainbow`)],
    [​🐏], [#sm(`ram`)],
    [​🐀], [#sm(`rat`)],
    [​🪒], [#sm(`razor`)],
    [​🧾], [#sm(`receipt`)],
    [​♻️], [#sm(`recycling`)],
    [​®️], [#sm(`reg`)],
    [​🚻], [#sm(`restroom`)],
    [​🦏], [#sm(`rhino`)],
    [​🎀], [#sm(`ribbon`)],
    [​🎗️], [#sm(`ribbon.remind`)],
    [​🍚], [#sm(`rice`)],
    [​🍘], [#sm(`rice.cracker`)],
    [​🌾], [#sm(`rice.ear`)],
    [​🍙], [#sm(`rice.onigiri`)],
    [​💍], [#sm(`ring`)],
    [​🛟], [#sm(`ringbuoy`)],
    [​🤖], [#sm(`robot`)],
    [​🪨], [#sm(`rock`)],
    [​🚀], [#sm(`rocket`)],
    [​🎢], [#sm(`rollercoaster`)],
    [​🏵️], [#sm(`rosette`)],
    [​🏉], [#sm(`rugby`)],
    [​📏], [#sm(`ruler`)],
    [​📐], [#sm(`ruler.triangle`)],
    [​🏃], [#sm(`running`)],
    [​🈂️], [#sm(`sa`)],
    [​🧷], [#sm(`safetypin`)],
    [​🦺], [#sm(`safetyvest`)],
    [​🍶], [#sm(`sake`)],
    [​🥗], [#sm(`salad`)],
    [​🧂], [#sm(`salt`)],
    [​🥪], [#sm(`sandwich`)],
    [​🎅], [#sm(`santa.man`)],
    [​🤶], [#sm(`santa.woman`)],
    [​📡], [#sm(`satdish`)],
    [​🛰️], [#sm(`satellite`)],
    [​🪚], [#sm(`saw`)],
    [​🎷], [#sm(`saxophone`)],
    [​⚖️], [#sm(`scales`)],
    [​🧣], [#sm(`scarf`)],
    [​🏫], [#sm(`school`)],
    [​✂️], [#sm(`scissors`)],
    [​🛴], [#sm(`scooter`)],
    [​🛵], [#sm(`scooter.motor`)],
    [​🦂], [#sm(`scorpion`)],
    [​🪛], [#sm(`screwdriver`)],
    [​📜], [#sm(`scroll`)],
    [​🦭], [#sm(`seal`)],
    [​💺], [#sm(`seat`)],
    [​🌱], [#sm(`seedling`)],
    [​🦈], [#sm(`shark`)],
    [​🐑], [#sm(`sheep`)],
    [​🐚], [#sm(`shell.spiral`)],
    [​🛡️], [#sm(`shield`)],
    [​🈸], [#sm(`shin`)],
    [​🚢], [#sm(`ship`)],
    [​🛳️], [#sm(`ship.cruise`)],
    [​⛴️], [#sm(`ship.ferry`)],
    [​🎽], [#sm(`shirt.sports`)],
    [​👕], [#sm(`shirt.t`)],
    [​👞], [#sm(`shoe`)],
    [​🩰], [#sm(`shoe.ballet`)],
    [​🥿], [#sm(`shoe.flat`)],
    [​👠], [#sm(`shoe.heel`)],
    [​🥾], [#sm(`shoe.hike`)],
    [​⛸️], [#sm(`shoe.ice`)],
    [​🛼], [#sm(`shoe.roller`)],
    [​👡], [#sm(`shoe.sandal.heel`)],
    [​🎿], [#sm(`shoe.ski`)],
    [​👟], [#sm(`shoe.sneaker`)],
    [​👢], [#sm(`shoe.tall`)],
    [​🩴], [#sm(`shoe.thong`)],
    [​🛍️], [#sm(`shopping`)],
    [​🩳], [#sm(`shorts`)],
    [​🔰], [#sm(`shoshinsha`)],
    [​🪏], [#sm(`shovel`)],
    [​🚿], [#sm(`shower`)],
    [​🦐], [#sm(`shrimp`)],
    [​🍤], [#sm(`shrimp.fried`)],
    [​⛩️], [#sm(`shrine`)],
    [​㊗️], [#sm(`shuku`)],
    [​🚸], [#sm(`sign.crossing`)],
    [​🛑], [#sm(`sign.stop`)],
    [​👤], [#sm(`silhouette`)],
    [​👥], [#sm(`silhouette.double`)],
    [​🫂], [#sm(`silhouette.hug`)],
    [​🗣️], [#sm(`silhouette.speak`)],
    [​🚨], [#sm(`siren`)],
    [​🛹], [#sm(`skateboard`)],
    [​🍡], [#sm(`skewer.dango`)],
    [​🍢], [#sm(`skewer.oden`)],
    [​⛷️], [#sm(`skiing`)],
    [​💀], [#sm(`skull`)],
    [​☠️], [#sm(`skull.bones`)],
    [​🦨], [#sm(`skunk`)],
    [​🛷], [#sm(`sled`)],
    [​🛝], [#sm(`slide`)],
    [​🎚️], [#sm(`slider`)],
    [​🦥], [#sm(`sloth`)],
    [​🎰], [#sm(`slots`)],
    [​🐌], [#sm(`snail`)],
    [​🐍], [#sm(`snake`)],
    [​🏂️], [#sm(`snowboarding`)],
    [​❄️], [#sm(`snowflake`)],
    [​⛄️], [#sm(`snowman`)],
    [​☃️], [#sm(`snowman.snow`)],
    [​🧼], [#sm(`soap`)],
    [​🧦], [#sm(`socks`)],
    [​🥎], [#sm(`softball`)],
    [​🆘], [#sm(`sos`)],
    [​🍲], [#sm(`soup`)],
    [​🍝], [#sm(`spaghetti`)],
    [​❇️], [#sm(`sparkle.box`)],
    [​🎇], [#sm(`sparkler`)],
    [​✨️], [#sm(`sparkles`)],
    [​🔈️], [#sm(`speaker`)],
    [​🔇], [#sm(`speaker.not`)],
    [​🔉], [#sm(`speaker.wave`)],
    [​🔊], [#sm(`speaker.waves`)],
    [​🕷️], [#sm(`spider`)],
    [​🕸️], [#sm(`spiderweb`)],
    [​🥬], [#sm(`spinach`)],
    [​🫟], [#sm(`splatter`)],
    [​🧽], [#sm(`sponge`)],
    [​🥄], [#sm(`spoon`)],
    [​⬛️], [#sm(`square.black`)],
    [​▪️], [#sm(`square.black.tiny`)],
    [​◾️], [#sm(`square.black.small`)],
    [​◼️], [#sm(`square.black.medium`)],
    [​⬜️], [#sm(`square.white`)],
    [​▫️], [#sm(`square.white.tiny`)],
    [​◽️], [#sm(`square.white.small`)],
    [​◻️], [#sm(`square.white.medium`)],
    [​🟦], [#sm(`square.blue`)],
    [​🟫], [#sm(`square.brown`)],
    [​🟩], [#sm(`square.green`)],
    [​🟧], [#sm(`square.orange`)],
    [​🟪], [#sm(`square.purple`)],
    [​🟥], [#sm(`square.red`)],
    [​🟨], [#sm(`square.yellow`)],
    [​🦑], [#sm(`squid`)],
    [​🏟️], [#sm(`stadium`)],
    [​⭐️], [#sm(`star`)],
    [​💫], [#sm(`star.arc`)],
    [​✴️], [#sm(`star.box`)],
    [​🌟], [#sm(`star.glow`)],
    [​🌠], [#sm(`star.shoot`)],
    [​🩺], [#sm(`stethoscope`)],
    [​🏬], [#sm(`store.big`)],
    [​🏪], [#sm(`store.small`)],
    [​🍓], [#sm(`strawberry`)],
    [​♣️], [#sm(`suit.club`)],
    [​♦️], [#sm(`suit.diamond`)],
    [​♥️], [#sm(`suit.heart`)],
    [​♠️], [#sm(`suit.spade`)],
    [​☀️], [#sm(`sun`)],
    [​🌤️], [#sm(`sun.cloud`)],
    [​🌞], [#sm(`sun.face`)],
    [​🌅], [#sm(`sunrise`)],
    [​🦸], [#sm(`superhero`)],
    [​🦹], [#sm(`supervillain`)],
    [​🏄️], [#sm(`surfing`)],
    [​🍣], [#sm(`sushi`)],
    [​🦢], [#sm(`swan`)],
    [​🏊️], [#sm(`swimming`)],
    [​🩱], [#sm(`swimsuit`)],
    [​⚔️], [#sm(`swords`)],
    [​🔣], [#sm(`symbols`)],
    [​🕍], [#sm(`synagogue`)],
    [​💉], [#sm(`syringe`)],
    [​🌮], [#sm(`taco`)],
    [​🥡], [#sm(`takeout`)],
    [​🫔], [#sm(`tamale`)],
    [​🎋], [#sm(`tanabata`)],
    [​🍊], [#sm(`tangerine`)],
    [​🚰], [#sm(`tap`)],
    [​🚱], [#sm(`tap.not`)],
    [​🚕], [#sm(`taxi`)],
    [​🚖], [#sm(`taxi.front`)],
    [​🍵], [#sm(`teacup`)],
    [​🫖], [#sm(`teapot`)],
    [​🧸], [#sm(`teddy`)],
    [​🔭], [#sm(`telescope`)],
    [​🛕], [#sm(`temple`)],
    [​🔟], [#sm(`ten`)],
    [​👺], [#sm(`tengu`)],
    [​🎾], [#sm(`tennis`)],
    [​⛺️], [#sm(`tent`)],
    [​🧪], [#sm(`testtube`)],
    [​🌡️], [#sm(`thermometer`)],
    [​🧵], [#sm(`thread`)],
    [​👍️], [#sm(`thumb.up`)],
    [​👎️], [#sm(`thumb.down`)],
    [​🎟️], [#sm(`ticket.event`)],
    [​🎫], [#sm(`ticket.travel`)],
    [​🐅], [#sm(`tiger`)],
    [​🐯], [#sm(`tiger.face`)],
    [​™️], [#sm(`tm`)],
    [​🚽], [#sm(`toilet`)],
    [​🧻], [#sm(`toiletpaper`)],
    [​🉐], [#sm(`toku`)],
    [​🍅], [#sm(`tomato`)],
    [​🪦], [#sm(`tombstone`)],
    [​👅], [#sm(`tongue`)],
    [​🧰], [#sm(`toolbox`)],
    [​🦷], [#sm(`tooth`)],
    [​🪥], [#sm(`toothbrush`)],
    [​🌪️], [#sm(`tornado`)],
    [​🗼], [#sm(`tower.tokyo`)],
    [​🖲️], [#sm(`trackball`)],
    [​🚜], [#sm(`tractor`)],
    [​🚦], [#sm(`trafficlight.v`)],
    [​🚥], [#sm(`trafficlight.h`)],
    [​🚆], [#sm(`train`)],
    [​🚃], [#sm(`train.car`)],
    [​🚈], [#sm(`train.light`)],
    [​🚇️], [#sm(`train.metro`)],
    [​🚝], [#sm(`train.mono`)],
    [​🚞], [#sm(`train.mountain`)],
    [​🚄], [#sm(`train.speed`)],
    [​🚅], [#sm(`train.speed.bullet`)],
    [​🚂], [#sm(`train.steam`)],
    [​🚉], [#sm(`train.stop`)],
    [​🚟], [#sm(`train.suspend`)],
    [​🚊], [#sm(`train.tram`)],
    [​🚋], [#sm(`train.tram.car`)],
    [​⚧️], [#sm(`transgender`)],
    [​📥️], [#sm(`tray.inbox`)],
    [​📨], [#sm(`tray.mail`)],
    [​📤️], [#sm(`tray.outbox`)],
    [​🪎], [#sm(`treasure`)],
    [​🌳], [#sm(`tree.deciduous`)],
    [​🌲], [#sm(`tree.evergreen`)],
    [​🪾], [#sm(`tree.leafless`)],
    [​🌴], [#sm(`tree.palm`)],
    [​🎄], [#sm(`tree.xmas`)],
    [​▶️], [#sm(`triangle.r`)],
    [​◀️], [#sm(`triangle.l`)],
    [​🔼], [#sm(`triangle.t`)],
    [​🔽], [#sm(`triangle.b`)],
    [​🔺], [#sm(`triangle.t.red`)],
    [​🔻], [#sm(`triangle.b.red`)],
    [​🔱], [#sm(`trident`)],
    [​🧌], [#sm(`troll`)],
    [​🪊], [#sm(`trombone`)],
    [​🏆️], [#sm(`trophy`)],
    [​🚚], [#sm(`truck`)],
    [​🚛], [#sm(`truck.trailer`)],
    [​🎺], [#sm(`trumpet`)],
    [​🎑], [#sm(`tsukimi`)],
    [​🦃], [#sm(`turkey`)],
    [​🐢], [#sm(`turtle`)],
    [​📺️], [#sm(`tv`)],
    [​🛸], [#sm(`ufo`)],
    [​☂️], [#sm(`umbrella.open`)],
    [​🌂], [#sm(`umbrella.closed`)],
    [​☔️], [#sm(`umbrella.rain`)],
    [​⛱️], [#sm(`umbrella.sun`)],
    [​🦄], [#sm(`unicorn`)],
    [​🦳], [#sm(`unknown`)],
    [​🆙], [#sm(`up`)],
    [​⚱️], [#sm(`urn`)],
    [​🧛], [#sm(`vampire`)],
    [​🎻], [#sm(`violin`)],
    [​🌋], [#sm(`volcano`)],
    [​🏐], [#sm(`volleyball`)],
    [​🆚], [#sm(`vs`)],
    [​🧇], [#sm(`waffle`)],
    [​🪄], [#sm(`wand`)],
    [​⚠️], [#sm(`warning`)],
    [​⌚️], [#sm(`watch`)],
    [​⏱️], [#sm(`watch.stop`)],
    [​🍉], [#sm(`watermelon`)],
    [​🤽], [#sm(`waterpolo`)],
    [​🌊], [#sm(`wave`)],
    [​🚾], [#sm(`wc`)],
    [​🏋️], [#sm(`weightlifting`)],
    [​🐋], [#sm(`whale`)],
    [​🐳], [#sm(`whale.spout`)],
    [​🛞], [#sm(`wheel`)],
    [​🦽], [#sm(`wheelchair`)],
    [​♿️], [#sm(`wheelchair.box`)],
    [​🦼], [#sm(`wheelchair.motor`)],
    [​🌬️], [#sm(`wind`)],
    [​🎐], [#sm(`windchime`)],
    [​🪟], [#sm(`window`)],
    [​🍷], [#sm(`wine`)],
    [​🪽], [#sm(`wing`)],
    [​🛜], [#sm(`wireless`)],
    [​🐺], [#sm(`wolf`)],
    [​👩], [#sm(`woman`)],
    [​🚺️], [#sm(`woman.box`)],
    [​👸], [#sm(`woman.crown`)],
    [​👵], [#sm(`woman.old`)],
    [​🤰], [#sm(`woman.pregnant`)],
    [​🪵], [#sm(`wood`)],
    [​🪱], [#sm(`worm`)],
    [​🔧], [#sm(`wrench`)],
    [​🤼], [#sm(`wrestling`)],
    [​🩻], [#sm(`xray`)],
    [​🧶], [#sm(`yarn`)],
    [​🈺], [#sm(`yo`)],
    [​🪀], [#sm(`yoyo`)],
    [​🈯️], [#sm(`yubi`)],
    [​🈶], [#sm(`yuryo`)],
    [​🦓], [#sm(`zebra`)],
    [​♒️], [#sm(`zodiac.aquarius`)],
    [​♈️], [#sm(`zodiac.aries`)],
    [​♋️], [#sm(`zodiac.cancer`)],
    [​♑️], [#sm(`zodiac.capri`)],
    [​♊️], [#sm(`zodiac.gemini`)],
    [​♌️], [#sm(`zodiac.leo`)],
    [​♎️], [#sm(`zodiac.libra`)],
    [​⛎️], [#sm(`zodiac.ophi`)],
    [​♓️], [#sm(`zodiac.pisces`)],
    [​♐️], [#sm(`zodiac.sagit`)],
    [​♏️], [#sm(`zodiac.scorpio`)],
    [​♉️], [#sm(`zodiac.taurus`)],
    [​♍️], [#sm(`zodiac.virgo`)],
    [​🧟], [#sm(`zombie`)],
    [​💤], [#sm(`zzz`)],
  )
)) */


== Layout
<layout_definitions>

Arranging elements on the page in different ways.

By combining layout functions, you can create complex and automatic layouts.

- #link("https://typst.app/docs/reference/layout/align/")[`align`] -- Aligns content horizontally and vertically.
- #link("https://typst.app/docs/reference/layout/alignment/")[`alignment`] -- Where to align something along an axis.
- #link("https://typst.app/docs/reference/layout/angle/")[`angle`] -- An angle describing a rotation.
- #link("https://typst.app/docs/reference/layout/block/")[`block`] -- A block-level container.
- #link("https://typst.app/docs/reference/layout/box/")[`box`] -- An inline-level container that sizes content.
- #link("https://typst.app/docs/reference/layout/colbreak/")[`colbreak`] -- Forces a column break.
- #link("https://typst.app/docs/reference/layout/columns/")[`columns`] -- Separates a region into multiple equally sized columns.
- #link("https://typst.app/docs/reference/layout/direction/")[`direction`] -- The four directions into which content can be laid out.
- #link("https://typst.app/docs/reference/layout/fraction/")[`fraction`] -- Defines how the remaining space in a layout is distributed.
- #link("https://typst.app/docs/reference/layout/grid/")[`grid`] -- Arranges content in a grid.
- #link("https://typst.app/docs/reference/layout/hide/")[`hide`] -- Hides content without affecting layout.
- #link("https://typst.app/docs/reference/layout/layout/")[`layout`] -- Provides access to the current outer container\'s (or page\'s, if none) dimensions (width and height).
- #link("https://typst.app/docs/reference/layout/length/")[`length`] -- A size or distance, possibly expressed with contextual units.
- #link("https://typst.app/docs/reference/layout/measure/")[`measure`] -- Measures the layouted size of content.
- #link("https://typst.app/docs/reference/layout/move/")[`move`] -- Moves content without affecting layout.
- #link("https://typst.app/docs/reference/layout/pad/")[`pad`] -- Adds spacing around content.
- #link("https://typst.app/docs/reference/layout/page/")[`page`] -- Layouts its child onto one or multiple pages.
- #link("https://typst.app/docs/reference/layout/pagebreak/")[`pagebreak`] -- A manual page break.
- #link("https://typst.app/docs/reference/layout/place/")[`place`] -- Places content relatively to its parent container.
- #link("https://typst.app/docs/reference/layout/ratio/")[`ratio`] -- A ratio of a whole.
- #link("https://typst.app/docs/reference/layout/relative/")[`relative`] -- A length in relation to some known length.
- #link("https://typst.app/docs/reference/layout/repeat/")[`repeat`] -- Repeats content to the available space.
- #link("https://typst.app/docs/reference/layout/rotate/")[`rotate`] -- Rotates content without affecting layout.
- #link("https://typst.app/docs/reference/layout/scale/")[`scale`] -- Scales content without affecting layout.
- #link("https://typst.app/docs/reference/layout/skew/")[`skew`] -- Skews content.
- #link("https://typst.app/docs/reference/layout/h/")[`h`] -- Inserts horizontal spacing into a paragraph.
- #link("https://typst.app/docs/reference/layout/v/")[`v`] -- Inserts vertical spacing into a flow of blocks.
- #link("https://typst.app/docs/reference/layout/stack/")[`stack`] -- Arranges content and spacing horizontally or vertically.

== Visualize
<visualize_definitions>

Drawing and data visualization.

If you want to create more advanced drawings or plots, also have a look at the #link("https://github.com/johannes-wolf/cetz")[CeTZ] package as well as more specialized #link("https://typst.app/universe")[packages] for your use case.

All shapes and paths drawn by Typst are automatically marked as #link("https://typst.app/docs/reference/pdf/artifact/")[artifacts] to make them invisible to Assistive Technology (AT) during PDF export. However, their contents (if any) remain accessible.

If you are using the functions in this category to create an illustration with semantic meaning, make it accessible by wrapping it in a #link("https://typst.app/docs/reference/model/figure/")[`figure`] function call. Use its #link("https://typst.app/docs/reference/model/figure/#parameters-alt")[`alt` parameter] to provide an #link("https://typst.app/docs/guides/accessibility/#textual-representations")[alternative description].

- #link("https://typst.app/docs/reference/visualize/circle/")[`circle`] -- A circle with optional content.
- #link("https://typst.app/docs/reference/visualize/color/")[`color`] -- A color in a specific color space.
- #link("https://typst.app/docs/reference/visualize/curve/")[`curve`] -- A curve consisting of movements, lines, and Bézier segments.
- #link("https://typst.app/docs/reference/visualize/ellipse/")[`ellipse`] -- An ellipse with optional content.
- #link("https://typst.app/docs/reference/visualize/gradient/")[`gradient`] -- A color gradient.
- #link("https://typst.app/docs/reference/visualize/image/")[`image`] -- A raster or vector graphic.
- #link("https://typst.app/docs/reference/visualize/line/")[`line`] -- A line from one point to another.
- #link("https://typst.app/docs/reference/visualize/polygon/")[`polygon`] -- A closed polygon.
- #link("https://typst.app/docs/reference/visualize/rect/")[`rect`] -- A rectangle with optional content.
- #link("https://typst.app/docs/reference/visualize/square/")[`square`] -- A square with optional content.
- #link("https://typst.app/docs/reference/visualize/stroke/")[`stroke`] -- Defines how to draw a line.
- #link("https://typst.app/docs/reference/visualize/tiling/")[`tiling`] -- A repeating tiling fill.


== Introspection
<introspection_definitions>

Interactions between document parts.

This category is home to Typst's introspection capabilities: With the `counter` function, you can access and manipulate page, section, figure, and equation counters or create custom ones. Meanwhile, the `query` function lets you search for elements in the document to construct things like a list of figures or headers which show the current chapter title.

Most of the functions are #emph[contextual.] It is recommended to read the chapter on #link("https://typst.app/docs/reference/context/")[context] before continuing here.

- #link("https://typst.app/docs/reference/introspection/counter/")[`counter`] -- Counts through pages, elements, and more.
- #link("https://typst.app/docs/reference/introspection/here/")[`here`] -- Provides the current location in the document.
- #link("https://typst.app/docs/reference/introspection/locate/")[`locate`] -- Determines the location of an element in the document.
- #link("https://typst.app/docs/reference/introspection/location/")[`location`] -- Identifies an element in the document.
- #link("https://typst.app/docs/reference/introspection/metadata/")[`metadata`] -- Exposes a value to the query system without producing visible content.
- #link("https://typst.app/docs/reference/introspection/query/")[`query`] -- Finds elements in the document.
- #link("https://typst.app/docs/reference/introspection/state/")[`state`] -- Manages stateful parts of your document.


== Data Loading (Encoding)
<encoding_definitions>

Data loading from external files.

These functions help you with loading and embedding data, for example from the results of an experiment.

Some of the functions are also capable of encoding, e.g. #link("https://typst.app/docs/reference/data-loading/cbor/#definitions-encode")[`cbor.encode`]. They facilitate passing structured data to #link("https://typst.app/docs/reference/foundations/plugin/")[plugins].

However, each data format has its own native types. Therefore, for an arbitrary Typst value, the encode-to-decode roundtrip might be lossy. In general, numbers, strings, and #link("https://typst.app/docs/reference/foundations/array/")[arrays] or #link("https://typst.app/docs/reference/foundations/dictionary/")[dictionaries] composed of them can be reliably converted, while other types may fall back to strings via #link("https://typst.app/docs/reference/foundations/repr/")[`repr`], which is #link("https://typst.app/docs/reference/foundations/repr/#debugging-only")[for debugging purposes only]. Please refer to the page of each data format for details.

- #link("https://typst.app/docs/reference/data-loading/cbor/")[`cbor`] -- Reads structured data from a CBOR file.
- #link("https://typst.app/docs/reference/data-loading/csv/")[`csv`] -- Reads structured data from a CSV file.
- #link("https://typst.app/docs/reference/data-loading/json/")[`json`] -- Reads structured data from a JSON file.
- #link("https://typst.app/docs/reference/data-loading/read/")[`read`] -- Reads plain text or data from a file.
- #link("https://typst.app/docs/reference/data-loading/toml/")[`toml`] -- Reads structured data from a TOML file.
- #link("https://typst.app/docs/reference/data-loading/xml/")[`xml`] -- Reads structured data from an XML file.
- #link("https://typst.app/docs/reference/data-loading/yaml/")[`yaml`] -- Reads structured data from a YAML file.

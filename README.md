# Element Sketchpad Standard Library and Examples

[![Seed of Life Reveal](./media/video/seed-of-life-reveal.webp)](https://www.youtube.com/shorts/EUeAVs_OjdA)

I created an app to learn math and create animations without any numbers,
formulas, coordinates, or weird functions. All of the animations in the video
were made with my app, [Element Sketchpad](https://www.elementsketchpad.com).
Click the link to watch the three minute demo reel.

You can also look at the
[Seed of Life source code](./src/demos/1-seed-of-life-reveal.md) as an example.

---

This repository is the standard library and examples collection for Element
Sketchpad.

Element Sketchpad itself was built in a style that combines
[semiliterate programming](./docs/SEMILITERATE-SOURCE-GUIDE.md),
[lightweight formal methods](./docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md),
and [concept design](./docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md). That
approach is a big part of why the first version worked so well.

This repository demonstrates that style of programming applied to geometry,
construction, illustration, and animation. The source is meant to show both the
programs themselves and the way we arrive at them: concept first, notation when
it helps, and executable source kept close to the explanation.

## What Is Here

- `src/library/`
  the current extracted public libraries, including animation and reveal
  machinery
- `src/demos/`
  public Element Scheme example programs
- `demos/`
  public-facing demo pages for the featured examples
- `docs/`
  public guides to semiliterate Element Scheme authoring and style
- `media/`
  promotional stills, GIFs, and video assets

## Featured Example

- [1 — Seed of Life Reveal](./demos/1-seed-of-life-reveal.md)

## Programming Style

The public documents in this repository show the working style directly:

- [semiliterate programming](./docs/SEMILITERATE-SOURCE-GUIDE.md)
- [lightweight formal methods](./docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md)
- [concept design](./docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md)

In practice that means we write Element Scheme programs as
[living source documents](./docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md) and
follow an explicit [Element Scheme style guide](./docs/ELEMENT-SCHEME-STYLE-GUIDE.md).
We use prose, formal notation, data examples when useful, and the actual
executable code together in one artifact so the design stays visible.


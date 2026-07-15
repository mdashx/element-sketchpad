# How To Author Element Scheme Programs

### 1. Semiliterate programming

We keep prose, formalism, examples, and executable code in one source artifact.

We are inspired by literate programming, but we are not trying to build a full
tangle-and-weave system.

It is better described as semiliterate programming.

The source should teach, explain, and run.

### 2. Lightweight formal methods

We use lightweight formal methods to clarify what the program means.

That includes Z-style schema, grammar notation, precise diagrams, and other
small formal systems when they help state the invariants, transitions, or
structure of a concept clearly.

The goal is not maximal formalism.

The goal is just enough formal precision to think like a mathematician about the
program.

### 3. Concept design

We organize the document around concepts rather than accidental code order.

Those concepts are meant to have names, purposes, and operational principles.

They are the units that tie the prose, the formalism, and the code together.

## Inspiration

We are also drawing from two related historical traditions.

The first is Knuth's literate programming tradition. That is the tradition in
which a program can also be a book, a lesson, or a textbook. Knuth did not
treat source code as something that should merely be executable; he also treated
it as something that should be read with understanding. A modern example of this
textbook-plus-program ideal is *Physically Based Rendering: From Theory to
Implementation*, which combines theory and source code in one explanatory
artifact. That is the side of the tradition we care about here: the same
artifact can teach, explain, and run.

The second is the mathematical discipline associated with Dijkstra and Lamport.
That is the tradition in which one should know exactly what the program means,
state the invariants and transitions clearly, and approach programming as a kind
of mathematics rather than as improvised trial and error.

We want the educational clarity of literate programming, and we also want the
discipline of writing programs from the point of view of a
mathematician: making the concepts explicit, expressing them in prose and
formalism, and using that work to understand what the code is supposed to do
before trusting the code itself.

So the aim is not only to keep running code in the same document. It is also to
make the document teach. The source should illuminate the thought process behind
the program. It should explain to future readers, including ourselves, why the
code exists, why it is shaped this way, and what idea it is meant to realize.

The audience is any careful reader who wants to understand how one can specify a
small geometric programming system clearly, including someone interested in
formal methods, concept design, or simply drawing triangles with a precise
language.

That means a good program document here should do three things at once:

1. clarify the conceptual boundaries of the system
2. give enough formal structure to reason about those boundaries
3. carry the executable source code that realizes those concepts

This is why the style is concept-first rather than code-first.

The code does not need to be finished before the document is valuable.

We may work through the concepts first without writing Scheme yet. We may write
Scheme that is still exploratory or even broken. It is still a living
specification. The requirement is not that every intermediate state already
works perfectly. The requirement is that the document is always being authored as
the place where the concepts, the formalism, the examples, and the executable
code belong together.

## Our Practice Of Concept Design

Our approach here is strongly influenced by Daniel Jackson of MIT, his work on
Alloy, and the style of lightweight formal modeling presented in *Software
Abstractions*.

Jackson's public description of that style emphasizes a precise notation built
from a small core of concepts, together with automated analysis and examples of
possible states and executions. That orientation matters to us even when we are
not using Alloy directly. We use the same general impulse: identify the right
concepts, state them precisely, and make them concrete with examples.

Jackson also gives a very useful direct definition of a concept.

On his public site, he says a concept is two things at once:

- a mental construct that a user needs to understand in order to use an
  application effectively
- a coherent unit of functionality

He then says that a concept has three essential parts:

1. a `name`
2. a `purpose`
3. an `operational principle`

That three-part definition is especially clarifying for us.

Our own working summary, for this project, is that a concept is often something
like a small state machine described in Z-style terms, sometimes with other
formal or source-language material attached to it, together with the operational
principle that says what it does. That operational principle is what makes the
concept reusable across different applications.

That is not Jackson's wording. It is our own summary of what we take from the
tradition.

For us, a concept is often a reusable bit of state-and-relations plus the
operational principle that says how it behaves or changes. Once that bit is
clear, it can be reused across multiple programs, demos, or libraries.

That is why our specs usually contain:

- some state
- some relations
- some allowed changes
- some small state-machine story
- some operational principle that makes the concept reusable

The exact notation varies. Sometimes the formal core is mainly Z-style schema.
Sometimes there is additional grammar, examples, or Scheme beside it. The point
is not loyalty to one notation. The point is a clean concept with behavior that
can travel.

## Concept Design First

The most important rule is:

> break the system into concepts before breaking it into files or helper
> procedures.

In this style, a concept section is not just an explanatory section.

It is often also:

- a source section
- a namespace boundary
- a library boundary
- a public concept in the graphics system

That is the practical meaning of concept design here.

We do not want the document to be organized around accidental implementation
details.

We want it organized around stable ideas such as:

- `Animation`
- `Sample`
- `Playback`
- `Scene`
- `Cue`
- `Lattice`
- `Cell`
- `Turtle`
- `Markdown Source`
- `RequireSpec`

Those are good section names because they can survive as specification sections
and survive as program structure.

Weak section names are things like:

- `misc helpers`
- `temporary cases`
- `notes`
- one local function that does not represent a larger idea

## The Four-Part Pattern

Element Scheme program documents use an interleaved pattern:

1. `Prose Spec`
2. `Z Spec`
3. `Data examples`
4. `Scheme Code`

These four parts should appear for each concept section.

We do not want one giant prose section, then one giant formal section, then one
giant examples section, then one giant code appendix.

We want the reader to understand one concept in one pass:

- what it means
- what its structure is
- what examples look like
- what executable code realizes it

## What Each Part Does

### `Prose Spec`

This is where the concept becomes legible.

Explain:

- what the concept is
- why it exists
- what it owns
- what it does not own
- how it relates to neighboring concepts

For Element Scheme programs, ownership language matters.

Examples:

- an animation owns samples, not the entire renderer
- a turtle owns constructive law, not playback policy
- markdown owns source containment, not language evaluation
- a lattice owns placement structure, not mandatory illustration

### `Z Spec`

Use lightweight formalism to make the concept precise.

The purpose is not academic maximalism. The purpose is to make the conceptual
shape clear:

- fields
- invariants
- enumerations
- cardinality
- constraints
- possible state transitions when relevant

Use only as much Z-style notation as the concept actually needs.

For us, this is often where the state-machine aspect of the concept becomes
visible.

Z is often our main formal language, but it is not the only formal language we
use.

When a concept calls for a different formalism, it is often better to use it
directly rather than forcing everything into one notation. Depending on the
concept, that may include:

- BNF or similar grammar notation for syntax
- relational or tabular notation for mappings and cases
- precise diagrams, including graph descriptions such as DOT, when structure or
  connectivity matters more than state tables
- temporal or transition-oriented notation such as TLA+ when behavior over time
  is the real issue
- mathematical statements when a compact proposition or invariant says the thing
  best
- music notation, MIDI-style event notation, or other timing notations when the
  concept being specified is musical or rhythmic
- small domain-specific notations when they express the idea more clearly than
  Z alone

So the heading `Z Spec` should usually be read a little generously. In many
documents, it is the place where the main formal treatment goes, even if that
treatment includes other formal languages alongside Z.

The important standard is not that every concept must be forced into one
canonical notation.

The important standard is that the notation be precise, clear, and well matched
to the thing being specified.

So this is also the place for a good precise diagram, if a diagram is the right
formal vehicle for the concept.

### `Data examples`

Give concrete examples immediately after the formal section.

For Element Scheme specifically, the first choice is often a REPL-style
Scheme example: a Scheme form, followed by the resulting value as if it had been
evaluated in the language.

That is often the clearest way to show what a concept means in practice.

For this repo, good examples include:

- Scheme forms with resulting values shown in a REPL style
- small symbolic records
- construction-calculus fragments
- JSON-like objects
- short markdown-source examples
- other serialized examples when they fit the concept better

For example, a data example here often looks like:

```scheme
> (circle A B)
#<circle c1>

> (make-sample fig 0 24)
#<sample s3>
```

That kind of example is often better for this system than an abstract record,
because it shows the language surface and the value shape at the same time.

Still, Scheme REPL examples are not the only option. Sometimes the concept is
better shown with:

- a construction-calculus example
- a JSON-like object
- a markdown-source fragment
- some other representation that matches the concept more directly

The point is to let the reader picture the concept right away in the form most
natural for that concept.

### `Scheme Code`

This is the part that becomes executable source.

For Element Scheme, that usually means:

- a constructor shape
- accessors
- a small namespace
- a helper procedure family
- a public interface

Early in the life of a document, this section may still contain code in a sketch
state.

The program may not run yet, and the code may still be exploratory.

But by the final state, this is the actual running code.

So this section should be written with that destination in mind.

This is not code adjacent to the document. It is code inside the document, as
part of the living specification itself.

The point is that the same artifact carries:

- the prose that explains the idea
- the formalism that sharpens the idea
- the examples that make the idea concrete
- the Scheme code that the system actually evaluates

Inside one concept section, the Scheme Code part may itself be semiliterate.

That means authors may split one larger code section into several smaller Scheme
blocks with short prose between them, as long as the prose is doing real work:

- explaining why the next function exists
- naming the local intention of a code group
- clarifying how one piece fits the next piece

This is often better than dropping one large opaque code block at the end of the
section.

The prose between those code blocks should explain the intent of the code, not
merely restate the syntax.

## The Element Scheme And Element Sketchpad Relationship

This repository is semiliterate.

That matters because the specification is not outside the source process.

It is the source process in documented form.

In practice, that means an Element Scheme program document is a markdown-authored
source artifact with the conceptual sections already visible.

So the spec should be written in a way that already supports that future:

- prose that can remain in the source file
- formalism that can remain as design reference
- examples that can remain as executable or inspectable cases
- Scheme code that is meant to be evaluated from the document itself

This is one of the reasons the concept-design emphasis matters so much here. If
the concept section is clean, the executable source can live inside the same
structure without confusion.

## A Good Concept Section

A good concept section in this repo is:

- meaningful on its own
- small enough to understand in one sitting
- large enough to own a real part of the system
- written in language that could survive into the library surface
- understandable without requiring too many other concepts first
- reusable outside one single demo or one single file

In practical terms, ask:

1. if we built this, would this concept deserve its own section in the source?
2. if we extracted this, would it plausibly deserve its own namespace?
3. if we taught this system, would this be a real idea worth naming?
4. can we state its name, purpose, and operational principle clearly?

If the answer is no, the section is probably too accidental.

## Recommended Document Shape

A strong Element Scheme program document usually looks like:

1. title
2. intent
3. numbered conceptual breakdown
4. one interleaved four-part section per concept
5. summary, invariants, or suggested next extraction/milestone
6. references or prior draft material

## Recommended Section Template

Use this shape as the default:

````md
## 1. `ConceptName`

### Prose Spec

What this concept is, what it owns, what it does not own, and how it relates to
adjacent concepts.

### Z Spec

```text
ConceptName
  fieldA: seq CHAR
  fieldB: ℕ
where
  fieldA ≠ ⟨⟩
  fieldB > 0
```

### Data examples

```json
{
  "fieldA": "value",
  "fieldB": 1
}
```

### Scheme Code

```scheme
(define (make-concept field-a field-b)
  ...)
```
````

## Element Scheme-Specific Heuristics

When writing a spec for this repository:

- prefer naming concepts over naming mechanisms
- prefer stable semantic boundaries over temporary file boundaries
- describe the runtime ownership boundary explicitly
- keep the examples in the forms authors actually work with
- use Scheme code that looks like plausible library code
- avoid burying the core idea under long implementation notes

For graphics and animation work specifically:

- separate construction concepts from playback concepts
- separate geometric meaning from rendering policy
- separate source format concepts from evaluator concepts
- separate author-facing vocabulary from engine internals
- attach an operational principle to the concept instead of only listing fields

## Concept, State, And Operational Principle

One way to test whether a section is really a concept section is to ask four
questions:

1. what state does this concept involve?
2. what relations or invariants hold over that state?
3. what changes or transitions are relevant?
4. what operational principle makes this chunk reusable across applications?

These questions sit underneath Jackson's three-part framing of name, purpose,
and operational principle.

That fourth question is especially important for us.

We are not trying to write static ontology only.

We are usually trying to identify a small reusable machine.

Examples:

- an `Animation` concept is not just a bag of samples; it has an operational
  principle about how samples are sequenced and played
- a `Lattice` concept is not just points in space; it has an operational
  principle about placement and derivation
- a `Markdown Source` concept is not just a file shape; it has an operational
  principle about extraction and concatenation
- a `RequireSpec` concept is not just syntax; it has an operational principle
  about namespace access and dependency boundaries

If the section does not say what the concept does, not just what it contains, it
is probably incomplete

## What To Avoid

Avoid these common failures:

- writing only implementation notes without naming the concepts
- collapsing multiple concepts into one vague section
- inventing a helper and treating it as a concept when it is not
- leaving out examples
- writing Scheme code with no ownership explanation
- writing a spec section that could never become a program section

## Public Examples In This Repo

Use the files in this repo as style anchors:

  shows a public interleaved specification of the markdown-authored source model
- [src/demos/1-seed-of-life-reveal.md](../src/demos/1-seed-of-life-reveal.md)
  shows semiliterate source where prose and Scheme live together in one source
  artifact
  shows a draft concept/source document around animation structure
  shows a draft concept/source document around placement structure
  shows a draft concept/source document around scene scripting

## References

- Daniel Jackson, *Software Abstractions: Logic, Language, and Analysis*,
  MIT Press
- Donald E. Knuth, *Literate Programming*
  <https://www-cs-faculty.stanford.edu/~knuth/lp.html>
- Donald E. Knuth, *Computers & Typesetting*
  <https://www-cs-faculty.stanford.edu/~knuth/abcde.html>
- Matt Pharr, Wenzel Jakob, and Greg Humphreys, *Physically Based Rendering:
  From Theory to Implementation*
  <https://www.pbr-book.org/>
- Daniel Jackson, "Concept criteria: what's a concept?"
  <https://essenceofsoftware.com/tutorials/concept-basics/criteria/>
- Daniel Jackson, "Concept state"
  <https://essenceofsoftware.com/tutorials/concept-basics/state/>
- Daniel Jackson, "Concept purposes"
  <https://essenceofsoftware.com/tutorials/concept-basics/purpose/>
- Alloy and related materials:
  <https://softwareabstractions.org/>
- Public markdown-source reference in this repo:
- Public semiliterate-source overview in this repo:
  [SEMILITERATE-SOURCE-GUIDE.md](./SEMILITERATE-SOURCE-GUIDE.md)

## Bottom Line

The job of an Element Scheme program document is to turn a blurry part of the
system into
a set of named concepts that are:

- readable in English
- precise enough to reason about
- grounded with examples
- realized as executable source code in the same document

If the document does that, it is doing the right work.

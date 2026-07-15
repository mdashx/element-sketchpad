# Element Scheme Style Guide

This document explains how we want Element Scheme code to look.

It is not only about syntax or formatting.

It is mainly about writing code at the right level of abstraction.

That means:

- use data instead of repeated hand-written structure when the idea is really one
  pattern
- name things after the concept they represent, not after low-level accidents of
  implementation
- create abstractions that reveal the design of the program
- use specification work to decide the data layers cleanly

In that sense, this guide is closely related to SICP-style thinking about data
abstraction: we decide what the objects are, define their abstraction barrier,
name their constructors, selectors, and when useful their predicates, and then
write the rest of the code at the right layer.

## Intent

We are writing Element Scheme, so the code should read as high-level source, not
as a pile of low-level steps.

That does not mean abstracting everything for the sake of abstraction.

It means that when the code is really expressing:

- a repeated pattern
- a data model
- an operational rule
- a reusable construction law

then the code should look like that.

The more the code reflects the actual design, the more readable it becomes and
the easier it is to reconstruct, revise, and extract into libraries later.

## Core Principles

### 1. Prefer data over repeated calls

If the code is really following one algorithm or one authored path, represent
that structure as data or as a function over data rather than as a long list of
nearly identical top-level calls.

Repeated calls are sometimes acceptable for truly one-off staging.

But when the repetition encodes a pattern, hand-writing every step is noisy and
obscures the idea.

### 2. Prefer concept names over placeholder names

Names should reflect the concept in the design.

Good names tell the reader what layer of the system they are in.

Weak names are usually:

- too low-level
- too generic
- too abbreviated
- accidental leftovers from an earlier sketch

If a name like `occ` really means `petal`, call it `petal`.

If a list really means `seed-ring-points`, call it that.

### 3. Build the data layer deliberately

A lot of style problems are really data-model problems.

If the code is awkward, repetitive, or hard to explain, very often the real
issue is that the data layer has not been decided clearly enough yet.

This is one reason the specification work matters.

The specification helps us decide:

- what the objects are
- what relations they have
- what operations belong to them
- which distinctions are real

Once that is clear, the Scheme usually becomes cleaner.

For us, this should usually take a SICP-shaped form:

- identify the object
- define its constructor
- define its selectors
- define a predicate when the object needs to be recognized explicitly
- then write the operations over that interface rather than over ad hoc field
  unpacking

### 4. Abstractions should reveal, not hide

A good abstraction makes the design more visible.

A bad abstraction merely moves confusing code into another function.

The test is simple:

- after extracting the abstraction, is the program easier to understand?
- does the name of the abstraction tell the truth about what it does?
- does the abstraction correspond to a real recurring idea?

If not, it is probably not helping.

One useful test here comes straight from SICP: does this definition establish a
clean abstraction barrier, or does it leak representation details into the rest
of the program?

### 5. Write code that supports reconstruction

We want code that can be read later and reconstructed mentally without guessing
what was intended.

This means:

- keep the data model visible
- name layers clearly
- separate construction from animation, animation from playback, and so on
- avoid long runs of repeated low-level calls when they are really one idea

The code should help future readers rebuild the concept in their heads.

### 6. Assume the library layer and require it

When a helper is obviously library material, do not keep rewriting it locally in
cleaned-up program documents.

Instead:

- write the `require`
- use the library function
- assume we will build or extract the library if it does not exist yet

This is important because local utility redefinitions pull the code back down to
the wrong level.

If a function is really a generic list helper, record helper, traversal helper,
or formatting helper, then a polished program document should not pretend that
redefining it locally is the final form.

It should read as if the library layer exists.

### 7. Use an HtDP-style function recipe for important functions

For important functions, write a short function recipe directly in comments
immediately above the definition.

The HtDP-style minimum is:

- a contract or signature comment
- a purpose statement comment

In other words, before the function body, say:

- what the function consumes
- what it produces
- what it is for

This keeps the design visible at the point of definition.

We do not need to do this for every tiny helper.

But when a function carries real conceptual weight, the contract and purpose
should usually be visible in comments right above it.

### 8. Use SICP data-abstraction vocabulary consistently

When we introduce a real data object, we should describe and write it in SICP's
terms.

That means using names like:

- constructor
- selector
- predicate

In our codebase, `selector` is usually a better word than `getter`, because the
point is not generic object access. The point is that the program is selecting
from a deliberate data abstraction.

This gives us a consistent pattern for library and program code:

```scheme
; make-petal : Handle [Listof Point] -> Petal
; Construct one authored visible petal occurrence.
(define (make-petal handle pts)
  ...)

; petal-handle : Petal -> Handle
; Select the drawing handle of a petal.
(define (petal-handle petal)
  ...)

; petal-pts : Petal -> [Listof Point]
; Select the authored point path of a petal.
(define (petal-pts petal)
  ...)

; petal? : Any -> Boolean
; Recognize whether a value is a petal.
(define (petal? x)
  ...)
```

We will not always need the predicate immediately.

But the style should still be to think in that shape.

If a concept is important enough to name, it is usually important enough to ask:

- what constructs it?
- what selects from it?
- what operations belong over it?

## Seed Of Life Example

The Seed of Life rewrite is a good early example because the code improved in a
few specific ways that are worth naming.

### Example 1. One algorithm instead of many step variables

An earlier version spelled out the first ring construction step by step:

```scheme
(define first-step (seed-first A B))
(define cB (car first-step))
(define C  (car (cdr first-step)))

(define step-1 (seed-next k A C B))
(define cC (car step-1))
(define D  (car (cdr step-1)))

(define step-2 (seed-next k A D C))
...
```

This works, but it is noisy.

The noise is not only aesthetic. It hides the real idea:

- there is one first step
- then one repeated step
- the result is an ordered ring of circles and points

The improved version makes that explicit:

```scheme
(define (seed-ring ring base first extra-steps)
  ...)

(define seed-ring-data (seed-ring k A B 4))
(define seed-ring-circles (car seed-ring-data))
(define seed-ring-points  (car (cdr seed-ring-data)))
```

This is better because:

- the code now says there is one ring-building algorithm
- the result is represented as data
- later code can work from the ring data directly
- the repeated pattern is no longer hand-expanded into many nearly identical
  statements

This is the style we want.

### Example 2. Selectors over ad hoc local names

After the ring was turned into data, the next improvement was to add selectors:

```scheme
(define (ring-circle i) (elist/nth seed-ring-circles i))
(define (ring-point i)  (elist/nth seed-ring-points i))
```

That made it possible to stop binding a long list of local names only to unpack
the same structure again later.

This is a small but important shift:

- instead of treating the result as a bag of temporary locals
- treat it as one structured object with a stable access pattern

That is exactly the SICP move: once an object exists, the rest of the program
should use its selectors instead of repeatedly unpacking its representation by
hand.

### Example 3. Require the obvious utilities

The cleanup pass should also remove obviously library-level local helpers.

For example, a polished demo should not keep local definitions of utilities like
`reverse`, `nth`, or a generic record-field accessor if those clearly belong in
shared libraries.

Instead, write the imports you wish existed:

```scheme
(require 'element.anim 'anim)
(require 'element.list 'elist)
(require 'element.record 'record)
```

and then write the code at that level:

```scheme
(define (ring-circle i) (elist/nth seed-ring-circles i))
(define (ring-point i)  (elist/nth seed-ring-points i))
(define petals
  (zip-petals petal-handles petal-point-paths))
```

This is better because the program document stays focused on the demo's actual
ideas, while the generic helper layer is assumed to belong in libraries.

### Example 4. HtDP-style comments on important functions

Once a function matters conceptually, add the contract and purpose right above
it in comments.

For example:

```scheme
; seed-ring : Circle Point Point Nat -> [List [List Circle] [List Point]]
; Build the first ring of the Seed of Life and return the ordered ring circles
; and ring points as data.
(define (seed-ring ring base first extra-steps)
  ...)
```

This is good because the reader sees the role of the function before scanning
the implementation.

### Example 5. The path is authored data

The visible path of the reveal is not the same thing as the scaffold
construction.

That means it should be written as its own data.

In the current version, the petal handles and point paths are written as
authored data over the constructed ring:

```scheme
(define petal-point-paths
  (list
    (list A (ring-point 1))
    (list (ring-point 1) B A)
    ...))
```

This is a good example of code that becomes cleaner once the data layer is
decided correctly.

It also suggests the next SICP-style cleanup step: once the authored data is
stable, package it with a constructor and selectors instead of leaving it as
bare parallel lists forever.

### Example 6. Better names

We also improved names.

One important class of improvement is changing names so they reflect the actual
concept:

- `petal` is better than a vague occurrence abbreviation like `occ`
- `seed-ring-points` is better than a pile of single-letter locals
- `trace-samples-for` is better than a generic helper name that does not say
  what family of samples it produces

This matters because the names teach the design.

The goal is not verbosity for its own sake.

The goal is that the names reveal the layer of abstraction.

## Style Rules

Use these as default rules when writing or refactoring Element Scheme.

### Prefer a function plus data when:

- several top-level definitions are really one repeated pattern
- the code is walking a sequence
- the code is constructing a family of related objects
- the code will later be consumed as a collection anyway

### Prefer explicit data objects when:

- a concept has several fields that belong together
- the later code needs to interpret or replay those fields
- the structure is authored, not merely computed and discarded

Examples:

- petals
- operations
- samples
- scenes
- turtle specifications

When possible, give those objects a standard SICP-style interface:

- a constructor such as `make-petal`
- selectors such as `petal-handle` and `petal-pts`
- a predicate such as `petal?` when the code benefits from explicit recognition

### Prefer concept-level names when:

- the same object is referenced in several later places
- the name is part of the reader's mental model
- the object will likely survive extraction into a library

### Avoid low-level noise such as:

- long chains of `step-1`, `step-2`, `step-3` when the real idea is iteration
- vague abbreviations when the full concept is known
- repeated field unpacking when the code should have a selector
- repeated near-identical construction calls when a small helper would reveal the
  pattern
- local utility redefinitions that obviously belong in libraries

## Cleanup Checklist

Use this as a final pass when cleaning up Element Scheme source.

### Library layer

- if a helper is obviously generic, replace it with a `require`
- prefer assumed shared utilities over local one-off utility definitions
- do not keep local `reverse`, `nth`, field-access, or similar helpers in a
  polished program document unless there is a real reason

### Data and abstraction layer

- replace repeated manual steps with one function over data when possible
- give structured objects explicit constructors and selectors
- add predicates for important data objects when explicit recognition helps
- check whether authored paths, operations, or samples should be represented as
  data

### Naming layer

- rename low-level or accidental names to reflect the concept
- prefer names that tell the reader what abstraction layer they are in

### Readability layer

- remove code that teaches the wrong level of the design
- make the file read like the actual architecture of the program
- keep the visible code focused on the ideas unique to this demo
- add HtDP-style contract and purpose comments above important functions

## Relationship To Specification

This style guide is not separate from the specification work.

They reinforce each other.

The specification helps decide the concept and data layers.

The code style then reflects those decisions in executable form.

That is why the workflow often looks like this:

1. clarify the concept
2. decide the data object
3. define the constructor, selectors, and when useful the predicate
4. define the operations over that object
5. write the Scheme so it reflects those layers directly

That is a very SICP-like way of looking at the work:

- decide the abstraction barrier
- decide the data representation
- define the constructor, selectors, and predicate shape
- then write the operations at the right level

## A Good Test

When a piece of Scheme feels noisy, ask:

1. is this really a data structure pretending to be many separate statements?
2. is this really one algorithm pretending to be many manual steps?
3. does the name reflect the actual concept?
4. would a future reader understand the layer of abstraction immediately?

If the answer is no, the code probably wants refactoring.

## Bottom Line

We want Element Scheme code to look like the design it is implementing.

That usually means:

- fewer repeated hand-written calls
- more deliberate data layers
- more explicit constructors, selectors, and predicates for real objects
- better concept names
- smaller truthful abstractions

The Seed of Life rewrite is an early example of this style in practice, and we
should keep extending this guide as we migrate more demos and extract more
library code.

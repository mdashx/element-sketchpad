# Semiliterate Source Guide

This document explains the current semiliterate source model for Element
Sketchpad source files.

It is written for:

- authors writing demos, lessons, or books
- programmers building libraries and source-loading machinery
- collaborators trying to understand what markdown source files can already mean

## Summary

Element Sketchpad uses a **markdown-authored source format**.

The first version is intentionally simple:

- markdown is the source container
- only explicit fenced code blocks are executable
- the recognized executable fence labels are `metadata`, `cc`, and `scheme`
- all Scheme blocks are concatenated before evaluation
- prose stays prose and is ignored by the evaluator

This is a semiliterate source model:

- explanation and code may live in the same file
- helper definitions may appear later in the file than their first use
- the runtime still evaluates extracted language inputs, not the markdown itself

The intention is **not** to become a full tangle/weave system.

The intention is to let source artifacts contain multiple kinds of thought side by
side, including:

- English prose
- mathematical notation
- formal specification notation
- construction-calculus content
- Element Scheme code

with the executable parts living in explicit blocks and the non-executable parts
remaining part of the same authoritative source artifact.

## What The System Can Do

### 1. One readable source artifact

A single markdown file may contain:

- headings
- prose
- lists
- diagrams
- `metadata` fences
- `cc` fences
- `scheme` fences

That means one file can explain a construction while also being the source of
that construction.

### 2. Multiple Scheme blocks

A file may contain more than one `scheme` fence.

Those blocks are collected in document order and concatenated into one synthetic
Scheme program before evaluation.

That means a file may look like this:

````md
# Demo

```scheme
(main-figure)
```

Some explanation of the helper.

```scheme
(define (main-figure)
  ...)
```
````

and the runtime will treat the file-level Scheme source as:

```scheme
(main-figure)

(define (main-figure)
  ...)
```

This is the key semiliterate capability in the current design.

### 3. Separate executable channels

The current model keeps the executable languages separate:

- `metadata` blocks are collected together
- `cc` blocks are collected together
- `scheme` blocks are collected together

This avoids inventing a second evaluator.

Instead, markdown is a source-loading adapter in front of the existing runtime.

### 4. Prose anywhere

Prose may appear before, between, or after executable blocks.

That means authors can organize a file around:

- explanation first
- code first
- alternating prose and code
- concept-first exposition with helper definitions later

## What The System Does Not Yet Do

The current semiliterate model is deliberately narrow.

It does **not** yet provide:

- named code chunks
- selective chunk inclusion
- multiple tangled outputs from one document
- arbitrary executable fence languages
- true weave/tangle dependency graphs
- mixed fine-grained execution of prose/code while scanning the markdown file

In other words, this is not Knuth-style literate programming in full generality,
and it is not trying to become that.

It is a simpler authoring surface built around markdown plus extracted executable
blocks, with room for prose, notation, and specification content to live in the
same file.

## Author Model

For authors, the right mental model is:

1. write markdown normally
2. put executable content only in explicit fenced blocks
3. use `metadata` for artifact metadata
4. use `cc` for construction-calculus content
5. use `scheme` for Element Scheme content
6. rely on file-level Scheme concatenation when helper placement is clearer later

The author should think:

> This markdown file is the source artifact.

not:

> This markdown file is commentary around some other hidden source file.

## Programmer Model

For programmers, the right mental model is:

1. parse markdown into blocks
2. identify executable fences by exact info-string label
3. extract `metadata`, `cc`, and `scheme` block bodies
4. concatenate all `scheme` bodies in document order
5. feed the extracted sources into the existing parse/evaluate pipeline
6. remap diagnostics back to markdown source lines

The important engineering decision is that markdown lives at the **source-loading
boundary**, not inside the deep language runtime.

That means:

- the Scheme reader stays a Scheme reader
- the construction parser stays a construction parser
- markdown adds an extraction pass rather than a second execution engine

## Relation To Existing Lesson Files

The current system already established a useful intermediate step before markdown:

- explicit `metadata:`
- explicit `construction:`
- explicit `scheme:`

inside one editable lesson artifact.

That earlier work matters because the markdown format is not replacing the idea of
those sections.

It is wrapping them in a more readable container.

So the migration path is:

1. one editable lesson/source artifact
2. explicit metadata/construction/scheme sections
3. markdown as the author-facing container for those same executable channels

## Current Repository Direction

This repository is using the markdown source model as a real source format.

The main public reference files are:


The first migrated public demo source is:

- [src/demos/1-seed-of-life-reveal.md](../src/demos/1-seed-of-life-reveal.md)

That file shows the intended pattern:

- prose as ordinary markdown
- metadata in a `metadata` fence
- executable code only in `scheme` fences
- multiple Scheme blocks allowed
- concept prose and program prose living directly alongside the code

## Practical Rules For This Repo

For now, the practical house rules should be:

- put narrative explanation in markdown prose, not in Scheme comments
- keep executable content inside labeled fences only
- prefer multiple small `scheme` blocks when they clarify the exposition
- treat the whole file as the unit of Scheme concatenation
- do not assume full tangle/weave features that do not exist yet

## Capabilities At A Glance

- Can mix prose and code in one source file: yes
- Can have multiple Scheme blocks: yes
- Can define helpers later than first use: yes, via concatenation
- Can use markdown as the authoritative source artifact: yes
- Can keep prose, notation, and code in one authoritative source file: yes
- Can execute arbitrary prose-adjacent markdown directly: no
- Can do named literate chunks and selective weaving: not yet

## Short Example

````md
# Equilateral Construction

We first state the idea in prose.

```metadata
id: equilateral-demo
title: Equilateral Construction
```

```scheme
(draw-main)
```

Now we explain the helper more carefully.

```scheme
(define (draw-main)
  (define A (point))
  (define B (point))
  ...)
```
````

That is a valid example of the current literate source capability:

- one markdown artifact
- prose interleaved with code
- helper defined later
- runtime still evaluating a concatenated Scheme program

# Element Reveal Library

This file is an Element Scheme library document.

It is the first extracted piece of reusable reveal machinery taken from the demo
sources.

The purpose of this library is to hold the small authored-operation language for
trace-and-erase style reveals, together with the occurrence and build objects
that those operations act on.

```metadata
id: library-element-reveal
title: Element Reveal Library
ink: manual
```

## Intent

Many graphics demos do the same higher-level thing:

- keep some authored visible occurrences
- interpret reveal operations over those occurrences
- replay those operations through animation samples

That machinery should not live separately inside every demo.

This library extracts that machinery into one place.

## Setup

This library depends on the small assumed utility layer for list and record
access.

```scheme
(require 'element.list 'elist)
(require 'element.record 'record)
```

## 1. `Occurrence Data`

The first concept is the visible occurrence.

An occurrence is the thing a reveal system actually acts on. It has a drawing
handle and an authored point path.

```text
Occurrence
  handle: Handle
  pts: seq Point
```

In the current implementation, the reveal interpreter supports occurrence paths
of length 2 or 3. That is a limitation of the current `draw-occ`
implementation, not part of the larger concept of an occurrence in principle.

```scheme
; make-occ : Handle [Listof Point] -> Occurrence
; Package one visible authored occurrence.
(define (make-occ handle pts)
  (list
    (list 'handle handle)
    (list 'pts pts)))

; occ-handle : Occurrence -> Handle
; Extract the drawing handle of an occurrence.
(define (occ-handle occ) (record/field occ 'handle))

; occ-pts : Occurrence -> [Listof Point]
; Extract the authored path points of an occurrence.
(define (occ-pts occ) (record/field occ 'pts))

; draw-occ : Occurrence -> Any
; Draw one occurrence along its authored point path.
(define (draw-occ occ)
  (let ((h   (occ-handle occ))
        (pts (occ-pts occ)))
    (if (null? (cdr (cdr pts)))
        (draw h (car pts) (car (cdr pts)))
        (draw h (car pts) (car (cdr pts)) (car (cdr (cdr pts)))))))
```

## 2. `Reveal Build`

The second concept is the build object that reveal operations run against.

It carries:

- the base scaffold objects
- the visible authored occurrences

```text
RevealBuild
  base: seq Handle
  occurrences: seq Occurrence
```

```scheme
; make-build : [Listof Handle] [Listof Occurrence] -> RevealBuild
; Package the scaffold handles and visible occurrences as one reveal build.
(define (make-build base occs)
  (list
    (list 'base base)
    (list 'occurrences occs)))

; build-base : RevealBuild -> [Listof Handle]
; Extract the base scaffold handles.
(define (build-base build) (record/field build 'base))

; build-occurrences : RevealBuild -> [Listof Occurrence]
; Extract the visible authored occurrences.
(define (build-occurrences build) (record/field build 'occurrences))
```

## 3. `Reveal Operations`

The final concept is the small authored operation language.

These operations are not geometry. They are instructions about how to reveal or
erase already-authored visible occurrences.

```text
OPKIND ::= show-trace | erase-trace | erase-base

RevealOp
  kind: OPKIND
  idx: ℕ
  value: Value
where
  (kind = show-trace ⇒ value ∈ Color)
```

```scheme
; make-op : Symbol Nat Any -> RevealOp
; Package one authored reveal operation.
(define (make-op kind idx value)
  (list
    (list 'kind kind)
    (list 'idx idx)
    (list 'value value)))

; op-kind : RevealOp -> Symbol
; Extract the operation kind.
(define (op-kind op) (record/field op 'kind))

; op-idx : RevealOp -> Nat
; Extract the addressed index.
(define (op-idx op) (record/field op 'idx))

; op-value : RevealOp -> Any
; Extract the payload value.
(define (op-value op) (record/field op 'value))

; show-trace : Nat Color -> RevealOp
; Create an operation that draws one occurrence in the given color.
(define (show-trace idx col) (make-op 'show-trace idx col))

; erase-trace : Nat -> RevealOp
; Create an operation that erases one visible occurrence.
(define (erase-trace idx) (make-op 'erase-trace idx #f))

; erase-base : Nat -> RevealOp
; Create an operation that erases one base scaffold handle.
(define (erase-base idx) (make-op 'erase-base idx #f))

; run-op : RevealBuild RevealOp -> Any
; Interpret one authored reveal operation against a reveal build.
(define (run-op build op)
  (let ((kind (op-kind op))
        (idx  (op-idx op))
        (val  (op-value op)))
    (if (eq? kind 'show-trace)
        (let ((occ (elist/nth (build-occurrences build) idx)))
          (begin
            (draw-occ occ)
            (color (occ-handle occ) val)
            (glow (occ-handle occ))))
        (if (eq? kind 'erase-trace)
            (erase (occ-handle (elist/nth (build-occurrences build) idx)))
            (if (eq? kind 'erase-base)
                (erase (elist/nth (build-base build) idx))
                0)))))

; run-ops : RevealBuild [Listof RevealOp] -> Any
; Interpret a sequence of authored reveal operations.
(define (run-ops build ops)
  (if (null? ops) 0
      (begin
        (run-op build (car ops))
        (run-ops build (cdr ops)))))
```

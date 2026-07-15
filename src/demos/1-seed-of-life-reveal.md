# 1 — Seed of Life Reveal

This file is an Element Scheme program document.

It is a living specification and an executable source artifact at the same time.

It runs inside Element Sketchpad, and the program authored here is Element
Scheme.

```metadata
id: demo-1-seed-of-life-reveal
title: 1 — Seed of Life Reveal
ink: manual
```

## Intent

This demo builds the Seed of Life once, then traces one authored path across the
flower three times in different colors, and finally erases that path in reverse.

The important design choice is that the visible traced arcs are treated as
explicit authored occurrences with stable handles. That gives the demo a precise
construction object, a precise reveal order, and a precise erase order.

## Setup

The setup is simple. We require the animation library and define the few tiny
helpers the rest of the file uses through the assumed library layer.

```scheme
(require 'element.anim 'anim)
(require 'element.list 'elist)
(require 'element.reveal 'reveal)
```

## 1. `Seed Construction`

The Seed of Life in this demo has two layers:

- the scaffold circles that generate the figure
- the ordered visible petal occurrences that define the traced path

The operational principle of the scaffold is simple: draw the next circle, take
the next intersection point, and continue around the ring. The operational
principle of the visible path is also simple: keep the petal occurrences as
explicit authored data, separate from the scaffold that generated them.

That separation is the main conceptual move in this demo.

```text
Petal
  handle: Circle
  pts: seq Point
where
  # pts = 2 ∨ # pts = 3

Seed
  base: seq Circle
  occurrences: seq Petal
where
  # base = 7
  # occurrences = 9
```

We start with the two givens and the base circle. Then we define the small
construction steps that drive the first ring.

```scheme
(define A (point))
(define B (point))

(define k (circle A B))

; seed-first : Point Point -> [List Circle Point]
; Draw the first ring circle from the initial segment and return the new circle
; together with the next ring point.
(define (seed-first base first)
  (define c (circle first base))
  (define next (cross (circle base first) c either))
  (list c next))

; seed-next : Circle Point Point Point -> [List Circle Point]
; Draw one more ring circle and return that circle together with the next ring
; point found on the scaffold ring.
(define (seed-next ring base current previous)
  (define c (circle current base))
  (define next (cross ring c (far previous)))
  (list c next))
```

The next helper turns those local steps into the actual ring-construction
algorithm. It returns the ring circles and ring points as ordered data, so the
rest of the section can work from the construction result instead of continuing
with hand-written step variables.

```scheme

; seed-ring : Circle Point Point Nat -> [List [List Circle] [List Point]]
; Build the first ring of the Seed of Life and return the ordered ring circles
; and ring points as data.
(define (seed-ring ring base first extra-steps)
  (define first-step (seed-first base first))
  (define first-circle (car first-step))
  (define first-point  (car (cdr first-step)))

  (define (loop previous current remaining circles points)
    (if (= remaining 0)
        (list (elist/reverse circles) (elist/reverse points))
        (let ((step (seed-next ring base current previous)))
          (loop
            current
            (car (cdr step))
            (- remaining 1)
            (cons (car step) circles)
            (cons (car (cdr step)) points)))))

  (loop first first-point extra-steps (list first-circle) (list first-point)))

(define seed-ring-data (seed-ring k A B 4))
(define seed-ring-circles (car seed-ring-data))
(define seed-ring-points  (car (cdr seed-ring-data)))

; ring-circle : Nat -> Circle
; Look up the ith constructed ring circle.
(define (ring-circle i) (elist/nth seed-ring-circles i))

; ring-point : Nat -> Point
; Look up the ith constructed ring point.
(define (ring-point i)  (elist/nth seed-ring-points i))
```

With the ring built, the remaining job is to author the visible petal
occurrences. This is where the prior-art path matters: the path is not inferred
from the construction automatically. It is written down as explicit occurrence
data.

```scheme

(define cG (circle (ring-point 4) A))

(define petal-handles
  (list
    (circle (ring-point 2) A)
    (circle (ring-point 0) A)
    (circle (ring-point 4) A)
    (circle (ring-point 1) A)
    (circle (ring-point 3) A)
    (circle B A)
    (circle (ring-point 1) A)
    (circle (ring-point 4) A)
    (circle (ring-point 2) A)))

(define petal-point-paths
  (list
    (list A (ring-point 1))
    (list (ring-point 1) B A)
    (list B A)
    (list A (ring-point 2))
    (list (ring-point 2) (ring-point 4) A)
    (list (ring-point 4) (ring-point 0) A)
    (list (ring-point 0) A)
    (list A (ring-point 3))
    (list (ring-point 3) A)))

; zip-petals : [Listof Circle] [Listof [Listof Point]] -> [Listof Petal]
; Combine the authored petal handles and point paths into petal objects.
(define (zip-petals handles paths)
  (if (null? handles) (list)
      (cons
        (reveal/make-occ (car handles) (car paths))
        (zip-petals (cdr handles) (cdr paths)))))

(define petals (zip-petals petal-handles petal-point-paths))
(define scaffold
  (list
    k
    (ring-circle 0)
    (ring-circle 1)
    (ring-circle 2)
    (ring-circle 3)
    (ring-circle 4)
    cG))

; make-seed : [Listof Circle] [Listof Petal] -> Seed
; Package the scaffold circles and visible petal occurrences as one seed object.
(define (make-seed base occs)
  (reveal/make-build base occs))

(define seed (make-seed scaffold petals))
```

## 2. `Reveal Operations`

The animation layer does not manipulate the construction directly.

Instead, it uses the reveal library's small authored operation language over the
constructed seed.

This keeps the reveal logic symbolic and authored, while the geometry remains in
the construction.

This part of the demo now only supplies color choices and authored operation
data. The operation objects and their interpreter live in the library.

```scheme
(define FLOWER0 "#ca2493")
(define FLOWER1 "#6df7ff")
(define FLOWER2 "#ffd86e")
(define CENTER  "#bdca24")
(define SCAFFOLD "#2a3350")
```

## 3. `Animation And Playback`

The animation is a named sequence of samples over one stable seed object.

The trace pass is authored three times in different colors over the same path.
The erase pass is authored in reverse traced order and then clears the scaffold.

That means the animation owns sequencing, but not geometric truth. The geometry
is already settled by the construction.

We first author the trace samples and the reverse erase samples as data. These
are the per-beat instructions that the animation library will play back.

```scheme
; trace-samples-for : Color Symbol -> [Listof Sample]
; Build the forward trace samples for one color pass over the authored path.
(define (trace-samples-for color prefix)
  (list
    (anim/make-sample prefix (list (reveal/show-trace 0 color)))
    (anim/make-sample prefix (list (reveal/show-trace 1 color)))
    (anim/make-sample prefix (list (reveal/show-trace 2 color)))
    (anim/make-sample prefix (list (reveal/show-trace 3 color)))
    (anim/make-sample prefix (list (reveal/show-trace 4 color)))
    (anim/make-sample prefix (list (reveal/show-trace 5 color)))
    (anim/make-sample prefix (list (reveal/show-trace 6 color)))
    (anim/make-sample prefix (list (reveal/show-trace 7 color)))
    (anim/make-sample prefix (list (reveal/show-trace 8 color)))))

; trace-erase-samples : [Listof Sample]
; The reverse authored trace-erasure sequence followed by scaffold cleanup.
(define trace-erase-samples
  (list
    (anim/make-sample 'erase-8 (list (reveal/erase-trace 8)))
    (anim/make-sample 'erase-7 (list (reveal/erase-trace 7)))
    (anim/make-sample 'erase-6 (list (reveal/erase-trace 6)))
    (anim/make-sample 'erase-5 (list (reveal/erase-trace 5)))
    (anim/make-sample 'erase-4 (list (reveal/erase-trace 4)))
    (anim/make-sample 'erase-3 (list (reveal/erase-trace 3)))
    (anim/make-sample 'erase-2 (list (reveal/erase-trace 2)))
    (anim/make-sample 'erase-1 (list (reveal/erase-trace 1)))
    (anim/make-sample 'erase-0 (list (reveal/erase-trace 0)))
    (anim/make-sample
      'erase-base
      (list
        (reveal/erase-base 6)
        (reveal/erase-base 5)
        (reveal/erase-base 4)
        (reveal/erase-base 3)
        (reveal/erase-base 2)
        (reveal/erase-base 1)
        (reveal/erase-base 0)))))
```

Once those samples exist, the rest is just assembly and playback: name the
animations, draw the scaffold once, and run the trace passes followed by the
reverse erase pass.

```scheme

(define trace-anim-0
  (anim/make-anim 'trace-0 seed (trace-samples-for FLOWER0 'trace0)))

(define trace-anim-1
  (anim/make-anim 'trace-1 seed (trace-samples-for FLOWER1 'trace1)))

(define trace-anim-2
  (anim/make-anim 'trace-2 seed (trace-samples-for FLOWER2 'trace2)))

(define trace-erase-anim
  (anim/make-anim 'trace-erase seed trace-erase-samples))

(draw A)
(color A CENTER)
(glow A)

(for-each
  (lambda (c)
    (draw c)
    (color c SCAFFOLD))
  scaffold)

(anim/run-playback (anim/play-animation trace-anim-0 1))
(anim/run-playback (anim/play-animation trace-anim-1 1))
(anim/run-playback (anim/play-animation trace-anim-2 1))
(anim/run-playback (anim/play-animation trace-erase-anim 1))
```

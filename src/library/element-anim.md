# Element Animation Library

This file is an Element Scheme library document.

It extracts the first reusable animation layer from the demo and sample
programs.

The purpose of this library is to hold the small data model for samples,
animations, and playbacks, together with the simple runner that maps samples
onto beats.

```metadata
id: library-element-anim
title: Element Animation Library
ink: manual
```

## Intent

Many graphics demos do the same higher-level thing:

- author ordered samples as symbolic steps
- package those samples over one stable construction
- map that sample sequence onto beats
- run the resulting playback

That machinery should not live separately inside every demo.

This library extracts that machinery into one place.

## Setup

This library depends on the small assumed utility layer for list and record
access.

```scheme
(require 'element.list 'elist)
(require 'element.record 'record)
```

## 1. `Sample Data`

The first concept is the authored sample.

A sample is one named beat-sized step in an animation. It owns an ordered list
of semantic operations.

```text
Sample
  id: Symbol
  ops: seq Op
```

```scheme
; make-sample : Symbol [Listof Op] -> Sample
; Package one named authored sample.
(define (make-sample id ops)
  (list
    (list 'id id)
    (list 'ops ops)))

; sample-id : Sample -> Symbol
; Extract the sample identifier.
(define (sample-id sample) (record/field sample 'id))

; sample-ops : Sample -> [Listof Op]
; Extract the operations owned by a sample.
(define (sample-ops sample) (record/field sample 'ops))
```

## 2. `Animation Data`

The second concept is the animation object.

An animation keeps one stable construction payload together with the ordered
sample sequence that should be played over that construction.

```text
Animation
  id: Symbol
  construction: Any
  samples: seq Sample
```

```scheme
; make-anim : Symbol Any [Listof Sample] -> Animation
; Package one named animation over a stable construction payload.
(define (make-anim id construction samples)
  (list
    (list 'id id)
    (list 'construction construction)
    (list 'samples samples)))

; anim-id : Animation -> Symbol
; Extract the animation identifier.
(define (anim-id anim) (record/field anim 'id))

; anim-construction : Animation -> Any
; Extract the stable construction payload.
(define (anim-construction anim) (record/field anim 'construction))

; anim-samples : Animation -> [Listof Sample]
; Extract the ordered authored sample sequence.
(define (anim-samples anim) (record/field anim 'samples))
```

## 3. `Playback Data`

The third concept is the playback object.

`play-animation` does not immediately run anything. It returns a playback object
that says how an animation's authored sample sequence should be traversed on the
beat grid.

```text
Playback
  animation: Animation
  beats-per-sample: ℕ
where
  beats-per-sample >= 1
```

```scheme
; make-playback : Animation Nat -> Playback
; Package one animation together with its playback rate.
(define (make-playback anim beats-per-sample)
  (list
    (list 'animation anim)
    (list 'beats-per-sample beats-per-sample)))

; playback-animation : Playback -> Animation
; Extract the animation carried by a playback.
(define (playback-animation playback) (record/field playback 'animation))

; playback-beats-per-sample : Playback -> Nat
; Extract the beat rate used to advance the playback.
(define (playback-beats-per-sample playback)
  (record/field playback 'beats-per-sample))

; play-animation : Animation Nat -> Playback
; Return a playback object rather than running the animation immediately.
(define (play-animation anim beats-per-sample)
  (make-playback anim beats-per-sample))
```

## 4. `Playback Interpretation`

The final concept is the runner that maps samples onto beats.

The operational principle is simple:

- on beats divisible by the playback rate, advance to the next sample
- between those beats, contribute nothing new
- when the sample list ends, wrap around

That is the minimal reusable playback discipline we have been using in the
demo code.

```scheme
; list-length : [Listof Any] -> Nat
; Count the length of a list.
(define (list-length lst)
  (if (null? lst) 0
      (+ 1 (list-length (cdr lst)))))

; modn : Nat Nat -> Nat
; Return the remainder of n divided by d.
(define (modn n d)
  (- n (* d (qfloor n d))))

; playback-sample-at-beat : Playback Nat -> Sample or #f
; Return the sample that should fire on this beat, if any.
(define (playback-sample-at-beat playback pulse)
  (let ((rate    (playback-beats-per-sample playback))
        (samples (anim-samples (playback-animation playback))))
    (if (= (modn pulse rate) 0)
        (let ((count (list-length samples)))
          (elist/nth samples (modn (- (qfloor pulse rate) 1) count)))
        #f)))

; run-playback : Playback -> Any
; Run one playback over exactly one traversal of its authored sample sequence.
(define (run-playback playback)
  (define samples (anim-samples (playback-animation playback)))
  (define total-beats
    (* (list-length samples) (playback-beats-per-sample playback)))

  (define (loop pulse)
    (if (> pulse total-beats) 0
        (let ((sample (playback-sample-at-beat playback pulse)))
          (if sample
              (beat "" (run-ops (anim-construction (playback-animation playback))
                                (sample-ops sample)))
              (beat ""))
          (loop (+ pulse 1)))))

  (loop 1))
```

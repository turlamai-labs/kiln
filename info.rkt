#lang info

(define name "kiln")
(define collection 'multi)
(define version "0.0.1")
(define pkg-desc "Kiln experimental embedded Racket compiler and development toolkit")
(define pkg-authors '(turlamai))
(define license 'MIT)
(define deps '(["base" #:version "9.3"] "nanopass"))
(define build-deps '("rackunit-lib" "scribble-lib" "racket-doc"))
(define test-omit-paths '("build"))

#lang racket/base
(require racket/file "project.rkt" "project-run.rkt")
(module+ main
  (define root (make-temporary-file "kiln-run-smoke-~a" 'directory))
  (dynamic-wind void
    (lambda ()
      (define project (build-path root "hello"))
      (unless (equal? (hash-ref (new-project project) 'status) "ok") (error 'smoke "new failed"))
      (define positive (run-project project 42))
      (unless (equal? (hash-ref positive 'status) "ok") (error 'smoke "run failed: ~a" positive))
      (define negative (run-project project 43))
      (unless (and (equal? (hash-ref negative 'status) "failed")
                   (equal? (hash-ref (car (hash-ref negative 'diagnostics)) 'code)
                           "KILN_RUN_OBSERVER_OR_SIMULATOR_FAILED"))
        (error 'smoke "wrong expected value did not fail: ~a" negative))
      (unless (= (length (directory-list project)) 2) (error 'smoke "unexpected project writes")))
    (lambda () (delete-directory/files root))))

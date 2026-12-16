#lang racket/base
(require racket/file racket/system)
(provide bounded-exit)
;; Linux-only subprocess helper with real file descriptors and bounded wait.
(define (bounded-exit seconds exe . xs)
  (define log (make-temporary-file "kiln-qemu-log-~a"))
  (dynamic-wind void
    (lambda ()
      (define result
        (call-with-output-file log
          (lambda (out)
            (call-with-input-file "/dev/null"
              (lambda (in)
                (define-values (process _out _in _err)
                  (apply subprocess out in out exe xs))
                (dynamic-wind
                  void
                  (lambda ()
                    (if (sync/timeout seconds process)
                        (subprocess-status process)
                        124))
                  (lambda ()
                    (when (eq? (subprocess-status process) 'running)
                      (subprocess-kill process #t))
                    (subprocess-wait process))))))
          #:exists 'truncate))
      (display (file->string log))
      (flush-output)
      result)
    (lambda () (delete-file log))))

#lang racket/base
(module+ test
  (require rackunit racket/file racket/string
           "../kiln-tools/bounded-process.rkt")

  ;; This helper currently targets Linux only. /proc lets the interrupted
  ;; wait test distinguish a returned status from an unreaped child exit.
  (when (and (eq? (system-type 'os) 'unix)
             (directory-exists? "/proc/self"))
    (define sh (find-executable-path "sh"))
    (unless sh (error 'bounded-process-test "sh is required on Linux"))

    (define (capture seconds . args)
      (define out (open-output-string))
      (define status
        (parameterize ([current-output-port out])
          (apply bounded-exit seconds sh args)))
      (values status (get-output-string out)))

    (define-values (success output)
      (capture 5 "-c" "printf stdout; printf stderr >&2"))
    (check-equal? success 0)
    (check-equal? output "stdoutstderr")
    (define-values (failure failure-output)
      (capture 5 "-c" "printf failed >&2; exit 17"))
    (check-equal? failure 17)
    (check-equal? failure-output "failed")
    (define-values (timeout-status _timeout-output)
      (capture 1 "-c" "exec sleep 10"))
    (check-equal? timeout-status 124)

    (define root (make-temporary-file "kiln-process-test-~a" 'directory))
    (dynamic-wind
      void
      (lambda ()
        (define pid-file (build-path root "pid"))
        (define result (box 'pending))
        (define worker
          (thread
           (lambda ()
             (set-box!
              result
              (with-handlers ([exn:break? (lambda (_) 'interrupted)])
                (define-values (status _log)
                  (capture 20 "-c"
                           "printf '%s\\n' \"$$\" > \"$1\"; exec sleep 10"
                           "kiln-test" (path->string pid-file)))
                status)))))
        (define deadline (+ (current-inexact-monotonic-milliseconds) 5000))
        (define pid
          (let loop ()
            (define candidate
              (and (file-exists? pid-file)
                   (string->number (string-trim (file->string pid-file)))))
            (cond [(exact-positive-integer? candidate) candidate]
                  [(< (current-inexact-monotonic-milliseconds) deadline)
                   (sleep 0.01)
                   (loop)]
                  [else #f])))
        (check-not-false pid "child must start before interrupting the wait")
        (define proc-dir (and pid (build-path "/proc" (number->string pid))))
        (when proc-dir
          (check-true (directory-exists? proc-dir) "child must be alive"))
        (break-thread worker)
        (check-not-false (sync/timeout 5 worker) "interrupted wait must return")
        (check-equal? (unbox result) 'interrupted)
        (when proc-dir
          (check-false (directory-exists? proc-dir)
                       "interrupted wait must kill and reap the child")))
      (lambda () (delete-directory/files root)))))

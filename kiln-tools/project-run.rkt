#lang racket/base
(require racket/file racket/port racket/system racket/runtime-path
         "project-check.rkt" "source-driver.rkt" "bounded-process.rkt")
(provide run-project)
(define-runtime-path startup "../kiln-runtime/experiment/cortex-m4/startup.S")
(define-runtime-path observer "../kiln-runtime/experiment/cortex-m4/qemu-observer.S")
(define-runtime-path script "../kiln-runtime/experiment/cortex-m4/qemu-link.ld")
(define (failure status code)
  (hasheq 'schema_version 1 'operation "run" 'status status
          'diagnostics (list (hasheq 'code code 'severity "error"))))
;; The expected integer is explicitly provided by the caller, not inferred
;; from the same compiler. Build a separate, temporary simulator-only image.
(define (run-project directory expected #:resolve [resolve find-executable-path])
  (cond
    [(not (and (exact-integer? expected) (<= (- (expt 2 31)) expected (sub1 (expt 2 31)))))
     (failure "invalid_request" "KILN_EXPECTED_INVALID")]
    [(not (and (eq? (system-type 'os) 'unix) (file-exists? "/dev/null")))
     (failure "rejected" "KILN_RUN_HOST_UNSUPPORTED")]
    [else
     (call-with-project directory "run"
       (lambda (source entry width)
         (cond
           [(not (= width 32)) (failure "rejected" "KILN_BUILD_WIDTH_UNSUPPORTED")]
           [else
            (define opt (resolve "opt-20"))
            (define clang (resolve "clang-20"))
            (define lld (resolve "ld.lld-20"))
            (define qemu (resolve "qemu-system-arm"))
            (if (not (and opt clang lld qemu))
                (failure "failed" "KILN_TOOL_MISSING")
                (with-handlers ([exn:fail? (lambda (_) (failure "failed" "KILN_RUN_FAILED"))])
                  (parameterize ([current-output-port (open-output-nowhere)]
                                 [current-error-port (open-output-nowhere)])
                    (simulate source entry width expected opt clang lld qemu))))])))]))
(define (simulate source entry width expected opt clang lld qemu)
  (define dir (make-temporary-file "kiln-run-~a" 'directory))
  (dynamic-wind void
    (lambda ()
      (define ir (build-path dir "main.ll"))
      (define obj (build-path dir "main.o"))
      (define start (build-path dir "startup.o"))
      (define obs (build-path dir "observer.o"))
      (define elf (build-path dir "sim.elf"))
      (define flags '("--target=arm-none-eabi" "-mcpu=cortex-m4" "-mthumb" "-mfloat-abi=soft"))
      (define (run! exe . args)
        (unless (zero? (apply bounded-exit 30 exe args)) (error 'run-project "tool failed")))
      (define (compile! . args) (apply run! clang (append flags args)))
      (display-to-file (source-compilation-llvm
                        (compile-trusted-source source #:entry entry #:width width))
                       ir #:exists 'error)
      (run! opt "-passes=verify" "-disable-output" ir)
      (compile! "-O0" "-Wno-override-module" "-c" ir "-o" obj)
      (compile! "-DKILN_QEMU_TEST" "-c" startup "-o" start)
      (compile! (format "-DKILN_EXPECTED=~a" expected) "-c" observer "-o" obs)
      (run! lld "--no-undefined" "--fatal-warnings" "-T" script start obj obs "-o" elf)
      (define status (bounded-exit 10 qemu
                       "-M" "mps2-an386" "-cpu" "cortex-m4" "-nographic"
                       "-monitor" "none" "-serial" "none"
                       "-semihosting-config" "enable=on,target=native" "-kernel" elf))
      (cond
        [(zero? status)
         (hasheq 'schema_version 1 'operation "run" 'status "ok"
                 'target "qemu-mps2-an386" 'expected expected
                 'observer_verified #t 'hardware_verified #f 'diagnostics '())]
        [(= status 124) (failure "failed" "KILN_RUN_TIMEOUT")]
        [else (failure "failed" "KILN_RUN_OBSERVER_OR_SIMULATOR_FAILED")]))
    (lambda () (delete-directory/files dir))))

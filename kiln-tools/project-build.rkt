#lang racket/base
(require racket/file racket/port racket/system racket/runtime-path
         "project-check.rkt" "source-driver.rkt" "size-report.rkt")
(provide build-project)
(define-runtime-path startup "../kiln-runtime/experiment/cortex-m4/startup.S")
(define-runtime-path script "../kiln-runtime/experiment/cortex-m4/link.ld")
(define (fail status code)
  (hasheq 'schema_version 1 'operation "build" 'status status
          'diagnostics (list (hasheq 'code code 'severity "error"))))
(define (compile-image source entry width output opt clang lld)
  (define dir (make-temporary-file "kiln-build-~a" 'directory))
  (dynamic-wind void
    (lambda ()
      (define ir (build-path dir "main.ll"))
      (define obj (build-path dir "main.o"))
      (define start (build-path dir "startup.o"))
      (define elf (build-path dir "firmware.elf"))
      (define flags '("--target=arm-none-eabi" "-mcpu=cortex-m4" "-mthumb" "-mfloat-abi=soft"))
      (define (run! exe . args)
        (unless (apply system* exe args) (error 'build-project "tool failed")))
      (display-to-file (source-compilation-llvm
                        (compile-trusted-source source #:entry entry #:width width))
                       ir #:exists 'error)
      (run! opt "-passes=verify" "-disable-output" ir)
      (apply run! clang (append flags (list "-O0" "-Wno-override-module" "-c" ir "-o" obj)))
      (apply run! clang (append flags (list "-c" startup "-o" start)))
      (run! lld "--no-undefined" "--fatal-warnings" "-T" script start obj "-o" elf)
      (define resources (synthetic-cortex-m4-resources elf))
      (if (equal? (hash-ref resources 'status) "ok")
          (begin
            (copy-file elf output #f)
            (hasheq 'schema_version 1 'operation "build" 'status "ok"
                    'target "synthetic-cortex-m4" 'optimization "O0"
                    'artifact (path->string output)
                    'resources resources
                    'execution_verified #f 'diagnostics '()))
          (fail "failed" "KILN_BUILD_ELF_INVALID")))
    (lambda () (delete-directory/files dir))))
(define (build-project directory destination #:resolve [resolve find-executable-path])
  (if (not (path-string? destination))
      (fail "invalid_request" "KILN_INVALID_REQUEST")
      (call-with-project directory "build"
        (lambda (source entry width)
          (define output (path->complete-path destination))
          (cond
            [(not (= width 32)) (fail "rejected" "KILN_BUILD_WIDTH_UNSUPPORTED")]
            [(or (file-exists? output) (directory-exists? output) (link-exists? output))
             (fail "rejected" "KILN_OUTPUT_EXISTS")]
            [else
             (define opt (resolve "opt-20"))
             (define clang (resolve "clang-20"))
             (define lld (resolve "ld.lld-20"))
             (if (not (and opt clang lld))
                 (fail "failed" "KILN_TOOL_MISSING")
                 (with-handlers ([exn:fail:filesystem? (lambda (_) (fail "failed" "KILN_BUILD_IO"))]
                                 [exn:fail? (lambda (_) (fail "failed" "KILN_BUILD_FAILED"))])
                   (parameterize ([current-output-port (open-output-nowhere)]
                                  [current-error-port (open-output-nowhere)])
                     (compile-image source entry width output opt clang lld))))])))))

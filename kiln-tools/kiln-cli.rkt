#lang racket/base
(require json racket/match "source-check.rkt" "elf-report.rkt"
         "source-check-cli.rkt" "elf-report-cli.rkt" "doctor.rkt" "project.rkt" "project-check.rkt" "project-build.rkt" "size-report.rkt" "project-run.rkt")
(provide kiln-capabilities run-kiln-cli)
(define (kiln-capabilities)
  (hasheq 'schema_version 1 'operation "capabilities" 'status "ok"
          'maturity "experimental"
          'operations '("capabilities" "doctor" "check" "elf-resources" "new" "check-project" "build" "size" "run")
          'source_check (source-check-capabilities)
          'elf_resources (elf-report-capabilities)
          'hardware_operations #f 'writes_artifacts #t
          'project_creation (hasheq 'explicit_destination_required #t 'overwrites_existing #f)))
(define (run-kiln-cli argv)
  (match (vector->list argv)
    [(or (list "capabilities") (list "capabilities" "--json"))
     (write-json (kiln-capabilities)) (newline) 0]
    [(or (list "doctor") (list "doctor" "--json"))
     (write-json (doctor-report)) (newline) 0]
    [(list "new" destination)
     (define result (new-project destination))
     (write-json result) (newline)
     (cond [(equal? (hash-ref result 'status) "ok") 0]
           [(equal? (hash-ref result 'status) "invalid_request") 2]
           [else 1])]
    [(list "check-project" directory)
     (define result (check-project directory))
     (write-json result) (newline)
     (cond [(equal? (hash-ref result 'status) "ok") 0]
           [(equal? (hash-ref result 'status) "invalid_request") 2]
           [else 1])]
    [(list "build" directory "--target" "synthetic-cortex-m4" "--output" destination)
     (define result (build-project directory destination))
     (write-json result) (newline)
     (cond [(equal? (hash-ref result 'status) "ok") 0]
           [(equal? (hash-ref result 'status) "invalid_request") 2]
           [else 1])]
    [(list "size" elf "--target" "synthetic-cortex-m4")
     (define result (size-report elf))
     (write-json result) (newline)
     (cond [(equal? (hash-ref result 'status) "ok") 0]
           [(equal? (hash-ref result 'status) "invalid_request") 2]
           [else 1])]
    [(list "run" directory "--target" "qemu-mps2-an386" "--expect" expected)
     (define result (run-project directory (string->number expected)))
     (write-json result) (newline)
     (cond [(equal? (hash-ref result 'status) "ok") 0]
           [(equal? (hash-ref result 'status) "invalid_request") 2]
           [else 1])]
    [(list* "check" rest)
     (run-source-check-cli (list->vector (cons "check" rest)))]
    [(list* "elf-resources" rest)
     (run-elf-report-cli (list->vector (cons "elf-resources" rest)))]
    [(or (list "--help") (list "help"))
     (displayln "Kiln experimental CLI: capabilities [--json] | doctor [--json] | new DIRECTORY | check-project DIRECTORY | build DIRECTORY --target synthetic-cortex-m4 --output ELF | size ELF --target synthetic-cortex-m4 | run DIRECTORY --target qemu-mps2-an386 --expect INTEGER | check PATH [ENTRY WIDTH] | elf-resources ELF NAME START SIZE ...")
     (displayln "Check trusted Racket source only. No hardware operations. Reports are JSON.")
     0]
    [_ (write-json (hasheq 'schema_version 1 'operation "request" 'status "invalid_request"
                           'diagnostics (list (hasheq 'code "KILN_INVALID_REQUEST" 'severity "error"))))
       (newline) 2]))
(module+ main (exit (run-kiln-cli (current-command-line-arguments))))

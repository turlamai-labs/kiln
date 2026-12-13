#lang racket/base
(require "elf-report.rkt" "../kiln-analysis/elf-resources.rkt")
(provide synthetic-cortex-m4-resources size-report)
;; Shared experimental layout. Reservation is not measured stack use.
(define (synthetic-cortex-m4-resources elf)
  (define report (report-elf-resources elf
                  (list (memory-region 'flash #x08000000 16384)
                        (memory-region 'static-ram #x20000000 3584))))
  (if (equal? (hash-ref report 'status) "ok")
      (hash-set report 'stack_reservation_bytes 512)
      report))
(define (size-report elf)
  (hash-set (hash-set (synthetic-cortex-m4-resources elf) 'operation "size")
            'target "synthetic-cortex-m4"))

#lang racket/base
(module+ test
  (require rackunit "../kiln-tools/evidence-envelope.rkt")
  ;; Synthetic examples: no observation, source or digest is claimed as real.
  (define artifact (hash 'role "manual" 'sha256 (make-string 64 #\a) 'bytes 12))
  (define passing
    (hash 'revision 0 'record-id "e-1" 'case-id "foundation-example"
          'source-sha (make-string 40 #\b)
          'scope 'host-only 'status 'pass 'executed? #t
          'review-status 'pending 'reviewer #f 'relation #f 'reason #f
          'required-roles '("manual") 'artifacts (list artifact)))
  (define (change r . pairs)
    (let loop ([r r] [pairs pairs])
      (if (null? pairs) r
          (loop (hash-set r (car pairs) (cadr pairs)) (cddr pairs)))))
  (define (has-error? r diagnostic)
    (check-not-false (memq diagnostic (check-evidence-envelope r))))
  (check-equal? (check-evidence-envelope passing) '())
  (check-equal? (check-evidence-envelope
                 (change passing 'review-status 'accepted
                         'reviewer "author" 'relation 'author)) '())
  (for ([status '(fail inconclusive)])
    (define r (change passing 'status status 'reason "observation unavailable"
                      'artifacts '()))
    (check-equal? (check-evidence-envelope r) '()))
  (for ([status '(unrun blocked)])
    (check-equal? (check-evidence-envelope
                   (change passing 'status status 'executed? #f
                           'reason "waiting for prerequisite" 'artifacts '())) '()))
  (define excluded (change passing 'status 'not-applicable 'executed? #f
                           'review-status 'accepted 'reviewer "author"
                           'relation 'author 'reason "scope excludes case"
                           'artifacts '()))
  (check-equal? (check-evidence-envelope excluded) '())
  (has-error? (hash-remove passing 'scope) 'record-fields)
  (has-error? (hash-set passing 'unknown #t) 'record-fields)
  (has-error? #f 'record-fields)
  (has-error? (change passing 'revision 1) 'unsupported-revision)
  (has-error? (change passing 'revision "0") 'unsupported-revision)
  (has-error? (change passing 'record-id " ") 'record-id)
  (has-error? (change passing 'case-id 9) 'case-id)
  (has-error? (change passing 'source-sha "unknown") 'source-sha)
  (has-error? (change passing 'scope 'board) 'scope)
  (has-error? (change passing 'status 'admitted) 'status)
  (has-error? (change passing 'executed? "yes") 'executed-flag)
  (has-error? (change passing 'executed? #f) 'execution-status-mismatch)
  (has-error? (change passing 'status 'unrun) 'execution-status-mismatch)
  (has-error? (change passing 'status 'blocked 'executed? #f) 'reason-required)
  (has-error? (change passing 'status 'inconclusive) 'reason-required)
  (has-error? (change excluded 'review-status 'pending 'reviewer #f 'relation #f)
              'exclusion-needs-review)
  (has-error? (change excluded 'reason "") 'reason-required)
  (has-error? (change passing 'review-status 'done) 'review-status)
  (has-error? (change passing 'reviewer "someone") 'pending-review-identity)
  (has-error? (change passing 'review-status 'accepted) 'review-identity)
  (has-error? (change passing 'review-status 'accepted 'reviewer "someone"
                      'relation 'unknown) 'review-identity)
  (has-error? (change passing 'required-roles "manual") 'required-roles)
  (has-error? (change passing 'required-roles '("manual" "manual"))
              'duplicate-required-role)
  (has-error? (change passing 'artifacts (list artifact artifact)) 'duplicate-artifact-role)
  (has-error? (change passing 'required-roles '("manual" "map"))
              'missing-required-artifact)
  (has-error? (change passing 'artifacts '()) 'missing-required-artifact)
  (for ([invalid (list (hash-remove artifact 'role)
                       (hash-set artifact 'sha256 "bad")
                       (hash-set artifact 'sha256 (make-string 64 #\g))
                       (hash-set artifact 'sha256 (string-append (make-string 63 #\a) "\n"))
                       (hash-set artifact 'bytes -1)
                       (hash-set artifact 'bytes "12")
                       (hash-set artifact 'role "")
                       (hash-set artifact 'extra #f))])
    (has-error? (change passing 'artifacts (list invalid)) 'artifact-metadata))
  (has-error? (change passing 'artifacts (build-list 65 (lambda (_) artifact)))
              'artifact-metadata)
  (check-equal? (check-evidence-envelopes (list passing (change passing 'record-id "e-2"))) '())
  (check-equal? (check-evidence-envelopes (list passing passing))
                '((1 duplicate-record-id)))
  (check-equal? (check-evidence-envelopes (list #f passing)) '((0 record-fields)))
  (check-equal? (check-evidence-envelopes (build-list 257 (lambda (_) passing)))
                '((batch record-count-or-shape)))
  (check-equal? (check-evidence-envelopes #f) '((batch record-count-or-shape))))

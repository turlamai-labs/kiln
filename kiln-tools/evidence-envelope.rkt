#lang racket/base
(require racket/list racket/string)
(provide check-evidence-envelope check-evidence-envelopes)

;; Internal revision-0 experiment, not a decoder or qualification gate.
;; Inputs are already materialized Racket values. No paths are opened,
;; digests authenticated, review identities verified, or hardware accessed.
(define envelope-keys
  '(revision record-id case-id source-sha scope status executed?
             review-status reviewer relation reason required-roles artifacts))
(define artifact-keys '(role sha256 bytes))
(define statuses '(pass fail unrun blocked inconclusive not-applicable))
(define scopes '(host-only simulator hardware))
(define review-statuses '(pending accepted rejected))

(define (exact-keys? value keys)
  (and (hash? value)
       (= (hash-count value) (length keys))
       (andmap (lambda (key) (hash-has-key? value key)) keys)))

(define (label? x)
  (and (string? x) (<= 1 (string-length x) 256)
       (not (string=? (string-trim x) ""))))

(define (hex-digest? x length*)
  (and (string? x) (= (string-length x) length*)
       (for/and ([c (in-string x)])
         (or (char<=? #\0 c #\9) (char<=? #\a c #\f)))))

(define (short-list? x limit)
  (and (list? x) (<= (length x) limit)))

(define (artifact? x)
  (and (exact-keys? x artifact-keys)
       (label? (hash-ref x 'role))
       (hex-digest? (hash-ref x 'sha256) 64)
       (exact-nonnegative-integer? (hash-ref x 'bytes))))

;; Empty diagnostics mean the candidate envelope has a supported shape,
;; never that its claim is true or that an acceptance gate can close.
(define (check-evidence-envelope record)
  (cond
    [(not (exact-keys? record envelope-keys)) '(record-fields)]
    [else
     (define errors '())
     (define (expect condition diagnostic)
       (unless condition (set! errors (cons diagnostic errors))))
     (define (field key) (hash-ref record key))
     (define status (field 'status))
     (define executed? (field 'executed?))
     (define review (field 'review-status))
     (define reason (field 'reason))
     (define required (field 'required-roles))
     (define artifacts (field 'artifacts))
     (expect (equal? (field 'revision) 0) 'unsupported-revision)
     (expect (label? (field 'record-id)) 'record-id)
     (expect (label? (field 'case-id)) 'case-id)
     (expect (hex-digest? (field 'source-sha) 40) 'source-sha)
     (expect (memq (field 'scope) scopes) 'scope)
     (expect (memq status statuses) 'status)
     (expect (boolean? executed?) 'executed-flag)
     (when (and (memq status statuses) (boolean? executed?))
       (expect (eq? executed? (and (memq status '(pass fail inconclusive)) #t))
               'execution-status-mismatch))
     (expect (memq review review-statuses) 'review-status)
     (cond
       [(eq? review 'pending)
        (expect (and (eq? (field 'reviewer) #f)
                     (eq? (field 'relation) #f))
                'pending-review-identity)]
       [(memq review '(accepted rejected))
        (expect (and (label? (field 'reviewer))
                     (memq (field 'relation) '(author independent other)))
                'review-identity)])
     (expect (or (eq? reason #f) (label? reason)) 'reason)
     (when (memq status '(blocked inconclusive not-applicable))
       (expect (label? reason) 'reason-required))
     (when (eq? status 'not-applicable)
       (expect (eq? review 'accepted) 'exclusion-needs-review))
     (define required-ok? (and (short-list? required 64) (andmap label? required)))
     (define artifacts-ok? (and (short-list? artifacts 64) (andmap artifact? artifacts)))
     (expect required-ok? 'required-roles)
     (expect artifacts-ok? 'artifact-metadata)
     (when required-ok?
       (expect (not (check-duplicates required)) 'duplicate-required-role))
     (when artifacts-ok?
       (define roles (map (lambda (a) (hash-ref a 'role)) artifacts))
       (expect (not (check-duplicates roles)) 'duplicate-artifact-role)
       (when (and required-ok? (eq? status 'pass))
         (expect (andmap (lambda (role) (member role roles)) required)
                 'missing-required-artifact)))
     (reverse errors)]))

;; Batch diagnostics identify the zero-based index of a malformed envelope.
;; Duplicate IDs are reported even when the envelopes otherwise look valid.
(define (check-evidence-envelopes records)
  (cond
    [(not (short-list? records 256)) '((batch record-count-or-shape))]
    [else
     (define seen (make-hash))
     (append-map
      (lambda (record index)
        (define id (and (hash? record) (hash-ref record 'record-id #f)))
        (define duplicate? (and (label? id) (hash-has-key? seen id)))
        (when (label? id) (hash-set! seen id #t))
        (map (lambda (reason) (list index reason))
             (append (if duplicate? '(duplicate-record-id) '())
                     (check-evidence-envelope record))))
      records (range (length records)))]))

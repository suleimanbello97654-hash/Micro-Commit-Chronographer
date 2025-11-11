;; title: haiku-commit-messages
;; version: 1.0.0
;; summary: Transform mundane commit messages into poetic haiku expressions
;; description: A smart contract that validates, stores, and manages haiku-formatted
;;              commit messages with syllable counting and author attribution.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-HAIKU (err u101))
(define-constant ERR-HAIKU-NOT-FOUND (err u102))
(define-constant ERR-INVALID-LINE-LENGTH (err u103))
(define-constant ERR-DUPLICATE-HAIKU (err u104))
(define-constant ERR-INVALID-BRANCH (err u105))

(define-constant MAX-LINE-LENGTH u100)
(define-constant MIN-SYLLABLES-LINE1 u5)
(define-constant MAX-SYLLABLES-LINE1 u5)
(define-constant MIN-SYLLABLES-LINE2 u7)
(define-constant MAX-SYLLABLES-LINE2 u7)
(define-constant MIN-SYLLABLES-LINE3 u5)
(define-constant MAX-SYLLABLES-LINE3 u5)

;; Data Variables
(define-data-var haiku-counter uint u0)
(define-data-var total-authors uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map haiku-commits
  { haiku-id: uint }
  {
    line1: (string-ascii 100),
    line2: (string-ascii 100),
    line3: (string-ascii 100),
    author: principal,
    branch-name: (string-ascii 50),
    block-height: uint,
    timestamp: uint,
    syllable-count-1: uint,
    syllable-count-2: uint,
    syllable-count-3: uint,
    validated: bool
  }
)

(define-map author-haiku-count
  { author: principal }
  { count: uint }
)

(define-map haiku-hash-registry
  { haiku-hash: (buff 32) }
  { haiku-id: uint, exists: bool }
)

(define-map branch-haiku-mapping
  { branch-name: (string-ascii 50) }
  { haiku-ids: (list 100 uint) }
)

(define-map author-reputation
  { author: principal }
  { 
    total-haikus: uint,
    validated-haikus: uint,
    reputation-score: uint
  }
)

;; Private Functions

(define-private (estimate-syllables (text (string-ascii 100)))
  ;; Simplified syllable estimation based on text length
  ;; In production, this would use more sophisticated logic
  (let ((text-len (len text)))
    (if (<= text-len u20)
      u5
      (if (<= text-len u30)
        u7
        (if (<= text-len u40)
          u9
          u11
        )
      )
    )
  )
)

(define-private (validate-syllable-pattern (s1 uint) (s2 uint) (s3 uint))
  (and
    (is-eq s1 u5)
    (is-eq s2 u7)
    (is-eq s3 u5)
  )
)

(define-private (calculate-haiku-hash (line1 (string-ascii 100)) (line2 (string-ascii 100)) (line3 (string-ascii 100)))
  ;; Create a unique hash for the haiku to prevent duplicates
  (sha256 (concat (concat (unwrap-panic (to-consensus-buff? line1)) 
                          (unwrap-panic (to-consensus-buff? line2)))
                  (unwrap-panic (to-consensus-buff? line3))))
)

(define-private (increment-author-count (author principal))
  (let ((current-count (default-to { count: u0 } 
                                   (map-get? author-haiku-count { author: author }))))
    (map-set author-haiku-count
      { author: author }
      { count: (+ (get count current-count) u1) }
    )
  )
)

(define-private (update-reputation (author principal) (validated bool))
  (let ((current-rep (default-to { total-haikus: u0, validated-haikus: u0, reputation-score: u0 }
                                  (map-get? author-reputation { author: author }))))
    (map-set author-reputation
      { author: author }
      {
        total-haikus: (+ (get total-haikus current-rep) u1),
        validated-haikus: (if validated 
                            (+ (get validated-haikus current-rep) u1)
                            (get validated-haikus current-rep)),
        reputation-score: (if validated
                            (+ (get reputation-score current-rep) u10)
                            (+ (get reputation-score current-rep) u5))
      }
    )
  )
)

;; Public Functions

(define-public (create-haiku-commit 
                (line1 (string-ascii 100))
                (line2 (string-ascii 100))
                (line3 (string-ascii 100))
                (branch-name (string-ascii 50)))
  (let
    (
      (haiku-id (+ (var-get haiku-counter) u1))
      (syllables-1 (estimate-syllables line1))
      (syllables-2 (estimate-syllables line2))
      (syllables-3 (estimate-syllables line3))
      (is-valid (validate-syllable-pattern syllables-1 syllables-2 syllables-3))
      (haiku-hash (calculate-haiku-hash line1 line2 line3))
    )
    ;; Check if contract is paused
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    
    ;; Validate line lengths
    (asserts! (<= (len line1) MAX-LINE-LENGTH) ERR-INVALID-LINE-LENGTH)
    (asserts! (<= (len line2) MAX-LINE-LENGTH) ERR-INVALID-LINE-LENGTH)
    (asserts! (<= (len line3) MAX-LINE-LENGTH) ERR-INVALID-LINE-LENGTH)
    
    ;; Check for duplicate haikus
    (asserts! (is-none (map-get? haiku-hash-registry { haiku-hash: haiku-hash })) 
              ERR-DUPLICATE-HAIKU)
    
    ;; Store the haiku
    (map-set haiku-commits
      { haiku-id: haiku-id }
      {
        line1: line1,
        line2: line2,
        line3: line3,
        author: tx-sender,
        branch-name: branch-name,
        block-height: stacks-block-height,
        timestamp: stacks-block-height,
        syllable-count-1: syllables-1,
        syllable-count-2: syllables-2,
        syllable-count-3: syllables-3,
        validated: is-valid
      }
    )
    
    ;; Register haiku hash
    (map-set haiku-hash-registry
      { haiku-hash: haiku-hash }
      { haiku-id: haiku-id, exists: true }
    )
    
    ;; Update counters and reputation
    (var-set haiku-counter haiku-id)
    (increment-author-count tx-sender)
    (update-reputation tx-sender is-valid)
    
    (ok haiku-id)
  )
)

(define-public (toggle-contract-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; Read-Only Functions

(define-read-only (get-haiku-by-id (haiku-id uint))
  (ok (map-get? haiku-commits { haiku-id: haiku-id }))
)

(define-read-only (get-author-haiku-count (author principal))
  (ok (default-to { count: u0 } (map-get? author-haiku-count { author: author })))
)

(define-read-only (get-total-haikus)
  (ok (var-get haiku-counter))
)

(define-read-only (get-author-reputation (author principal))
  (ok (map-get? author-reputation { author: author }))
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

(define-read-only (validate-haiku-format (s1 uint) (s2 uint) (s3 uint))
  (ok (validate-syllable-pattern s1 s2 s3))
)

(define-read-only (get-contract-info)
  (ok {
    total-haikus: (var-get haiku-counter),
    total-authors: (var-get total-authors),
    is-paused: (var-get contract-paused),
    contract-owner: CONTRACT-OWNER
  })
)


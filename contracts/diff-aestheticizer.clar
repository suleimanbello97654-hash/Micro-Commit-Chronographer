;; title: diff-aestheticizer
;; version: 1.0.0
;; summary: Aligns whitespace to maximize reviewer serenity
;; description: A smart contract that analyzes and optimizes code diffs by scoring
;;              aesthetic qualities like whitespace alignment and indentation consistency.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-DIFF-NOT-FOUND (err u201))
(define-constant ERR-INVALID-SCORE (err u202))
(define-constant ERR-INVALID-PREFERENCES (err u203))
(define-constant ERR-DIFF-ALREADY-EXISTS (err u204))
(define-constant ERR-OPTIMIZATION-FAILED (err u205))

(define-constant MIN-AESTHETIC-SCORE u0)
(define-constant MAX-AESTHETIC-SCORE u100)
(define-constant PERFECT-ALIGNMENT-BONUS u20)
(define-constant CONSISTENCY-MULTIPLIER u2)
(define-constant DEFAULT-INDENTATION u2)
(define-constant MAX-DIFF-SIZE u1000)

;; Score thresholds for quality ratings
(define-constant EXCELLENT-THRESHOLD u90)
(define-constant GOOD-THRESHOLD u75)
(define-constant ACCEPTABLE-THRESHOLD u60)
(define-constant POOR-THRESHOLD u40)

;; Data Variables
(define-data-var diff-counter uint u0)
(define-data-var total-optimizations uint u0)
(define-data-var average-aesthetic-score uint u50)
(define-data-var contract-active bool true)

;; Data Maps
(define-map diff-registry
  { diff-id: uint }
  {
    diff-hash: (buff 32),
    submitter: principal,
    file-path: (string-ascii 200),
    lines-added: uint,
    lines-removed: uint,
    whitespace-score: uint,
    indentation-score: uint,
    alignment-score: uint,
    overall-score: uint,
    optimized: bool,
    block-height: uint,
    timestamp: uint
  }
)

(define-map aesthetic-preferences
  { user: principal }
  {
    preferred-indentation: uint,
    strict-alignment: bool,
    tab-vs-space: (string-ascii 10),
    max-line-length: uint,
    preference-weight: uint
  }
)

(define-map reviewer-satisfaction
  { diff-id: uint, reviewer: principal }
  {
    satisfaction-score: uint,
    feedback: (string-ascii 100),
    reviewed-at: uint
  }
)

(define-map optimization-history
  { diff-id: uint }
  {
    original-score: uint,
    optimized-score: uint,
    improvement-delta: uint,
    optimization-count: uint,
    last-optimized: uint
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-diffs-submitted: uint,
    total-optimizations: uint,
    average-score: uint,
    best-score: uint
  }
)

;; Private Functions

(define-private (calculate-whitespace-score (lines-added uint) (lines-removed uint))
  ;; Score based on change balance and cleanliness
  (let ((total-changes (+ lines-added lines-removed)))
    (if (<= total-changes u10)
      u95
      (if (<= total-changes u50)
        u80
        (if (<= total-changes u100)
          u65
          u50
        )
      )
    )
  )
)

(define-private (calculate-indentation-score (indentation-pref uint))
  ;; Score based on indentation consistency
  (if (is-eq indentation-pref DEFAULT-INDENTATION)
    u100
    (if (or (is-eq indentation-pref u4) (is-eq indentation-pref u2))
      u90
      u70
    )
  )
)

(define-private (calculate-alignment-score (whitespace uint) (indentation uint))
  ;; Combined alignment score with bonus for perfection
  (let ((base-score (/ (+ whitespace indentation) u2)))
    (if (and (>= whitespace u95) (>= indentation u95))
      (+ base-score PERFECT-ALIGNMENT-BONUS)
      base-score
    )
  )
)

(define-private (calculate-overall-score (ws-score uint) (indent-score uint) (align-score uint))
  ;; Weighted average of all aesthetic components
  (let ((weighted-sum (+ (+ (* ws-score u3) (* indent-score u2)) (* align-score u5))))
    (/ weighted-sum u10)
  )
)

(define-private (get-quality-rating (score uint))
  ;; Categorize aesthetic quality
  (if (>= score EXCELLENT-THRESHOLD)
    "excellent"
    (if (>= score GOOD-THRESHOLD)
      "good"
      (if (>= score ACCEPTABLE-THRESHOLD)
        "acceptable"
        (if (>= score POOR-THRESHOLD)
          "poor"
          "needs-work"
        )
      )
    )
  )
)

(define-private (update-user-stats (user principal) (score uint))
  (let ((current-stats (default-to 
                        { total-diffs-submitted: u0, total-optimizations: u0, 
                          average-score: u0, best-score: u0 }
                        (map-get? user-statistics { user: user }))))
    (map-set user-statistics
      { user: user }
      {
        total-diffs-submitted: (+ (get total-diffs-submitted current-stats) u1),
        total-optimizations: (get total-optimizations current-stats),
        average-score: (/ (+ (* (get average-score current-stats) 
                               (get total-diffs-submitted current-stats)) score)
                          (+ (get total-diffs-submitted current-stats) u1)),
        best-score: (if (> score (get best-score current-stats)) 
                       score 
                       (get best-score current-stats))
      }
    )
  )
)

;; Public Functions

(define-public (register-diff 
                (diff-hash (buff 32))
                (file-path (string-ascii 200))
                (lines-added uint)
                (lines-removed uint))
  (let
    (
      (diff-id (+ (var-get diff-counter) u1))
      (ws-score (calculate-whitespace-score lines-added lines-removed))
      (user-prefs (map-get? aesthetic-preferences { user: tx-sender }))
      (default-prefs { preferred-indentation: DEFAULT-INDENTATION,
                      strict-alignment: false,
                      tab-vs-space: "spaces",
                      max-line-length: u80,
                      preference-weight: u50 })
      (actual-prefs (default-to default-prefs user-prefs))
      (indent-pref (get preferred-indentation actual-prefs))
      (indent-score (calculate-indentation-score indent-pref))
      (align-score (calculate-alignment-score ws-score indent-score))
      (overall (calculate-overall-score ws-score indent-score align-score))
    )
    ;; Validate contract is active
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    
    ;; Validate inputs
    (asserts! (< (+ lines-added lines-removed) MAX-DIFF-SIZE) ERR-INVALID-SCORE)
    
    ;; Register the diff
    (map-set diff-registry
      { diff-id: diff-id }
      {
        diff-hash: diff-hash,
        submitter: tx-sender,
        file-path: file-path,
        lines-added: lines-added,
        lines-removed: lines-removed,
        whitespace-score: ws-score,
        indentation-score: indent-score,
        alignment-score: align-score,
        overall-score: overall,
        optimized: false,
        block-height: stacks-block-height,
        timestamp: stacks-block-height
      }
    )
    
    ;; Update statistics
    (var-set diff-counter diff-id)
    (update-user-stats tx-sender overall)
    
    (ok diff-id)
  )
)

(define-public (optimize-diff (diff-id uint) (new-alignment-score uint))
  (let ((diff-data (map-get? diff-registry { diff-id: diff-id })))
    ;; Validate diff exists
    (asserts! (is-some diff-data) ERR-DIFF-NOT-FOUND)
    
    ;; Validate score range
    (asserts! (and (>= new-alignment-score MIN-AESTHETIC-SCORE)
                   (<= new-alignment-score MAX-AESTHETIC-SCORE))
              ERR-INVALID-SCORE)
    
    (let ((unwrapped-diff (unwrap-panic diff-data))
          (old-score (get overall-score unwrapped-diff))
          (new-overall (calculate-overall-score 
                        (get whitespace-score unwrapped-diff)
                        (get indentation-score unwrapped-diff)
                        new-alignment-score)))
      
      ;; Update diff with optimization
      (map-set diff-registry
        { diff-id: diff-id }
        (merge unwrapped-diff { 
          alignment-score: new-alignment-score,
          overall-score: new-overall,
          optimized: true 
        })
      )
      
      ;; Record optimization history
      (map-set optimization-history
        { diff-id: diff-id }
        {
          original-score: old-score,
          optimized-score: new-overall,
          improvement-delta: (if (> new-overall old-score) 
                               (- new-overall old-score) 
                               u0),
          optimization-count: u1,
          last-optimized: stacks-block-height
        }
      )
      
      ;; Update global statistics
      (var-set total-optimizations (+ (var-get total-optimizations) u1))
      
      (ok new-overall)
    )
  )
)

(define-public (set-aesthetic-preferences
                (indentation uint)
                (strict-align bool)
                (tab-space (string-ascii 10))
                (max-line uint))
  (begin
    (asserts! (or (is-eq indentation u2) 
                  (is-eq indentation u4) 
                  (is-eq indentation u8)) 
              ERR-INVALID-PREFERENCES)
    
    (map-set aesthetic-preferences
      { user: tx-sender }
      {
        preferred-indentation: indentation,
        strict-alignment: strict-align,
        tab-vs-space: tab-space,
        max-line-length: max-line,
        preference-weight: u75
      }
    )
    (ok true)
  )
)

(define-public (submit-reviewer-feedback 
                (diff-id uint) 
                (satisfaction uint) 
                (feedback (string-ascii 100)))
  (begin
    (asserts! (is-some (map-get? diff-registry { diff-id: diff-id })) 
              ERR-DIFF-NOT-FOUND)
    (asserts! (<= satisfaction MAX-AESTHETIC-SCORE) ERR-INVALID-SCORE)
    
    (map-set reviewer-satisfaction
      { diff-id: diff-id, reviewer: tx-sender }
      {
        satisfaction-score: satisfaction,
        feedback: feedback,
        reviewed-at: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Read-Only Functions

(define-read-only (get-diff-score (diff-id uint))
  (ok (map-get? diff-registry { diff-id: diff-id }))
)

(define-read-only (get-user-preferences (user principal))
  (ok (map-get? aesthetic-preferences { user: user }))
)

(define-read-only (get-optimization-history (diff-id uint))
  (ok (map-get? optimization-history { diff-id: diff-id }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-statistics { user: user }))
)

(define-read-only (get-total-diffs)
  (ok (var-get diff-counter))
)

(define-read-only (get-total-optimizations)
  (ok (var-get total-optimizations))
)

(define-read-only (get-average-score)
  (ok (var-get average-aesthetic-score))
)

(define-read-only (get-contract-status)
  (ok {
    total-diffs: (var-get diff-counter),
    total-optimizations: (var-get total-optimizations),
    average-score: (var-get average-aesthetic-score),
    is-active: (var-get contract-active),
    owner: CONTRACT-OWNER
  })
)


;; Screenshot Timestamp Archaeology Contract
;; Analyzes the 437 screenshots you took 'for reference' and never looked at again

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-timestamp (err u101))
(define-constant err-invalid-entropy (err u102))
(define-constant err-screenshot-exists (err u103))
(define-constant err-not-found (err u104))
(define-constant err-invalid-filename (err u105))

;; Entropy thresholds for chaos classification
(define-constant entropy-low u25)
(define-constant entropy-medium u50)
(define-constant entropy-high u75)
(define-constant entropy-critical u90)

;; Data Variables
(define-data-var total-screenshots uint u0)
(define-data-var total-entropy uint u0)
(define-data-var last-screenshot-id uint u0)
(define-data-var system-active bool true)

;; Data Maps

;; Store individual screenshot records
(define-map screenshots
  { screenshot-id: uint }
  {
    owner: principal,
    filename: (string-ascii 256),
    timestamp: uint,
    entropy-score: uint,
    chaos-level: (string-ascii 20),
    recorded-at: uint
  }
)

;; Track user statistics
(define-map user-stats
  { user: principal }
  {
    total-screenshots: uint,
    total-entropy: uint,
    average-entropy: uint,
    first-screenshot: uint,
    last-screenshot: uint,
    chaos-streak: uint
  }
)

;; Map screenshot filenames to IDs for duplicate detection
(define-map filename-index
  { owner: principal, filename: (string-ascii 256) }
  { screenshot-id: uint }
)

;; Track daily screenshot counts per user
(define-map daily-screenshot-count
  { user: principal, day: uint }
  { count: uint }
)

;; Private Functions

;; Calculate chaos level based on entropy score
(define-private (get-chaos-level (entropy uint))
  (if (< entropy entropy-low)
    "minimal"
    (if (< entropy entropy-medium)
      "moderate"
      (if (< entropy entropy-high)
        "high"
        (if (< entropy entropy-critical)
          "severe"
          "catastrophic"
        )
      )
    )
  )
)

;; Calculate entropy based on filename patterns
(define-private (calculate-filename-entropy (filename (string-ascii 256)))
  (let
    (
      (length (len filename))
      (base-entropy u10)
    )
    ;; Base calculation: longer names = more entropy
    (+ base-entropy (/ (* length u2) u3))
  )
)

;; Get day number from timestamp (simplified)
(define-private (get-day-from-timestamp (timestamp uint))
  (/ timestamp u86400) ;; Seconds in a day
)

;; Update user statistics after recording a screenshot
(define-private (update-user-stats (user principal) (entropy uint) (timestamp uint))
  (begin
    (let
      (
        (existing-stats (default-to
          {
            total-screenshots: u0,
            total-entropy: u0,
            average-entropy: u0,
            first-screenshot: timestamp,
            last-screenshot: timestamp,
            chaos-streak: u0
          }
          (map-get? user-stats { user: user })
        ))
        (new-total-screenshots (+ (get total-screenshots existing-stats) u1))
        (new-total-entropy (+ (get total-entropy existing-stats) entropy))
        (new-average-entropy (/ new-total-entropy new-total-screenshots))
        (new-chaos-streak (if (>= entropy entropy-high)
          (+ (get chaos-streak existing-stats) u1)
          u0
        ))
      )
      (map-set user-stats
        { user: user }
        {
          total-screenshots: new-total-screenshots,
          total-entropy: new-total-entropy,
          average-entropy: new-average-entropy,
          first-screenshot: (get first-screenshot existing-stats),
          last-screenshot: timestamp,
          chaos-streak: new-chaos-streak
        }
      )
    )
    true
  )
)

;; Public Functions

;; Record a new screenshot with entropy calculation
(define-public (record-screenshot (filename (string-ascii 256)) (timestamp uint))
  (let
    (
      (caller tx-sender)
      (entropy (calculate-filename-entropy filename))
      (chaos-level (get-chaos-level entropy))
      (new-screenshot-id (+ (var-get last-screenshot-id) u1))
      (day (get-day-from-timestamp timestamp))
    )
    ;; Validate inputs
    (asserts! (var-get system-active) (err u106))
    (asserts! (> timestamp u0) err-invalid-timestamp)
    (asserts! (> (len filename) u0) err-invalid-filename)
    (asserts! (is-none (map-get? filename-index { owner: caller, filename: filename }))
      err-screenshot-exists)
    
    ;; Store screenshot record
    (map-set screenshots
      { screenshot-id: new-screenshot-id }
      {
        owner: caller,
        filename: filename,
        timestamp: timestamp,
        entropy-score: entropy,
        chaos-level: chaos-level,
        recorded-at: stacks-block-height
      }
    )
    
    ;; Index filename for duplicate detection
    (map-set filename-index
      { owner: caller, filename: filename }
      { screenshot-id: new-screenshot-id }
    )
    
    ;; Update daily count
    (let
      (
        (current-daily-count (default-to u0
          (get count (map-get? daily-screenshot-count { user: caller, day: day }))))
      )
      (map-set daily-screenshot-count
        { user: caller, day: day }
        { count: (+ current-daily-count u1) }
      )
    )
    
    ;; Update user statistics
    (update-user-stats caller entropy timestamp)
    
    ;; Update global counters
    (var-set last-screenshot-id new-screenshot-id)
    (var-set total-screenshots (+ (var-get total-screenshots) u1))
    (var-set total-entropy (+ (var-get total-entropy) entropy))
    
    (ok new-screenshot-id)
  )
)

;; Record screenshot with custom entropy score
(define-public (record-screenshot-with-entropy
  (filename (string-ascii 256))
  (timestamp uint)
  (custom-entropy uint))
  (let
    (
      (caller tx-sender)
      (chaos-level (get-chaos-level custom-entropy))
      (new-screenshot-id (+ (var-get last-screenshot-id) u1))
      (day (get-day-from-timestamp timestamp))
    )
    ;; Validate inputs
    (asserts! (var-get system-active) (err u106))
    (asserts! (> timestamp u0) err-invalid-timestamp)
    (asserts! (> (len filename) u0) err-invalid-filename)
    (asserts! (<= custom-entropy u100) err-invalid-entropy)
    (asserts! (is-none (map-get? filename-index { owner: caller, filename: filename }))
      err-screenshot-exists)
    
    ;; Store screenshot record
    (map-set screenshots
      { screenshot-id: new-screenshot-id }
      {
        owner: caller,
        filename: filename,
        timestamp: timestamp,
        entropy-score: custom-entropy,
        chaos-level: chaos-level,
        recorded-at: stacks-block-height
      }
    )
    
    ;; Index filename
    (map-set filename-index
      { owner: caller, filename: filename }
      { screenshot-id: new-screenshot-id }
    )
    
    ;; Update daily count
    (let
      (
        (current-daily-count (default-to u0
          (get count (map-get? daily-screenshot-count { user: caller, day: day }))))
      )
      (map-set daily-screenshot-count
        { user: caller, day: day }
        { count: (+ current-daily-count u1) }
      )
    )
    
    ;; Update stats and counters
    (update-user-stats caller custom-entropy timestamp)
    (var-set last-screenshot-id new-screenshot-id)
    (var-set total-screenshots (+ (var-get total-screenshots) u1))
    (var-set total-entropy (+ (var-get total-entropy) custom-entropy))
    
    (ok new-screenshot-id)
  )
)

;; Admin function to toggle system active state
(define-public (set-system-active (active bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-active active)
    (ok true)
  )
)

;; Read-only Functions

;; Get screenshot details by ID
(define-read-only (get-screenshot (screenshot-id uint))
  (map-get? screenshots { screenshot-id: screenshot-id })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get total number of screenshots in the system
(define-read-only (get-total-screenshots)
  (ok (var-get total-screenshots))
)

;; Get system-wide average entropy
(define-read-only (get-average-entropy)
  (let
    (
      (total-shots (var-get total-screenshots))
      (total-ent (var-get total-entropy))
    )
    (if (> total-shots u0)
      (ok (/ total-ent total-shots))
      (ok u0)
    )
  )
)

;; Get daily screenshot count for a user
(define-read-only (get-daily-count (user principal) (day uint))
  (default-to u0
    (get count (map-get? daily-screenshot-count { user: user, day: day })))
)

;; Check if system is active
(define-read-only (is-system-active)
  (ok (var-get system-active))
)

;; Get screenshot ID by filename
(define-read-only (get-screenshot-by-filename (owner principal) (filename (string-ascii 256)))
  (map-get? filename-index { owner: owner, filename: filename })
)

;; Calculate entropy for a given filename (utility function)
(define-read-only (preview-entropy (filename (string-ascii 256)))
  (ok (calculate-filename-entropy filename))
)

;; Get chaos level for a given entropy score
(define-read-only (preview-chaos-level (entropy uint))
  (ok (get-chaos-level entropy))
)

;; title: screenshot-timestamp-archaeology
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


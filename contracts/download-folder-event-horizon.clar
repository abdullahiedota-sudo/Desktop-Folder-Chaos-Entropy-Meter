;; Download Folder Event Horizon Contract
;; Calculates when your Downloads folder will achieve sentience from sheer file mass

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-file-count (err u201))
(define-constant err-invalid-size (err u202))
(define-constant err-not-found (err u203))
(define-constant err-system-paused (err u204))

;; Sentience thresholds
(define-constant sentience-file-threshold u10000)
(define-constant sentience-size-threshold u1099511627776) ;; 1TB in bytes
(define-constant critical-file-threshold u5000)
(define-constant warning-file-threshold u2000)

;; Warning levels
(define-constant warning-level-safe u0)
(define-constant warning-level-caution u1)
(define-constant warning-level-danger u2)
(define-constant warning-level-critical u3)
(define-constant warning-level-sentient u4)

;; Data Variables
(define-data-var total-tracked-folders uint u0)
(define-data-var total-files-tracked uint u0)
(define-data-var total-size-tracked uint u0)
(define-data-var system-paused bool false)
(define-data-var sentient-folders-count uint u0)

;; Data Maps

;; Store folder metrics per user
(define-map folder-metrics
  { user: principal }
  {
    file-count: uint,
    total-size: uint,
    last-update: uint,
    first-recorded: uint,
    growth-rate: uint,
    warning-level: uint,
    is-sentient: bool
  }
)

;; Track historical snapshots of folder states
(define-map folder-history
  { user: principal, snapshot-id: uint }
  {
    file-count: uint,
    total-size: uint,
    timestamp: uint,
    block-recorded: uint
  }
)

;; Track snapshot count per user
(define-map user-snapshot-count
  { user: principal }
  { count: uint }
)

;; Store sentience predictions
(define-map sentience-predictions
  { user: principal }
  {
    predicted-sentience-date: uint,
    confidence-score: uint,
    days-until-sentience: uint,
    growth-velocity: uint
  }
)

;; Track file type diversity (proxy for chaos)
(define-map folder-diversity
  { user: principal }
  {
    estimated-file-types: uint,
    chaos-index: uint,
    last-calculated: uint
  }
)

;; Private Functions

;; Calculate warning level based on file count and size
(define-private (calculate-warning-level (file-count uint) (total-size uint))
  (if (or (>= file-count sentience-file-threshold) (>= total-size sentience-size-threshold))
    warning-level-sentient
    (if (>= file-count critical-file-threshold)
      warning-level-critical
      (if (>= file-count warning-file-threshold)
        warning-level-danger
        (if (>= file-count u1000)
          warning-level-caution
          warning-level-safe
        )
      )
    )
  )
)

;; Calculate growth rate between updates
(define-private (calculate-growth-rate (old-count uint) (new-count uint) (time-delta uint))
  (if (and (> time-delta u0) (> new-count old-count))
    (/ (- new-count old-count) time-delta)
    u0
  )
)

;; Predict days until sentience
(define-private (predict-sentience-days (current-count uint) (growth-rate uint))
  (if (and (> growth-rate u0) (< current-count sentience-file-threshold))
    (/ (- sentience-file-threshold current-count) growth-rate)
    u0
  )
)

;; Calculate chaos index based on file count and diversity
(define-private (calculate-chaos-index (file-count uint) (file-types uint))
  (if (> file-types u0)
    (/ (* file-count u100) file-types)
    u0
  )
)

;; Public Functions

;; Update folder metrics with current state
(define-public (update-folder-metrics (file-count uint) (total-size uint))
  (let
    (
      (caller tx-sender)
      (current-timestamp stacks-block-height)
      (existing-metrics (map-get? folder-metrics { user: caller }))
      (warning-level (calculate-warning-level file-count total-size))
      (is-sentient (is-eq warning-level warning-level-sentient))
    )
    ;; Validate inputs
    (asserts! (not (var-get system-paused)) err-system-paused)
    (asserts! (> file-count u0) err-invalid-file-count)
    (asserts! (> total-size u0) err-invalid-size)
    
    ;; Calculate growth rate if previous data exists
    (let
      (
        (growth-rate (match existing-metrics
          prev-metrics
            (calculate-growth-rate
              (get file-count prev-metrics)
              file-count
              (- current-timestamp (get last-update prev-metrics)))
          u0
        ))
        (first-recorded (match existing-metrics
          prev-metrics (get first-recorded prev-metrics)
          current-timestamp
        ))
        (was-sentient (match existing-metrics
          prev-metrics (get is-sentient prev-metrics)
          false
        ))
      )
      
      ;; Update metrics
      (map-set folder-metrics
        { user: caller }
        {
          file-count: file-count,
          total-size: total-size,
          last-update: current-timestamp,
          first-recorded: first-recorded,
          growth-rate: growth-rate,
          warning-level: warning-level,
          is-sentient: is-sentient
        }
      )
      
      ;; Create historical snapshot
      (let
        (
          (snapshot-count (default-to u0
            (get count (map-get? user-snapshot-count { user: caller }))))
          (new-snapshot-id (+ snapshot-count u1))
        )
        (map-set folder-history
          { user: caller, snapshot-id: new-snapshot-id }
          {
            file-count: file-count,
            total-size: total-size,
            timestamp: current-timestamp,
            block-recorded: current-timestamp
          }
        )
        (map-set user-snapshot-count
          { user: caller }
          { count: new-snapshot-id }
        )
      )
      
      ;; Update global counters
      (if (is-none existing-metrics)
        (var-set total-tracked-folders (+ (var-get total-tracked-folders) u1))
        true
      )
      
      ;; Update sentient folder count
      (if (and is-sentient (not was-sentient))
        (var-set sentient-folders-count (+ (var-get sentient-folders-count) u1))
        (if (and (not is-sentient) was-sentient)
          (var-set sentient-folders-count (- (var-get sentient-folders-count) u1))
          true
        )
      )
      
      (var-set total-files-tracked (+ (var-get total-files-tracked) file-count))
      (var-set total-size-tracked (+ (var-get total-size-tracked) total-size))
      
      ;; Calculate and store sentience prediction
      (if (> growth-rate u0)
        (let
          (
            (days-until (predict-sentience-days file-count growth-rate))
            (predicted-date (+ current-timestamp (* days-until u144))) ;; Approx blocks per day
          )
          (map-set sentience-predictions
            { user: caller }
            {
              predicted-sentience-date: predicted-date,
              confidence-score: (if (> growth-rate u10) u85 u50),
              days-until-sentience: days-until,
              growth-velocity: growth-rate
            }
          )
        )
        true
      )
      
      (ok warning-level)
    )
  )
)

;; Update folder diversity metrics
(define-public (update-folder-diversity (estimated-types uint))
  (let
    (
      (caller tx-sender)
      (metrics (map-get? folder-metrics { user: caller }))
    )
    (asserts! (not (var-get system-paused)) err-system-paused)
    (asserts! (> estimated-types u0) (err u205))
    
    (match metrics
      folder-data
        (let
          (
            (file-count (get file-count folder-data))
            (chaos-idx (calculate-chaos-index file-count estimated-types))
          )
          (map-set folder-diversity
            { user: caller }
            {
              estimated-file-types: estimated-types,
              chaos-index: chaos-idx,
              last-calculated: stacks-block-height
            }
          )
          (ok chaos-idx)
        )
      err-not-found
    )
  )
)

;; Admin function to pause system
(define-public (set-system-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-paused paused)
    (ok true)
  )
)

;; Read-only Functions

;; Get folder metrics for a user
(define-read-only (get-folder-metrics (user principal))
  (map-get? folder-metrics { user: user })
)

;; Get historical snapshot
(define-read-only (get-folder-snapshot (user principal) (snapshot-id uint))
  (map-get? folder-history { user: user, snapshot-id: snapshot-id })
)

;; Get sentience prediction
(define-read-only (get-sentience-prediction (user principal))
  (map-get? sentience-predictions { user: user })
)

;; Get folder diversity data
(define-read-only (get-folder-diversity (user principal))
  (map-get? folder-diversity { user: user })
)

;; Get total number of tracked folders
(define-read-only (get-total-tracked-folders)
  (ok (var-get total-tracked-folders))
)

;; Get total files tracked across all users
(define-read-only (get-total-files-tracked)
  (ok (var-get total-files-tracked))
)

;; Get total size tracked
(define-read-only (get-total-size-tracked)
  (ok (var-get total-size-tracked))
)

;; Get count of sentient folders
(define-read-only (get-sentient-folders-count)
  (ok (var-get sentient-folders-count))
)

;; Check if a user's folder is sentient
(define-read-only (is-folder-sentient (user principal))
  (match (map-get? folder-metrics { user: user })
    metrics (ok (get is-sentient metrics))
    (ok false)
  )
)

;; Get warning level for a user
(define-read-only (get-warning-level (user principal))
  (match (map-get? folder-metrics { user: user })
    metrics (ok (get warning-level metrics))
    err-not-found
  )
)

;; Get snapshot count for user
(define-read-only (get-snapshot-count (user principal))
  (ok (default-to u0 (get count (map-get? user-snapshot-count { user: user }))))
)

;; Preview warning level for given metrics
(define-read-only (preview-warning-level (file-count uint) (total-size uint))
  (ok (calculate-warning-level file-count total-size))
)

;; Check if system is paused
(define-read-only (is-system-paused)
  (ok (var-get system-paused))
)


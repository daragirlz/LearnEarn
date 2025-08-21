;; LearnEarn - Token Rewards for Educational Achievements
;; Students earn STX tokens for completing courses with verified achievements

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-COURSE-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-COMPLETED (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-INVALID-INPUT (err u104))
(define-constant ERR-TRANSFER-FAILED (err u105))

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var next-course-id uint u1)
(define-data-var total-rewards-distributed uint u0)

;; Data maps
(define-map authorized-educators principal bool)
(define-map courses
  { course-id: uint }
  {
    educator: principal,
    title: (string-ascii 100),
    reward-amount: uint,
    total-completions: uint,
    is-active: bool
  }
)
(define-map course-completions
  { course-id: uint, student: principal }
  {
    completion-date: uint,
    score: uint,
    reward-claimed: bool
  }
)
(define-map student-stats principal
  {
    courses-completed: uint,
    total-rewards-earned: uint,
    total-score: uint
  }
)

;; Authorization functions
(define-public (add-educator (educator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq educator tx-sender)) ERR-INVALID-INPUT) ;; Prevent self-authorization edge case
    (ok (map-set authorized-educators educator true))
  )
)

(define-public (remove-educator (educator principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq educator tx-sender)) ERR-INVALID-INPUT) ;; Prevent self-removal edge case
    (ok (map-set authorized-educators educator false))
  )
)

;; Course management
(define-public (create-course (title (string-ascii 100)) (reward-amount uint))
  (let
    (
      (course-id (var-get next-course-id))
    )
    (asserts! (default-to false (map-get? authorized-educators tx-sender)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> reward-amount u0) ERR-INVALID-INPUT)

    (map-set courses
      { course-id: course-id }
      {
        educator: tx-sender,
        title: title,
        reward-amount: reward-amount,
        total-completions: u0,
        is-active: true
      }
    )

    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

(define-public (deactivate-course (course-id uint))
  (let
    (
      (course-data (unwrap! (map-get? courses { course-id: course-id }) ERR-COURSE-NOT-FOUND))
    )
    (asserts! (> course-id u0) ERR-INVALID-INPUT)
    (asserts! (is-eq tx-sender (get educator course-data)) ERR-NOT-AUTHORIZED)

    (ok (map-set courses
      { course-id: course-id }
      (merge course-data { is-active: false })
    ))
  )
)

;; Course completion and rewards
(define-public (complete-course (course-id uint) (student principal) (score uint))
  (let
    (
      (course-data (unwrap! (map-get? courses { course-id: course-id }) ERR-COURSE-NOT-FOUND))
      (completion-key { course-id: course-id, student: student })
      (current-stats (default-to 
        { courses-completed: u0, total-rewards-earned: u0, total-score: u0 }
        (map-get? student-stats student)
      ))
    )
    (asserts! (> course-id u0) ERR-INVALID-INPUT)
    (asserts! (<= score u100) ERR-INVALID-INPUT)
    (asserts! (not (is-eq student tx-sender)) ERR-INVALID-INPUT) ;; Educator cannot complete own course
    (asserts! (is-eq tx-sender (get educator course-data)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active course-data) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? course-completions completion-key)) ERR-ALREADY-COMPLETED)

    ;; Record completion
    (map-set course-completions
      completion-key
      {
        completion-date: block-height,
        score: score,
        reward-claimed: false
      }
    )

    ;; Update course stats
    (map-set courses
      { course-id: course-id }
      (merge course-data { total-completions: (+ (get total-completions course-data) u1) })
    )

    ;; Update student stats - now with validated input
    (map-set student-stats
      student
      {
        courses-completed: (+ (get courses-completed current-stats) u1),
        total-rewards-earned: (get total-rewards-earned current-stats),
        total-score: (+ (get total-score current-stats) score)
      }
    )

    (ok true)
  )
)

(define-public (claim-reward (course-id uint))
  (let
    (
      (course-data (unwrap! (map-get? courses { course-id: course-id }) ERR-COURSE-NOT-FOUND))
      (completion-key { course-id: course-id, student: tx-sender })
      (completion-data (unwrap! (map-get? course-completions completion-key) ERR-COURSE-NOT-FOUND))
      (reward-amount (get reward-amount course-data))
      (current-stats (default-to 
        { courses-completed: u0, total-rewards-earned: u0, total-score: u0 }
        (map-get? student-stats tx-sender)
      ))
    )
    (asserts! (> course-id u0) ERR-INVALID-INPUT)
    (asserts! (not (get reward-claimed completion-data)) ERR-ALREADY-COMPLETED)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) reward-amount) ERR-INSUFFICIENT-FUNDS)

    ;; Transfer reward
    (unwrap! (as-contract (stx-transfer? reward-amount tx-sender contract-caller)) ERR-TRANSFER-FAILED)

    ;; Mark reward as claimed
    (map-set course-completions
      completion-key
      (merge completion-data { reward-claimed: true })
    )

    ;; Update student stats
    (map-set student-stats
      tx-sender
      (merge current-stats { total-rewards-earned: (+ (get total-rewards-earned current-stats) reward-amount) })
    )

    ;; Update total rewards distributed
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))

    (ok reward-amount)
  )
)

;; Funding function
(define-public (fund-contract)
  (let
    (
      (amount (stx-get-balance tx-sender))
    )
    (asserts! (> amount u0) ERR-INSUFFICIENT-FUNDS)
    (stx-transfer? amount tx-sender (as-contract tx-sender))
  )
)

;; Read-only functions
(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-completion (course-id uint) (student principal))
  (map-get? course-completions { course-id: course-id, student: student })
)

(define-read-only (get-student-stats (student principal))
  (default-to 
    { courses-completed: u0, total-rewards-earned: u0, total-score: u0 }
    (map-get? student-stats student)
  )
)

(define-read-only (is-educator-authorized (educator principal))
  (default-to false (map-get? authorized-educators educator))
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (get-total-rewards-distributed)
  (var-get total-rewards-distributed)
)

(define-read-only (get-contract-owner)
  (var-get contract-owner)
)

(define-read-only (has-completed-course (course-id uint) (student principal))
  (is-some (map-get? course-completions { course-id: course-id, student: student }))
)
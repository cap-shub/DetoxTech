;; title: DetoxTech
;; version: 1.0.0
;; summary: Digital wellness tracker for screen time, mindfulness, and technology balance
;; description: A smart contract that allows users to track their digital wellness activities,
;; set goals, earn rewards for achieving milestones, and maintain a healthy technology balance.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-goal (err u105))

;; Milestone thresholds (in minutes for screen time, sessions for mindfulness)
(define-constant milestone-bronze u300) ;; 5 hours
(define-constant milestone-silver u600) ;; 10 hours
(define-constant milestone-gold u1200) ;; 20 hours

;; data vars
(define-data-var total-users uint u0)
(define-data-var wellness-enabled bool true)

;; data maps
;; User profile tracking digital wellness data
(define-map user-profiles
  principal
  {
    screen-time-today: uint,        ;; minutes
    mindfulness-sessions: uint,      ;; total sessions completed
    wellness-score: uint,            ;; score from 0-100
    streak-days: uint,               ;; consecutive days of tracking
    last-activity-block: uint,       ;; last block height of activity
    total-rewards: uint              ;; total wellness points earned
  }
)

;; Daily goals set by users
(define-map daily-goals
  principal
  {
    max-screen-time: uint,           ;; target max screen time in minutes
    min-mindfulness: uint,           ;; minimum mindfulness sessions
    balance-target: uint             ;; target wellness score (0-100)
  }
)

;; Screen time sessions for detailed tracking
(define-map screen-sessions
  { user: principal, session-id: uint }
  {
    duration: uint,                  ;; minutes
    app-category: (string-ascii 50), ;; e.g., "social", "work", "entertainment"
    timestamp: uint,                 ;; block height
    productive: bool                 ;; whether it was productive time
  }
)

;; Mindfulness activities tracking
(define-map mindfulness-activities
  { user: principal, activity-id: uint }
  {
    activity-type: (string-ascii 50), ;; e.g., "meditation", "breathing", "break"
    duration: uint,                    ;; minutes
    timestamp: uint,                   ;; block height
    completed: bool
  }
)

;; Achievement milestones
(define-map user-achievements
  { user: principal, achievement: (string-ascii 50) }
  bool
)

;; Session and activity counters per user
(define-map user-counters
  principal
  {
    screen-session-count: uint,
    mindfulness-activity-count: uint
  }
)

;; read only functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

;; Get user's daily goals
(define-read-only (get-daily-goals (user principal))
  (ok (map-get? daily-goals user))
)

;; Get specific screen session
(define-read-only (get-screen-session (user principal) (session-id uint))
  (ok (map-get? screen-sessions { user: user, session-id: session-id }))
)

;; Get specific mindfulness activity
(define-read-only (get-mindfulness-activity (user principal) (activity-id uint))
  (ok (map-get? mindfulness-activities { user: user, activity-id: activity-id }))
)

;; Check if user has achievement
(define-read-only (has-achievement (user principal) (achievement (string-ascii 50)))
  (ok (default-to false (map-get? user-achievements { user: user, achievement: achievement })))
)

;; Get total registered users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Calculate wellness score based on activity
(define-read-only (calculate-wellness-score (user principal))
  (let
    (
      (profile (unwrap! (map-get? user-profiles user) (err err-not-found)))
      (goals (unwrap! (map-get? daily-goals user) (err err-not-found)))
      (screen-time (get screen-time-today profile))
      (mindfulness (get mindfulness-sessions profile))
      (max-screen (get max-screen-time goals))
      (min-mindfulness (get min-mindfulness goals))
    )
    (ok (calculate-score screen-time max-screen mindfulness min-mindfulness))
  )
)

;; Get user counters
(define-read-only (get-user-counters (user principal))
  (ok (map-get? user-counters user))
)

;; Check if wellness system is enabled
(define-read-only (is-wellness-enabled)
  (ok (var-get wellness-enabled))
)

;; public functions

;; Register a new user
(define-public (register-user)
  (let
    (
      (user tx-sender)
    )
    (asserts! (is-none (map-get? user-profiles user)) err-already-exists)

    ;; Create initial profile
    (map-set user-profiles user {
      screen-time-today: u0,
      mindfulness-sessions: u0,
      wellness-score: u50,
      streak-days: u0,
      last-activity-block: stacks-block-height,
      total-rewards: u0
    })

    ;; Set default goals
    (map-set daily-goals user {
      max-screen-time: u120,    ;; 2 hours default
      min-mindfulness: u2,      ;; 2 sessions default
      balance-target: u70       ;; 70% target score
    })

    ;; Initialize counters
    (map-set user-counters user {
      screen-session-count: u0,
      mindfulness-activity-count: u0
    })

    ;; Increment total users
    (var-set total-users (+ (var-get total-users) u1))

    (ok true)
  )
)

;; Update daily goals
(define-public (set-daily-goals (max-screen-time uint) (min-mindfulness uint) (balance-target uint))
  (let
    (
      (user tx-sender)
    )
    (asserts! (is-some (map-get? user-profiles user)) err-not-found)
    (asserts! (<= balance-target u100) err-invalid-goal)

    (map-set daily-goals user {
      max-screen-time: max-screen-time,
      min-mindfulness: min-mindfulness,
      balance-target: balance-target
    })

    (ok true)
  )
)

;; Log a screen time session
(define-public (log-screen-time (duration uint) (app-category (string-ascii 50)) (productive bool))
  (let
    (
      (user tx-sender)
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (counters (unwrap! (map-get? user-counters user) err-not-found))
      (session-id (get screen-session-count counters))
      (new-screen-time (+ (get screen-time-today profile) duration))
    )
    (asserts! (> duration u0) err-invalid-amount)

    ;; Record the session
    (map-set screen-sessions
      { user: user, session-id: session-id }
      {
        duration: duration,
        app-category: app-category,
        timestamp: stacks-block-height,
        productive: productive
      }
    )

    ;; Update profile
    (map-set user-profiles user
      (merge profile {
        screen-time-today: new-screen-time,
        last-activity-block: stacks-block-height
      })
    )

    ;; Increment session counter
    (map-set user-counters user
      (merge counters {
        screen-session-count: (+ session-id u1)
      })
    )

    ;; Check for achievements (ignore result as it always succeeds)
    (unwrap-panic (check-screen-time-achievements user new-screen-time))

    (ok session-id)
  )
)

;; Log a mindfulness activity
(define-public (log-mindfulness-activity (activity-type (string-ascii 50)) (duration uint))
  (let
    (
      (user tx-sender)
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (counters (unwrap! (map-get? user-counters user) err-not-found))
      (activity-id (get mindfulness-activity-count counters))
      (new-sessions (+ (get mindfulness-sessions profile) u1))
    )
    (asserts! (> duration u0) err-invalid-amount)

    ;; Record the activity
    (map-set mindfulness-activities
      { user: user, activity-id: activity-id }
      {
        activity-type: activity-type,
        duration: duration,
        timestamp: stacks-block-height,
        completed: true
      }
    )

    ;; Update profile and award rewards
    (map-set user-profiles user
      (merge profile {
        mindfulness-sessions: new-sessions,
        last-activity-block: stacks-block-height,
        total-rewards: (+ (get total-rewards profile) (* duration u10))
      })
    )

    ;; Increment activity counter
    (map-set user-counters user
      (merge counters {
        mindfulness-activity-count: (+ activity-id u1)
      })
    )

    ;; Check for achievements (ignore result as it always succeeds)
    (unwrap-panic (check-mindfulness-achievements user new-sessions))

    (ok activity-id)
  )
)

;; Update wellness score
(define-public (update-wellness-score)
  (let
    (
      (user tx-sender)
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (goals (unwrap! (map-get? daily-goals user) err-not-found))
      (new-score (calculate-score
        (get screen-time-today profile)
        (get max-screen-time goals)
        (get mindfulness-sessions profile)
        (get min-mindfulness goals)
      ))
    )

    (map-set user-profiles user
      (merge profile { wellness-score: new-score })
    )

    (ok new-score)
  )
)

;; Reset daily stats (should be called daily)
(define-public (reset-daily-stats)
  (let
    (
      (user tx-sender)
      (profile (unwrap! (map-get? user-profiles user) err-not-found))
      (goals (unwrap! (map-get? daily-goals user) err-not-found))
      (met-goal (>= (get wellness-score profile) (get balance-target goals)))
    )

    (map-set user-profiles user
      (merge profile {
        screen-time-today: u0,
        mindfulness-sessions: u0,
        streak-days: (if met-goal
          (+ (get streak-days profile) u1)
          u0
        ),
        last-activity-block: stacks-block-height
      })
    )

    (ok true)
  )
)

;; Admin: Toggle wellness system
(define-public (toggle-wellness-system (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set wellness-enabled enabled)
    (ok true)
  )
)

;; private functions

;; Calculate wellness score (0-100)
(define-private (calculate-score (screen-time uint) (max-screen uint) (mindfulness uint) (min-mindfulness uint))
  (let
    (
      ;; Screen time score (50 points max) - less is better
      (screen-score (if (<= screen-time max-screen)
        u50
        (if (> screen-time (* max-screen u2))
          u0
          (- u50 (/ (* (- screen-time max-screen) u50) max-screen))
        )
      ))

      ;; Mindfulness score (50 points max) - more is better
      (mindfulness-score (if (>= mindfulness min-mindfulness)
        u50
        (/ (* mindfulness u50) min-mindfulness)
      ))
    )
    (+ screen-score mindfulness-score)
  )
)

;; Check and award screen time achievements
(define-private (check-screen-time-achievements (user principal) (total-screen-time uint))
  (begin
    ;; Bronze achievement (moderate usage)
    (if (and (>= total-screen-time milestone-bronze)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "screen-bronze" }))))
      (map-set user-achievements { user: user, achievement: "screen-bronze" } true)
      false
    )

    ;; Silver achievement
    (if (and (>= total-screen-time milestone-silver)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "screen-silver" }))))
      (map-set user-achievements { user: user, achievement: "screen-silver" } true)
      false
    )

    ;; Gold achievement
    (if (and (>= total-screen-time milestone-gold)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "screen-gold" }))))
      (map-set user-achievements { user: user, achievement: "screen-gold" } true)
      false
    )

    (ok true)
  )
)

;; Check and award mindfulness achievements
(define-private (check-mindfulness-achievements (user principal) (total-sessions uint))
  (begin
    ;; Bronze achievement
    (if (and (>= total-sessions u10)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "mindfulness-bronze" }))))
      (map-set user-achievements { user: user, achievement: "mindfulness-bronze" } true)
      false
    )

    ;; Silver achievement
    (if (and (>= total-sessions u50)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "mindfulness-silver" }))))
      (map-set user-achievements { user: user, achievement: "mindfulness-silver" } true)
      false
    )

    ;; Gold achievement
    (if (and (>= total-sessions u100)
             (not (default-to false (map-get? user-achievements { user: user, achievement: "mindfulness-gold" }))))
      (map-set user-achievements { user: user, achievement: "mindfulness-gold" } true)
      false
    )

    (ok true)
  )
)

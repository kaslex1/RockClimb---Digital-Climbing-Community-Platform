;; RockClimb - Digital Climbing Community Platform
;; A blockchain-based platform for climb routes, ascent logs,
;; and climber community rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "RockClimb Summit Token")
(define-constant token-symbol "RST")
(define-constant token-decimals u6)
(define-constant token-max-supply u46000000000) ;; 46k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-ascent u2400000) ;; 2.4 RST
(define-constant reward-route u3100000) ;; 3.1 RST
(define-constant reward-milestone u9700000) ;; 9.7 RST

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-route-id uint u1)
(define-data-var next-ascent-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Climber profiles
(define-map climber-profiles
  principal
  {
    username: (string-ascii 24),
    climb-discipline: (string-ascii 12), ;; "sport", "trad", "bouldering", "alpine", "multi-pitch"
    ascents-logged: uint,
    routes-added: uint,
    max-grade: uint, ;; YDS grade * 10 (5.10a = 510)
    climber-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Climbing routes
(define-map climbing-routes
  uint
  {
    route-name: (string-ascii 26),
    location: (string-ascii 22),
    climb-type: (string-ascii 12),
    grade: uint, ;; YDS grade * 10
    height: uint, ;; meters
    protection: (string-ascii 16), ;; "bolted", "trad", "mixed", "none"
    setter: principal,
    ascent-count: uint,
    average-rating: uint
  }
)

;; Ascent logs
(define-map ascent-logs
  uint
  {
    route-id: uint,
    climber: principal,
    ascent-style: (string-ascii 8), ;; "onsight", "flash", "redpoint", "toprope"
    attempts: uint,
    climb-time: uint, ;; minutes
    conditions: (string-ascii 8), ;; "dry", "wet", "windy", "cold"
    climb-notes: (string-ascii 90),
    ascent-date: uint,
    completed: bool
  }
)

;; Route reviews
(define-map route-reviews
  { route-id: uint, reviewer: principal }
  {
    rating: uint, ;; 1-10
    review-text: (string-ascii 90),
    grade-opinion: (string-ascii 8), ;; "soft", "accurate", "stiff"
    review-date: uint,
    beta-votes: uint
  }
)

;; Climber milestones
(define-map climber-milestones
  { climber: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    ascent-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (climber principal))
  (match (map-get? climber-profiles climber)
    profile profile
    {
      username: "",
      climb-discipline: "sport",
      ascents-logged: u0,
      routes-added: u0,
      max-grade: u500,
      climber-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add climbing route
(define-public (add-climbing-route (route-name (string-ascii 26)) (location (string-ascii 22)) (climb-type (string-ascii 12)) (grade uint) (height uint) (protection (string-ascii 16)))
  (let (
    (route-id (var-get next-route-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len route-name) u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (asserts! (>= grade u500) err-invalid-input)
    (asserts! (> height u0) err-invalid-input)
    
    (map-set climbing-routes route-id {
      route-name: route-name,
      location: location,
      climb-type: climb-type,
      grade: grade,
      height: height,
      protection: protection,
      setter: tx-sender,
      ascent-count: u0,
      average-rating: u0
    })
    
    ;; Update profile
    (map-set climber-profiles tx-sender
      (merge profile {routes-added: (+ (get routes-added profile) u1)})
    )
    
    ;; Award route adding tokens
    (try! (mint-tokens tx-sender reward-route))
    
    (var-set next-route-id (+ route-id u1))
    (print {action: "climbing-route-added", route-id: route-id, setter: tx-sender})
    (ok route-id)
  )
)

;; Log ascent attempt
(define-public (log-ascent (route-id uint) (ascent-style (string-ascii 8)) (attempts uint) (climb-time uint) (conditions (string-ascii 8)) (climb-notes (string-ascii 90)) (completed bool))
  (let (
    (ascent-id (var-get next-ascent-id))
    (route (unwrap! (map-get? climbing-routes route-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> attempts u0) err-invalid-input)
    (asserts! (> climb-time u0) err-invalid-input)
    
    (map-set ascent-logs ascent-id {
      route-id: route-id,
      climber: tx-sender,
      ascent-style: ascent-style,
      attempts: attempts,
      climb-time: climb-time,
      conditions: conditions,
      climb-notes: climb-notes,
      ascent-date: stacks-block-height,
      completed: completed
    })
    
    ;; Update route ascent count
    (map-set climbing-routes route-id
      (merge route {ascent-count: (+ (get ascent-count route) u1)})
    )
    
    ;; Update profile if completed
    (if completed
      (begin
        (let (
          (new-max-grade (if (> (get grade route) (get max-grade profile)) (get grade route) (get max-grade profile)))
        )
          (map-set climber-profiles tx-sender
            (merge profile {
              ascents-logged: (+ (get ascents-logged profile) u1),
              max-grade: new-max-grade,
              climber-level: (+ (get climber-level profile) (/ (get grade route) u200))
            })
          )
        )
        (try! (mint-tokens tx-sender reward-ascent))
        true
      )
      (begin
        (map-set climber-profiles tx-sender
          (merge profile {ascents-logged: (+ (get ascents-logged profile) u1)})
        )
        (try! (mint-tokens tx-sender (/ reward-ascent u4)))
        true
      )
    )
    
    (var-set next-ascent-id (+ ascent-id u1))
    (print {action: "ascent-logged", ascent-id: ascent-id, route-id: route-id})
    (ok ascent-id)
  )
)

;; Write route review
(define-public (write-review (route-id uint) (rating uint) (review-text (string-ascii 90)) (grade-opinion (string-ascii 8)))
  (let (
    (route (unwrap! (map-get? climbing-routes route-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= rating u1) (<= rating u10)) err-invalid-input)
    (asserts! (> (len review-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? route-reviews {route-id: route-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set route-reviews {route-id: route-id, reviewer: tx-sender} {
      rating: rating,
      review-text: review-text,
      grade-opinion: grade-opinion,
      review-date: stacks-block-height,
      beta-votes: u0
    })
    
    ;; Update route average rating (simplified calculation)
    (let (
      (current-avg (get average-rating route))
      (ascent-count (get ascent-count route))
      (new-avg (if (> ascent-count u0)
                 (/ (+ (* current-avg ascent-count) rating) (+ ascent-count u1))
                 rating))
    )
      (map-set climbing-routes route-id (merge route {average-rating: new-avg}))
    )
    
    (print {action: "review-written", route-id: route-id, reviewer: tx-sender})
    (ok true)
  )
)

;; Vote review beta
(define-public (vote-beta (route-id uint) (reviewer principal))
  (let (
    (review (unwrap! (map-get? route-reviews {route-id: route-id, reviewer: reviewer}) err-not-found))
  )
    (asserts! (not (is-eq tx-sender reviewer)) err-unauthorized)
    
    (map-set route-reviews {route-id: route-id, reviewer: reviewer}
      (merge review {beta-votes: (+ (get beta-votes review) u1)})
    )
    
    (print {action: "review-voted-beta", route-id: route-id, reviewer: reviewer})
    (ok true)
  )
)

;; Update climb discipline
(define-public (update-climb-discipline (new-climb-discipline (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-climb-discipline) u0) err-invalid-input)
    
    (map-set climber-profiles tx-sender (merge profile {climb-discipline: new-climb-discipline}))
    
    (print {action: "climb-discipline-updated", climber: tx-sender, discipline: new-climb-discipline})
    (ok true)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? climber-milestones {climber: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "crusher-70") (>= (get ascents-logged profile) u70)
        (if (is-eq milestone "setter-13") (>= (get routes-added profile) u13)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set climber-milestones {climber: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        ascent-count: (get ascents-logged profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", climber: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set climber-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", climber: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-climber-profile (climber principal))
  (map-get? climber-profiles climber)
)

(define-read-only (get-climbing-route (route-id uint))
  (map-get? climbing-routes route-id)
)

(define-read-only (get-ascent-log (ascent-id uint))
  (map-get? ascent-logs ascent-id)
)

(define-read-only (get-route-review (route-id uint) (reviewer principal))
  (map-get? route-reviews {route-id: route-id, reviewer: reviewer})
)

(define-read-only (get-milestone (climber principal) (milestone (string-ascii 12)))
  (map-get? climber-milestones {climber: climber, milestone: milestone})
)
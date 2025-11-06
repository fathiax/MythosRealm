;; MythosRealm Smart Contract
;; Ancient legends where mythical seekers uncover sacred relics and earn legendary STX treasures

;; ===========================================
;; LEGENDARY CONSTANTS
;; ===========================================

(define-constant grand-oracle tx-sender)
(define-constant err-oracle-only (err u100))
(define-constant err-legend-not-found (err u101))
(define-constant err-already-quested (err u102))
(define-constant err-legend-expired (err u103))
(define-constant err-insufficient-essence (err u104))
(define-constant err-legend-not-sealed (err u105))
(define-constant err-invalid-legend (err u106))
(define-constant err-no-treasure-to-claim (err u107))
;; Constants for additional mythical errors
(define-constant err-invalid-ancient-riddle (err u400))
(define-constant err-invalid-prophecy (err u401))
(define-constant err-invalid-ritual-time (err u402))
(define-constant err-empty-prophecy (err u403))
(define-constant err-already-sealed (err u404))
(define-constant err-prophecy-already-judged (err u405))
(define-constant err-invalid-essence-cost (err u406))
(define-constant err-insufficient-temple-vault (err u407))

;; ===========================================
;; MYTHOSREALM VARIABLES
;; ===========================================

(define-data-var next-legend-id uint u1)
(define-data-var essence-cost uint u1000000) ;; 1 STX essence cost in microSTX
(define-data-var temple-vault uint u0)

;; ===========================================
;; MYTHOSREALM MAPS
;; ===========================================

(define-map mythical-legends 
  { legend-id: uint }
  {
    ancient-riddle: (string-ascii 200),
    true-prophecy: (string-ascii 100),
    legend-keeper: principal,
    awakening-block: uint,
    sealing-block: uint,
    treasure-vault: uint,
    active-seekers: uint,
    victorious-heroes: uint,
    is-sealed: bool,
    is-resolved: bool
  }
)

(define-map seeker-prophecies
  { legend-id: uint, seeker: principal }
  { 
    prophecy-words: (string-ascii 100),
    quested-at: uint,
    is-victorious: (optional bool),
    treasure-claimed: bool
  }
)

(define-map realm-champions
  { legend-id: uint }
  { 
    heroes: (list 100 principal),
    treasure-per-hero: uint
  }
)

(define-map mythical-seekers
  { seeker: principal }
  {
    legends-attempted: uint,
    legends-conquered: uint,
    total-treasures: uint,
    victory-chain: uint,
    greatest-chain: uint
  }
)

;; ===========================================
;; MYTHOSREALM READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-mythical-legend (legend-id uint))
  (map-get? mythical-legends { legend-id: legend-id })
)

(define-read-only (get-legend-scroll (legend-id uint))
  (match (get-mythical-legend legend-id)
    legend-data (some {
      ancient-riddle: (get ancient-riddle legend-data),
      legend-keeper: (get legend-keeper legend-data),
      sealing-block: (get sealing-block legend-data),
      treasure-vault: (get treasure-vault legend-data),
      active-seekers: (get active-seekers legend-data),
      is-sealed: (get is-sealed legend-data)
    })
    none
  )
)

(define-read-only (get-seeker-prophecy (legend-id uint) (seeker principal))
  (map-get? seeker-prophecies { legend-id: legend-id, seeker: seeker })
)

(define-read-only (get-realm-champions (legend-id uint))
  (map-get? realm-champions { legend-id: legend-id })
)

(define-read-only (get-mythical-seeker (seeker principal))
  (default-to 
    { legends-attempted: u0, legends-conquered: u0, total-treasures: u0, victory-chain: u0, greatest-chain: u0 }
    (map-get? mythical-seekers { seeker: seeker })
  )
)

(define-read-only (get-current-legend-id)
  (- (var-get next-legend-id) u1)
)

(define-read-only (get-next-legend-id)
  (var-get next-legend-id)
)

(define-read-only (get-essence-cost)
  (var-get essence-cost)
)

(define-read-only (get-temple-vault)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-legend-active (legend-id uint))
  (match (get-mythical-legend legend-id)
    legend-data (and 
      (>= block-height (get awakening-block legend-data))
      (< block-height (get sealing-block legend-data))
      (not (get is-sealed legend-data))
    )
    false
  )
)

(define-read-only (can-claim-treasure (legend-id uint) (seeker principal))
  (match (get-seeker-prophecy legend-id seeker)
    prophecy-data (and
      (is-some (get is-victorious prophecy-data))
      (is-eq (unwrap-panic (get is-victorious prophecy-data)) true)
      (not (get treasure-claimed prophecy-data))
    )
    false
  )
)

;; ===========================================
;; MYTHOSREALM PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-mythical-seeker (seeker principal) (victorious bool) (treasures uint))
  (let ((current-record (get-mythical-seeker seeker)))
    (let ((new-chain (if victorious (+ (get victory-chain current-record) u1) u0)))
      (map-set mythical-seekers
        { seeker: seeker }
        {
          legends-attempted: (+ (get legends-attempted current-record) u1),
          legends-conquered: (if victorious (+ (get legends-conquered current-record) u1) (get legends-conquered current-record)),
          total-treasures: (+ (get total-treasures current-record) treasures),
          victory-chain: new-chain,
          greatest-chain: (if (> new-chain (get greatest-chain current-record)) 
                         new-chain 
                         (get greatest-chain current-record))
        }
      )
    )
  )
)

(define-private (calculate-realm-champions (legend-id uint))
  (match (get-mythical-legend legend-id)
    legend-data (begin
      (map-set mythical-legends
        { legend-id: legend-id }
        (merge legend-data { is-resolved: true })
      )
      true
    )
    false
  )
)

(define-private (prophecy-matches (prop1 (string-ascii 100)) (prop2 (string-ascii 100)))
  (is-eq prop1 prop2)
)

;; ===========================================
;; MYTHOSREALM PUBLIC FUNCTIONS
;; ===========================================

(define-public (inscribe-mythical-legend (ancient-riddle (string-ascii 200)) (true-prophecy (string-ascii 100)) (ritual-duration-blocks uint))
  (let ((legend-id (var-get next-legend-id)))
    (asserts! (> ritual-duration-blocks u0) err-invalid-ritual-time)
    (asserts! (> (len ancient-riddle) u0) err-invalid-ancient-riddle)
    (asserts! (> (len true-prophecy) u0) err-invalid-prophecy)
    
    ;; Legend keeper pays initial essence
    (try! (stx-transfer? (var-get essence-cost) tx-sender (as-contract tx-sender)))
    
    ;; Inscribe the mythical legend
    (map-set mythical-legends
      { legend-id: legend-id }
      {
        ancient-riddle: ancient-riddle,
        true-prophecy: true-prophecy,
        legend-keeper: tx-sender,
        awakening-block: block-height,
        sealing-block: (+ block-height ritual-duration-blocks),
        treasure-vault: (var-get essence-cost),
        active-seekers: u0,
        victorious-heroes: u0,
        is-sealed: false,
        is-resolved: false
      }
    )
    
    ;; Increment legend counter
    (var-set next-legend-id (+ legend-id u1))
    
    (ok legend-id)
  )
)

(define-public (embark-on-quest (legend-id uint) (prophecy-words (string-ascii 100)))
  (let ((legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found)))
    ;; Validate legend is active
    (asserts! (is-legend-active legend-id) err-legend-expired)
    (asserts! (is-none (get-seeker-prophecy legend-id tx-sender)) err-already-quested)
    (asserts! (> (len prophecy-words) u0) err-empty-prophecy)
    
    ;; Seeker pays essence cost
    (try! (stx-transfer? (var-get essence-cost) tx-sender (as-contract tx-sender)))
    
    ;; Update legend treasure vault and seeker count
    (map-set mythical-legends
      { legend-id: legend-id }
      (merge legend-data { 
        treasure-vault: (+ (get treasure-vault legend-data) (var-get essence-cost)),
        active-seekers: (+ (get active-seekers legend-data) u1)
      })
    )
    
    ;; Record seeker's prophecy
    (map-set seeker-prophecies
      { legend-id: legend-id, seeker: tx-sender }
      { 
        prophecy-words: prophecy-words, 
        quested-at: block-height,
        is-victorious: none,
        treasure-claimed: false
      }
    )
    
    (ok true)
  )
)

(define-public (seal-mythical-legend (legend-id uint))
  (let ((legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found)))
    (asserts! (>= block-height (get sealing-block legend-data)) err-legend-not-sealed)
    (asserts! (not (get is-sealed legend-data)) err-legend-expired)
    
    ;; Mark mythical legend as sealed
    (map-set mythical-legends
      { legend-id: legend-id }
      (merge legend-data { is-sealed: true })
    )
    
    ;; Calculate realm champions
    (calculate-realm-champions legend-id)
    
    (ok true)
  )
)

(define-public (resolve-mythical-legend (legend-id uint))
  (let ((legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found)))
    (asserts! (get is-sealed legend-data) err-legend-not-sealed)
    (asserts! (not (get is-resolved legend-data)) err-already-sealed)
    
    (map-set mythical-legends
      { legend-id: legend-id }
      (merge legend-data { is-resolved: true })
    )
    
    (ok true)
  )
)

(define-public (judge-prophecy (legend-id uint) (seeker principal))
  (let (
    (legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found))
    (prophecy-data (unwrap! (get-seeker-prophecy legend-id seeker) err-legend-not-found))
  )
    (asserts! (get is-sealed legend-data) err-legend-not-sealed)
    (asserts! (is-none (get is-victorious prophecy-data)) err-prophecy-already-judged)
    
    ;; Judge if prophecy is victorious
    (let ((is-victorious (prophecy-matches (get prophecy-words prophecy-data) (get true-prophecy legend-data))))
      ;; Update prophecy record with victory status
      (map-set seeker-prophecies
        { legend-id: legend-id, seeker: seeker }
        (merge prophecy-data { is-victorious: (some is-victorious) })
      )
      
      ;; Update mythical seeker record
      (update-mythical-seeker seeker is-victorious u0)
      
      (ok is-victorious)
    )
  )
)

(define-public (claim-legendary-treasure (legend-id uint))
  (let (
    (legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found))
    (prophecy-data (unwrap! (get-seeker-prophecy legend-id tx-sender) err-legend-not-found))
  )
    (asserts! (get is-resolved legend-data) err-legend-not-sealed)
    (asserts! (can-claim-treasure legend-id tx-sender) err-no-treasure-to-claim)
    
    ;; Calculate treasure amount
    (let (
      (total-treasure (get treasure-vault legend-data))
      (seekers (get active-seekers legend-data))
      (treasure-amount (if (> seekers u0) (/ total-treasure u2) u0))
    )
      
      ;; Transfer treasure to victorious hero
      (try! (as-contract (stx-transfer? treasure-amount tx-sender tx-sender)))
      
      ;; Mark treasure as claimed
      (map-set seeker-prophecies
        { legend-id: legend-id, seeker: tx-sender }
        (merge prophecy-data { treasure-claimed: true })
      )
      
      ;; Update mythical seeker record with treasures
      (let ((current-record (get-mythical-seeker tx-sender)))
        (map-set mythical-seekers
          { seeker: tx-sender }
          (merge current-record { 
            total-treasures: (+ (get total-treasures current-record) treasure-amount) 
          })
        )
      )
      
      (ok treasure-amount)
    )
  )
)

;; ===========================================
;; MYTHOSREALM ORACLE FUNCTIONS
;; ===========================================

(define-public (set-essence-cost (new-cost uint))
  (begin
    (asserts! (is-eq tx-sender grand-oracle) err-oracle-only)
    (asserts! (> new-cost u0) err-invalid-essence-cost)
    (var-set essence-cost new-cost)
    (ok true)
  )
)

(define-public (emergency-seal-legend (legend-id uint))
  (begin
    (asserts! (is-eq tx-sender grand-oracle) err-oracle-only)
    (asserts! (> legend-id u0) err-invalid-legend)
    (asserts! (< legend-id (var-get next-legend-id)) err-legend-not-found)
    (let ((legend-data (unwrap! (get-mythical-legend legend-id) err-legend-not-found)))
      (begin
        (map-set mythical-legends
          { legend-id: legend-id }
          (merge legend-data { is-sealed: true, is-resolved: true })
        )
        (ok true)
      )
    )
  )
)

(define-public (withdraw-temple-vault (amount uint))
  (begin
    (asserts! (is-eq tx-sender grand-oracle) err-oracle-only)
    (let ((current-vault (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-vault) err-insufficient-temple-vault)
      (try! (as-contract (stx-transfer? amount tx-sender grand-oracle)))
      (ok amount)
    )
  )
)
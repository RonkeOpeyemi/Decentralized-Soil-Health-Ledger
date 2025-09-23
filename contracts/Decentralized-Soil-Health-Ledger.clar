(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PLOT-NOT-FOUND (err u101))
(define-constant ERR-PLOT-EXISTS (err u102))
(define-constant ERR-INVALID-DATA (err u103))
(define-constant ERR-INSUFFICIENT-TOKENS (err u104))
(define-constant ERR-NOT-PLOT-OWNER (err u105))

(define-fungible-token soil-health-token)

(define-data-var total-plots uint u0)
(define-data-var token-reward-per-reading uint u10)
(define-data-var organic-practice-bonus uint u50)

(define-map plots 
  { plot-id: uint } 
  {
    owner: principal,
    latitude: int,
    longitude: int,
    size-hectares: uint,
    registration-block: uint,
    verified-organic: bool
  }
)

(define-map soil-readings
  { plot-id: uint, reading-id: uint }
  {
    ph-level: uint,
    nitrogen-ppm: uint,
    phosphorus-ppm: uint,
    potassium-ppm: uint,
    organic-matter-percent: uint,
    moisture-percent: uint,
    timestamp: uint,
    sensor-address: principal,
    data-hash: (buff 32)
  }
)

(define-map plot-reading-count
  { plot-id: uint }
  { count: uint }
)

(define-map farmer-profiles
  { farmer: principal }
  {
    total-plots: uint,
    total-readings: uint,
    organic-plots: uint,
    reputation-score: uint,
    total-tokens-earned: uint
  }
)

(define-map organic-certifications
  { plot-id: uint }
  {
    certified-by: principal,
    certification-date: uint,
    valid-until: uint,
    certification-hash: (buff 32)
  }
)

(define-map farmer-plots
  { farmer: principal }
  { plot-ids: (list 100 uint) }
)

(define-public (register-plot (latitude int) (longitude int) (size-hectares uint))
  (let 
    (
      (plot-id (+ (var-get total-plots) u1))
      (caller tx-sender)
    )
    (asserts! (> size-hectares u0) ERR-INVALID-DATA)
    (asserts! (is-none (map-get? plots { plot-id: plot-id })) ERR-PLOT-EXISTS)
    
    (map-set plots 
      { plot-id: plot-id }
      {
        owner: caller,
        latitude: latitude,
        longitude: longitude,
        size-hectares: size-hectares,
        registration-block: stacks-block-height,
        verified-organic: false
      }
    )
    
    (map-set plot-reading-count { plot-id: plot-id } { count: u0 })
    
    (var-set total-plots plot-id)
    
    (match (map-get? farmer-profiles { farmer: caller })
      existing-profile (map-set farmer-profiles 
        { farmer: caller }
        (merge existing-profile { total-plots: (+ (get total-plots existing-profile) u1) })
      )
      (map-set farmer-profiles 
        { farmer: caller }
        {
          total-plots: u1,
          total-readings: u0,
          organic-plots: u0,
          reputation-score: u100,
          total-tokens-earned: u0
        }
      )
    )
    (let ((current-plots (get plot-ids (default-to { plot-ids: (list) } (map-get? farmer-plots { farmer: caller })))))
      (asserts! (< (len current-plots) u100) ERR-INVALID-DATA)
      (map-set farmer-plots { farmer: caller } { plot-ids: (unwrap! (as-max-len? (append current-plots plot-id) u100) ERR-INVALID-DATA) })
    )
    
    (try! (ft-mint? soil-health-token u100 caller))
    (ok plot-id)
  )
)

(define-public (bulk-register-plots (plot-data (list 10 { latitude: int, longitude: int, size-hectares: uint })))
  (let
    (
      (caller tx-sender)
      (current-total (var-get total-plots))
      (new-total (+ current-total (len plot-data)))
    )
    (asserts! (> (len plot-data) u0) ERR-INVALID-DATA)
    (asserts! (<= (len plot-data) u10) ERR-INVALID-DATA)
    (var-set total-plots new-total)
    (ok (get plot-ids (fold bulk-register-helper plot-data { caller: caller, plot-ids: (list), current-id: current-total })))
  )
)

(define-private (bulk-register-helper (data { latitude: int, longitude: int, size-hectares: uint }) (acc { caller: principal, plot-ids: (list 10 uint), current-id: uint }))
  (let
    (
      (plot-id (+ (get current-id acc) u1))
      (caller (get caller acc))
    )
    (asserts! (> (get size-hectares data) u0) ERR-INVALID-DATA)
    (map-set plots
      { plot-id: plot-id }
      {
        owner: caller,
        latitude: (get latitude data),
        longitude: (get longitude data),
        size-hectares: (get size-hectares data),
        registration-block: stacks-block-height,
        verified-organic: false
      }
    )
    (map-set plot-reading-count { plot-id: plot-id } { count: u0 })
    (match (map-get? farmer-profiles { farmer: caller })
      existing-profile (map-set farmer-profiles
        { farmer: caller }
        (merge existing-profile { total-plots: (+ (get total-plots existing-profile) u1) })
      )
      (map-set farmer-profiles
        { farmer: caller }
        {
          total-plots: u1,
          total-readings: u0,
          organic-plots: u0,
          reputation-score: u100,
          total-tokens-earned: u0
        }
      )
    )
    (let ((current-plots (get plot-ids (default-to { plot-ids: (list) } (map-get? farmer-plots { farmer: caller })))))
      (asserts! (< (len current-plots) u100) ERR-INVALID-DATA)
      (map-set farmer-plots { farmer: caller } { plot-ids: (unwrap! (as-max-len? (append current-plots plot-id) u100) ERR-INVALID-DATA) })
    )
    (unwrap! (ft-mint? soil-health-token u100 caller) ERR-INVALID-DATA)
    {
      caller: caller,
      plot-ids: (unwrap! (as-max-len? (append (get plot-ids acc) plot-id) u10) ERR-INVALID-DATA),
      current-id: plot-id
    }
  )
)

(define-public (record-soil-data
  (plot-id uint)
  (ph-level uint)
  (nitrogen-ppm uint)
  (phosphorus-ppm uint)
  (potassium-ppm uint)
  (organic-matter-percent uint)
  (moisture-percent uint)
  (data-hash (buff 32))
)
  (let
    (
      (plot-info (unwrap! (map-get? plots { plot-id: plot-id }) ERR-PLOT-NOT-FOUND))
      (caller tx-sender)
      (current-reading-count (default-to { count: u0 } (map-get? plot-reading-count { plot-id: plot-id })))
      (new-reading-id (+ (get count current-reading-count) u1))
      (reward-amount (var-get token-reward-per-reading))
    )
    
    (asserts! (is-eq (get owner plot-info) caller) ERR-NOT-PLOT-OWNER)
    (asserts! (and (>= ph-level u0) (<= ph-level u140)) ERR-INVALID-DATA)
    (asserts! (<= nitrogen-ppm u1000) ERR-INVALID-DATA)
    (asserts! (<= phosphorus-ppm u1000) ERR-INVALID-DATA)
    (asserts! (<= potassium-ppm u1000) ERR-INVALID-DATA)
    (asserts! (<= organic-matter-percent u100) ERR-INVALID-DATA)
    (asserts! (<= moisture-percent u100) ERR-INVALID-DATA)
    
    (map-set soil-readings
      { plot-id: plot-id, reading-id: new-reading-id }
      {
        ph-level: ph-level,
        nitrogen-ppm: nitrogen-ppm,
        phosphorus-ppm: phosphorus-ppm,
        potassium-ppm: potassium-ppm,
        organic-matter-percent: organic-matter-percent,
        moisture-percent: moisture-percent,
        timestamp: stacks-block-height,
        sensor-address: caller,
        data-hash: data-hash
      }
    )
    
    (map-set plot-reading-count 
      { plot-id: plot-id }
      { count: new-reading-id }
    )
    
    (match (map-get? farmer-profiles { farmer: caller })
      existing-profile (map-set farmer-profiles 
        { farmer: caller }
        (merge existing-profile 
          { 
            total-readings: (+ (get total-readings existing-profile) u1),
            total-tokens-earned: (+ (get total-tokens-earned existing-profile) reward-amount)
          }
        )
      )
      false
    )
    
    (let ((bonus (if (get verified-organic plot-info) (var-get organic-practice-bonus) u0)))
      (try! (ft-mint? soil-health-token (+ reward-amount bonus) caller))
    )
    
    (ok new-reading-id)
  )
)

(define-public (certify-organic-plot (plot-id uint) (certification-hash (buff 32)) (valid-months uint))
  (let
    (
      (plot-info (unwrap! (map-get? plots { plot-id: plot-id }) ERR-PLOT-NOT-FOUND))
      (caller tx-sender)
      (valid-until (+ stacks-block-height (* valid-months u144))) 
    )
    
    (asserts! (is-eq caller CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> valid-months u0) ERR-INVALID-DATA)
    
    (map-set plots 
      { plot-id: plot-id }
      (merge plot-info { verified-organic: true })
    )
    
    (map-set organic-certifications
      { plot-id: plot-id }
      {
        certified-by: caller,
        certification-date: stacks-block-height,
        valid-until: valid-until,
        certification-hash: certification-hash
      }
    )
    
    (let ((plot-owner (get owner plot-info)))
      (match (map-get? farmer-profiles { farmer: plot-owner })
        existing-profile (map-set farmer-profiles 
          { farmer: plot-owner }
          (merge existing-profile 
            { 
              organic-plots: (+ (get organic-plots existing-profile) u1),
              reputation-score: (+ (get reputation-score existing-profile) u50)
            }
          )
        )
        false
      )
      (try! (ft-mint? soil-health-token u200 plot-owner))
    )
    
    (ok true)
  )
)

(define-public (transfer-plot-ownership (plot-id uint) (new-owner principal))
  (let
    (
      (plot-info (unwrap! (map-get? plots { plot-id: plot-id }) ERR-PLOT-NOT-FOUND))
      (caller tx-sender)
    )
    (begin
      (asserts! (is-eq (get owner plot-info) caller) ERR-NOT-PLOT-OWNER)

      (map-set plots
        { plot-id: plot-id }
        (merge plot-info { owner: new-owner })
      )

      (match (map-get? farmer-profiles { farmer: caller })
        old-profile (map-set farmer-profiles
          { farmer: caller }
          (merge old-profile { total-plots: (- (get total-plots old-profile) u1) })
        )
        true
      )

      (match (map-get? farmer-profiles { farmer: new-owner })
        new-profile (map-set farmer-profiles
          { farmer: new-owner }
          (merge new-profile { total-plots: (+ (get total-plots new-profile) u1) })
        )
        (begin
          (map-set farmer-profiles
            { farmer: new-owner }
            {
              total-plots: u1,
              total-readings: u0,
              organic-plots: u0,
              reputation-score: u100,
              total-tokens-earned: u0
            }
          )
          (let ((new-plots (get plot-ids (default-to { plot-ids: (list) } (map-get? farmer-plots { farmer: new-owner })))))
            (asserts! (< (len new-plots) u100) ERR-INVALID-DATA)
            (map-set farmer-plots { farmer: new-owner } { plot-ids: (unwrap! (as-max-len? (append new-plots plot-id) u100) ERR-INVALID-DATA) })
          )
        )
      )

      (let ((old-plots (get plot-ids (default-to { plot-ids: (list) } (map-get? farmer-plots { farmer: caller })))))
        (map-set farmer-plots { farmer: caller } { plot-ids: (filter (lambda (id) (not (is-eq id plot-id))) old-plots) })
      )

      (ok true)
    )
  )
)

(define-public (update-reward-rates (reading-reward uint) (organic-bonus uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set token-reward-per-reading reading-reward)
    (var-set organic-practice-bonus organic-bonus)
    (ok true)
  )
)
(define-public (transfer-tokens (amount uint) (to principal))
  (begin
    (asserts! (> amount u0) ERR-INVALID-DATA)
    (try! (ft-transfer? soil-health-token amount tx-sender to))
    (ok true)
  )
)

(define-read-only (get-plot-info (plot-id uint))
  (map-get? plots { plot-id: plot-id })
)

(define-read-only (get-soil-reading (plot-id uint) (reading-id uint))
  (map-get? soil-readings { plot-id: plot-id, reading-id: reading-id })
)

(define-read-only (get-plot-reading-count (plot-id uint))
  (default-to { count: u0 } (map-get? plot-reading-count { plot-id: plot-id }))
)

(define-read-only (get-farmer-profile (farmer principal))
  (map-get? farmer-profiles { farmer: farmer })
)

(define-read-only (get-organic-certification (plot-id uint))
  (map-get? organic-certifications { plot-id: plot-id })
)

(define-read-only (get-total-plots)
  (var-get total-plots)
)

(define-read-only (get-token-balance (account principal))
  (ft-get-balance soil-health-token account)
)

(define-read-only (calculate-soil-health-score (ph uint) (nitrogen uint) (phosphorus uint) (potassium uint) (organic-matter uint))
  (let
    (
      (ph-score (if (and (>= ph u60) (<= ph u75)) u25 u0))
      (n-score (if (>= nitrogen u20) u20 u0))
      (p-score (if (>= phosphorus u15) u20 u0))
      (k-score (if (>= potassium u80) u15 u0))
      (om-score (if (>= organic-matter u30) u20 u0))
    )
    (+ ph-score n-score p-score k-score om-score)
  )
)

(define-read-only (is-certification-valid (plot-id uint))
  (match (map-get? organic-certifications { plot-id: plot-id })
    cert-info (>= (get valid-until cert-info) stacks-block-height)
    false
  )
)

(define-read-only (get-plot-history (plot-id uint))
  (let
    (
      (reading-count (get count (get-plot-reading-count plot-id)))
    )
    {
      total-readings: reading-count,
      plot-id: plot-id
    }
  )
)

(try! (ft-mint? soil-health-token u1000 CONTRACT-OWNER))

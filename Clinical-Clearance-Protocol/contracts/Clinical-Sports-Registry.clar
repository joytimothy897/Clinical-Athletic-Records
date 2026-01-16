;; Athletic Health And Injury Management System Smart Contract
;; A decentralized blockchain platform for managing athlete health records, tracking injuries,
;; coordinating medical clearances, and analyzing performance data. Provides tamper-proof health
;; documentation while enabling secure collaboration between athletes, medical staff, and teams.

;; Error constants for contract operations
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-UNAUTHORIZED-ACCESS (err u103))
(define-constant ERR-INVALID-INPUT-DATA (err u104))
(define-constant ERR-CLEARANCE-REQUIRED (err u105))
(define-constant ERR-INVALID-SEVERITY-LEVEL (err u106))
(define-constant ERR-FUTURE-DATE-NOT-ALLOWED (err u107))
(define-constant ERR-NOT-MEDICALLY-CLEARED (err u108))

;; Contract administrator principal
(define-constant contract-administrator tx-sender)

;; Injury severity classification thresholds (1-10 scale)
(define-constant severity-level-minor u1)
(define-constant severity-level-moderate u5)
(define-constant severity-level-severe u8)
(define-constant severity-level-critical u10)

;; Risk assessment calculation weights
(define-constant risk-weight-total-injuries u10)
(define-constant risk-weight-active-injuries u25)

;; Mathematical and time conversion constants
(define-constant percentage-factor u100)
(define-constant blocks-per-day u144)
(define-constant blocks-per-month u4380)
(define-constant blocks-per-year u52560)
(define-constant months-per-year u12)
(define-constant base-year u2024)

;; Global system counters and initialization tracking
(define-data-var injury-id-counter uint u1)
(define-data-var athlete-id-counter uint u1)
(define-data-var total-injuries-recorded uint u0)
(define-data-var total-clearances-issued uint u0)
(define-data-var system-init-block uint u0)

;; Athlete profile storage with comprehensive health and registration information
(define-map athlete-registry
  { athlete-id: uint }
  {
    full-name: (string-ascii 50),
    sport: (string-ascii 30),
    team: (string-ascii 50),
    birth-date: uint,
    position: (string-ascii 30),
    is-cleared: bool,
    registered-by: principal,
    created-at: uint,
    total-injuries: uint,
    active-injuries: uint,
    last-injury-date: (optional uint)
  }
)

;; Maps wallet addresses to athlete identifiers for authentication
(define-map wallet-athlete-mapping
  { wallet: principal }
  { athlete-id: uint }
)

;; Comprehensive injury records with medical documentation and status tracking
(define-map injury-database
  { injury-id: uint }
  {
    athlete-id: uint,
    injury-type: (string-ascii 50),
    body-part: (string-ascii 30),
    severity: uint,
    occurred-at: uint,
    description: (string-ascii 200),
    reported-by: principal,
    created-at: uint,
    is-cleared: bool,
    cleared-at: (optional uint),
    cleared-by: (optional principal),
    recovery-time: (optional uint),
    needs-treatment: bool,
    medical-notes: (optional (string-ascii 300))
  }
)

;; Authorized medical professional credentials and activity tracking
(define-map medical-staff-registry
  { staff-principal: principal }
  {
    name: (string-ascii 50),
    credentials: (string-ascii 100),
    specialty: (string-ascii 50),
    authorized-by: principal,
    authorized-at: uint,
    clearances-issued: uint,
    is-active: bool
  }
)

;; Team-level aggregated health and injury metrics
(define-map team-health-metrics
  { team-name: (string-ascii 50) }
  {
    total-athletes: uint,
    total-injuries: uint,
    active-injuries: uint,
    cleared-injuries: uint,
    high-risk-count: uint,
    last-updated: uint
  }
)

;; Sport-specific injury pattern analytics by affected body part
(define-map sport-injury-analytics
  { sport: (string-ascii 30), body-part: (string-ascii 30) }
  {
    incident-count: uint,
    avg-severity: uint,
    avg-recovery: uint,
    common-type: (string-ascii 50)
  }
)

;; Global injury type occurrence and severity tracking
(define-map injury-type-analytics
  { injury-type: (string-ascii 50) }
  {
    occurrence-count: uint,
    total-severity: uint,
    affected-sports: (list 10 (string-ascii 30))
  }
)

;; Monthly aggregated injury reports for trend analysis
(define-map monthly-injury-reports
  { year: uint, month: uint }
  {
    total-incidents: uint,
    severe-incidents: uint,
    affected-teams: uint,
    top-sport: (string-ascii 30),
    avg-recovery: uint,
    clearance-rate: uint
  }
)

;; Retrieves athlete profile by unique identifier
(define-read-only (fetch-athlete-profile (athlete-id uint))
  (map-get? athlete-registry { athlete-id: athlete-id })
)

;; Retrieves athlete profile using wallet address lookup
(define-read-only (fetch-athlete-by-wallet (wallet principal))
  (match (map-get? wallet-athlete-mapping { wallet: wallet })
    mapping-data (fetch-athlete-profile (get athlete-id mapping-data))
    none
  )
)

;; Retrieves complete injury record by identifier
(define-read-only (fetch-injury-record (injury-id uint))
  (map-get? injury-database { injury-id: injury-id })
)

;; Verifies if principal has active medical staff authorization
(define-read-only (verify-medical-staff (staff-principal principal))
  (match (map-get? medical-staff-registry { staff-principal: staff-principal })
    staff-data (get is-active staff-data)
    false
  )
)

;; Retrieves medical staff member profile and credentials
(define-read-only (fetch-medical-staff-profile (staff-principal principal))
  (map-get? medical-staff-registry { staff-principal: staff-principal })
)

;; Compiles system-wide statistics and operational metrics
(define-read-only (fetch-system-statistics)
  {
    total-athletes: (- (var-get athlete-id-counter) u1),
    total-injuries: (var-get total-injuries-recorded),
    total-clearances: (var-get total-clearances-issued),
    pending-clearances: (- (var-get total-injuries-recorded) (var-get total-clearances-issued)),
    system-uptime: (- block-height (var-get system-init-block))
  }
)

;; Retrieves team health metrics and statistics
(define-read-only (fetch-team-health-metrics (team-name (string-ascii 50)))
  (map-get? team-health-metrics { team-name: team-name })
)

;; Retrieves sport-specific injury statistics for body part
(define-read-only (fetch-sport-injury-stats (sport (string-ascii 30)) (body-part (string-ascii 30)))
  (map-get? sport-injury-analytics { sport: sport, body-part: body-part })
)

;; Retrieves injury type occurrence statistics
(define-read-only (fetch-injury-type-stats (injury-type (string-ascii 50)))
  (map-get? injury-type-analytics { injury-type: injury-type })
)

;; Retrieves monthly injury report for specified period
(define-read-only (fetch-monthly-report (year uint) (month uint))
  (map-get? monthly-injury-reports { year: year, month: month })
)

;; Calculates athlete risk score based on injury history and active status
(define-read-only (calculate-athlete-risk-score (athlete-id uint))
  (match (fetch-athlete-profile athlete-id)
    athlete-data
      (let ((total-count (get total-injuries athlete-data))
            (active-count (get active-injuries athlete-data)))
        (+ (* total-count risk-weight-total-injuries) 
           (* active-count risk-weight-active-injuries))
      )
    u0
  )
)

;; Retrieves count of high-risk athletes on team
(define-read-only (fetch-team-high-risk-count (team-name (string-ascii 50)))
  (match (fetch-team-health-metrics team-name)
    team-data (get high-risk-count team-data)
    u0
  )
)

;; Checks if athlete is medically cleared for participation
(define-read-only (check-athlete-clearance (athlete-id uint))
  (match (fetch-athlete-profile athlete-id)
    athlete-data (get is-cleared athlete-data)
    false
  )
)

;; Returns current injury identifier counter value
(define-read-only (fetch-injury-counter)
  (var-get injury-id-counter)
)

;; Returns current athlete identifier counter value
(define-read-only (fetch-athlete-counter)
  (var-get athlete-id-counter)
)

;; Validates principal is not the zero address
(define-private (validate-principal (input-principal principal))
  (not (is-eq input-principal 'SP000000000000000000002Q6VF78))
)

;; Validates 30-character string meets minimum length requirement
(define-private (validate-string-30 (input-string (string-ascii 30)) (min-length uint))
  (and (>= (len input-string) min-length) (not (is-eq input-string "")))
)

;; Validates 50-character string meets minimum length requirement
(define-private (validate-string-50 (input-string (string-ascii 50)) (min-length uint))
  (and (>= (len input-string) min-length) (not (is-eq input-string "")))
)

;; Validates 100-character string meets minimum length requirement
(define-private (validate-string-100 (input-string (string-ascii 100)) (min-length uint))
  (and (>= (len input-string) min-length) (not (is-eq input-string "")))
)

;; Validates 200-character string meets minimum length requirement
(define-private (validate-string-200 (input-string (string-ascii 200)) (min-length uint))
  (and (>= (len input-string) min-length) (not (is-eq input-string "")))
)

;; Validates 300-character string meets minimum length requirement
(define-private (validate-string-300 (input-string (string-ascii 300)) (min-length uint))
  (and (>= (len input-string) min-length) (not (is-eq input-string "")))
)

;; Validates numeric value falls within specified range
(define-private (validate-numeric-range (value uint) (min-value uint) (max-value uint))
  (and (>= value min-value) (<= value max-value))
)

;; Sanitizes 30-character string input by ensuring non-empty content
(define-private (sanitize-string-30 (input-string (string-ascii 30)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 50-character string input by ensuring non-empty content
(define-private (sanitize-string-50 (input-string (string-ascii 50)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 100-character string input by ensuring non-empty content
(define-private (sanitize-string-100 (input-string (string-ascii 100)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 200-character string input by ensuring non-empty content
(define-private (sanitize-string-200 (input-string (string-ascii 200)))
  (if (> (len input-string) u0) input-string "")
)

;; Sanitizes 300-character string input by ensuring non-empty content
(define-private (sanitize-string-300 (input-string (string-ascii 300)))
  (if (> (len input-string) u0) input-string "")
)

;; Initializes the athletic health management system (administrator only)
(define-public (initialize-system)
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-OWNER-ONLY)
    (asserts! (is-eq (var-get system-init-block) u0) ERR-ALREADY-EXISTS)
    (var-set system-init-block block-height)
    (ok true)
  )
)

;; Registers new authorized medical professional (administrator only)
(define-public (register-medical-staff
  (staff-principal principal)
  (name (string-ascii 50))
  (credentials (string-ascii 100))
  (specialty (string-ascii 50)))
  (let ((validated-principal staff-principal)
        (clean-name (sanitize-string-50 name))
        (clean-credentials (sanitize-string-100 credentials))
        (clean-specialty (sanitize-string-50 specialty)))
    (begin
      (asserts! (is-eq tx-sender contract-administrator) ERR-OWNER-ONLY)
      (asserts! (validate-principal validated-principal) ERR-INVALID-INPUT-DATA)
      (asserts! (validate-string-50 clean-name u1) ERR-INVALID-INPUT-DATA)
      (asserts! (validate-string-100 clean-credentials u1) ERR-INVALID-INPUT-DATA)
      (asserts! (validate-string-50 clean-specialty u1) ERR-INVALID-INPUT-DATA)
      (asserts! (is-none (map-get? medical-staff-registry { staff-principal: validated-principal })) ERR-ALREADY-EXISTS)
      
      (map-set medical-staff-registry
        { staff-principal: validated-principal }
        {
          name: clean-name,
          credentials: clean-credentials,
          specialty: clean-specialty,
          authorized-by: tx-sender,
          authorized-at: block-height,
          clearances-issued: u0,
          is-active: true
        }
      )
      (ok true)
    )
  )
)

;; Deactivates medical professional authorization (administrator only)
(define-public (deactivate-medical-staff (staff-principal principal))
  (let ((validated-principal staff-principal))
    (begin
      (asserts! (is-eq tx-sender contract-administrator) ERR-OWNER-ONLY)
      (asserts! (validate-principal validated-principal) ERR-INVALID-INPUT-DATA)
      (match (fetch-medical-staff-profile validated-principal)
        staff-record (map-set medical-staff-registry
          { staff-principal: validated-principal }
          (merge staff-record { is-active: false })
        )
        false
      )
      (ok true)
    )
  )
)

;; Creates new athlete profile in the system
(define-public (create-athlete-profile 
  (full-name (string-ascii 50))
  (sport (string-ascii 30))
  (team (string-ascii 50))
  (position (string-ascii 30))
  (birth-date uint))
  (let ((new-id (var-get athlete-id-counter))
        (clean-name (sanitize-string-50 full-name))
        (clean-sport (sanitize-string-30 sport))
        (clean-team (sanitize-string-50 team))
        (clean-position (sanitize-string-30 position)))
    (asserts! (is-none (map-get? wallet-athlete-mapping { wallet: tx-sender })) ERR-ALREADY-EXISTS)
    (asserts! (validate-string-50 clean-name u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-string-30 clean-sport u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-string-50 clean-team u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-string-30 clean-position u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-numeric-range birth-date u1 block-height) ERR-INVALID-INPUT-DATA)
    
    (map-set athlete-registry
      { athlete-id: new-id }
      {
        full-name: clean-name,
        sport: clean-sport,
        team: clean-team,
        birth-date: birth-date,
        position: clean-position,
        is-cleared: true,
        registered-by: tx-sender,
        created-at: block-height,
        total-injuries: u0,
        active-injuries: u0,
        last-injury-date: none
      }
    )
    
    (map-set wallet-athlete-mapping
      { wallet: tx-sender }
      { athlete-id: new-id }
    )
    
    (update-team-statistics clean-team 1 u0 u0 u0 u0)
    (var-set athlete-id-counter (+ new-id u1))
    (ok new-id)
  )
)

;; Updates existing athlete profile information
(define-public (modify-athlete-profile
  (full-name (string-ascii 50))
  (sport (string-ascii 30))
  (team (string-ascii 50))
  (position (string-ascii 30)))
  (let ((clean-name (sanitize-string-50 full-name))
        (clean-sport (sanitize-string-30 sport))
        (clean-team (sanitize-string-50 team))
        (clean-position (sanitize-string-30 position)))
    (begin
      (match (map-get? wallet-athlete-mapping { wallet: tx-sender })
        mapping-data
          (let ((athlete-id (get athlete-id mapping-data)))
            (asserts! (validate-string-50 clean-name u1) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-string-30 clean-sport u1) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-string-50 clean-team u1) ERR-INVALID-INPUT-DATA)
            (asserts! (validate-string-30 clean-position u1) ERR-INVALID-INPUT-DATA)
            
            (match (fetch-athlete-profile athlete-id)
              current-profile
                (let ((previous-team (get team current-profile)))
                  (map-set athlete-registry
                    { athlete-id: athlete-id }
                    (merge current-profile {
                      full-name: clean-name,
                      sport: clean-sport,
                      team: clean-team,
                      position: clean-position
                    })
                  )
                  
                  (if (not (is-eq previous-team clean-team))
                    (begin
                      (update-team-statistics previous-team -1 u0 u0 u0 u0)
                      (update-team-statistics clean-team 1 u0 u0 u0 u0)
                    )
                    true
                  )
                )
              false
            )
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Documents new injury incident for athlete
(define-public (document-injury
  (athlete-id uint)
  (injury-type (string-ascii 50))
  (body-part (string-ascii 30))
  (severity uint)
  (occurred-at uint)
  (description (string-ascii 200))
  (needs-treatment bool))
  (let ((new-id (var-get injury-id-counter))
        (clean-type (sanitize-string-50 injury-type))
        (clean-body-part (sanitize-string-30 body-part))
        (clean-description (sanitize-string-200 description)))
    (asserts! (is-some (fetch-athlete-profile athlete-id)) ERR-NOT-FOUND)
    (asserts! (validate-string-50 clean-type u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-string-30 clean-body-part u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-string-200 clean-description u1) ERR-INVALID-INPUT-DATA)
    (asserts! (validate-numeric-range severity u1 u10) ERR-INVALID-SEVERITY-LEVEL)
    (asserts! (validate-numeric-range occurred-at u1 block-height) ERR-INVALID-INPUT-DATA)
    
    (map-set injury-database
      { injury-id: new-id }
      {
        athlete-id: athlete-id,
        injury-type: clean-type,
        body-part: clean-body-part,
        severity: severity,
        occurred-at: occurred-at,
        description: clean-description,
        reported-by: tx-sender,
        created-at: block-height,
        is-cleared: false,
        cleared-at: none,
        cleared-by: none,
        recovery-time: none,
        needs-treatment: needs-treatment,
        medical-notes: none
      }
    )
    
    (match (fetch-athlete-profile athlete-id)
      athlete-data
        (let ((new-total (+ (get total-injuries athlete-data) u1))
              (new-active (+ (get active-injuries athlete-data) u1)))
          (map-set athlete-registry
            { athlete-id: athlete-id }
            (merge athlete-data {
              is-cleared: false,
              total-injuries: new-total,
              active-injuries: new-active,
              last-injury-date: (some occurred-at)
            })
          )
          
          (update-injury-analytics-data (get team athlete-data) 
                                        (get sport athlete-data) 
                                        clean-body-part 
                                        severity)
        )
      false
    )
    
    (var-set total-injuries-recorded (+ (var-get total-injuries-recorded) u1))
    (var-set injury-id-counter (+ new-id u1))
    (update-injury-type-tracking clean-type severity)
    (update-monthly-injury-tracking occurred-at severity)
    (ok new-id)
  )
)

;; Issues medical clearance for injury (medical staff only)
(define-public (issue-medical-clearance 
  (injury-id uint) 
  (recovery-time uint) 
  (medical-notes (string-ascii 300)))
  (let ((validated-id injury-id)
        (clean-notes (sanitize-string-300 medical-notes)))
    (begin
      (asserts! (verify-medical-staff tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (validate-numeric-range validated-id u1 (var-get injury-id-counter)) ERR-INVALID-INPUT-DATA)
      (asserts! (validate-string-300 clean-notes u1) ERR-INVALID-INPUT-DATA)
      
      (match (fetch-injury-record validated-id)
        injury-data
          (let ((athlete-id (get athlete-id injury-data)))
            (map-set injury-database
              { injury-id: validated-id }
              (merge injury-data {
                is-cleared: true,
                cleared-at: (some block-height),
                cleared-by: (some tx-sender),
                recovery-time: (some recovery-time),
                medical-notes: (some clean-notes)
              })
            )
            
            (match (fetch-athlete-profile athlete-id)
              athlete-data
                (let ((new-active (- (get active-injuries athlete-data) u1)))
                  (map-set athlete-registry
                    { athlete-id: athlete-id }
                    (merge athlete-data {
                      active-injuries: new-active,
                      is-cleared: (is-eq new-active u0)
                    })
                  )
                  (update-clearance-tracking (get team athlete-data))
                )
              false
            )
            
            (match (fetch-medical-staff-profile tx-sender)
              staff-data (map-set medical-staff-registry
                { staff-principal: tx-sender }
                (merge staff-data {
                  clearances-issued: (+ (get clearances-issued staff-data) u1)
                })
              )
              false
            )
            
            (var-set total-clearances-issued (+ (var-get total-clearances-issued) u1))
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Generates comprehensive team performance report
(define-public (generate-team-report (team-name (string-ascii 50)))
  (let ((clean-team (sanitize-string-50 team-name))
        (team-data (fetch-team-health-metrics clean-team))
        (system-stats (fetch-system-statistics)))
    (begin
      (asserts! (validate-string-50 clean-team u1) ERR-INVALID-INPUT-DATA)
      (if (is-some team-data)
        (let ((team-record (unwrap-panic team-data)))
          (ok {
            team-name: clean-team,
            injury-rate: (if (> (get total-athletes team-record) u0)
              (/ (* (get total-injuries team-record) percentage-factor) 
                 (get total-athletes team-record))
              u0),
            clearance-rate: (if (> (get total-injuries team-record) u0)
              (/ (* (get cleared-injuries team-record) percentage-factor) 
                 (get total-injuries team-record))
              u0),
            high-risk-rate: (if (> (get total-athletes team-record) u0)
              (/ (* (get high-risk-count team-record) percentage-factor) 
                 (get total-athletes team-record))
              u0),
            benchmark: {
              above-average: (> (get total-injuries team-record) 
                (/ (get total-injuries system-stats) 
                   (get-maximum (get total-athletes system-stats) u1))),
              last-update: (get last-updated team-record)
            }
          })
        )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Updates team statistics with incremental changes
(define-private (update-team-statistics 
  (team-name (string-ascii 50))
  (athlete-delta int)
  (injury-delta uint)
  (active-delta uint)
  (cleared-delta uint)
  (risk-delta uint))
  (let ((clean-team (sanitize-string-50 team-name))
        (current-metrics (default-to
    {
      total-athletes: u0,
      total-injuries: u0,
      active-injuries: u0,
      cleared-injuries: u0,
      high-risk-count: u0,
      last-updated: u0
    }
    (fetch-team-health-metrics clean-team))))
    (map-set team-health-metrics
      { team-name: clean-team }
      {
        total-athletes: (if (>= athlete-delta 0)
          (+ (get total-athletes current-metrics) (to-uint athlete-delta))
          (if (>= (get total-athletes current-metrics) (to-uint (- athlete-delta)))
            (- (get total-athletes current-metrics) (to-uint (- athlete-delta)))
            u0)),
        total-injuries: (+ (get total-injuries current-metrics) injury-delta),
        active-injuries: (+ (get active-injuries current-metrics) active-delta),
        cleared-injuries: (+ (get cleared-injuries current-metrics) cleared-delta),
        high-risk-count: (+ (get high-risk-count current-metrics) risk-delta),
        last-updated: block-height
      }
    )
  )
)

;; Updates injury analytics across multiple tracking dimensions
(define-private (update-injury-analytics-data 
  (team-name (string-ascii 50))
  (sport (string-ascii 30))
  (body-part (string-ascii 30))
  (severity uint))
  (begin
    (update-team-statistics team-name 0 u1 u1 u0 u0)
    (update-sport-injury-patterns sport body-part severity)
  )
)

;; Updates clearance statistics for team
(define-private (update-clearance-tracking (team-name (string-ascii 50)))
  (update-team-statistics team-name 0 u0 (- u0 u1) u1 u0)
)

;; Updates sport-specific injury pattern statistics
(define-private (update-sport-injury-patterns 
  (sport (string-ascii 30))
  (body-part (string-ascii 30))
  (severity uint))
  (let ((current-stats (default-to
    {
      incident-count: u0,
      avg-severity: u0,
      avg-recovery: u0,
      common-type: ""
    }
    (fetch-sport-injury-stats sport body-part))))
    (map-set sport-injury-analytics
      { sport: sport, body-part: body-part }
      (merge current-stats {
        incident-count: (+ (get incident-count current-stats) u1),
        avg-severity: (/ (+ (* (get avg-severity current-stats) 
          (get incident-count current-stats)) severity)
          (+ (get incident-count current-stats) u1))
      })
    )
  )
)

;; Updates injury type occurrence and severity tracking
(define-private (update-injury-type-tracking 
  (injury-type (string-ascii 50))
  (severity uint))
  (let ((current-stats (default-to
    {
      occurrence-count: u0,
      total-severity: u0,
      affected-sports: (list)
    }
    (fetch-injury-type-stats injury-type))))
    (map-set injury-type-analytics
      { injury-type: injury-type }
      {
        occurrence-count: (+ (get occurrence-count current-stats) u1),
        total-severity: (+ (get total-severity current-stats) severity),
        affected-sports: (get affected-sports current-stats)
      }
    )
  )
)

;; Updates monthly aggregated injury statistics
(define-private (update-monthly-injury-tracking (occurred-at uint) (severity uint))
  (let ((year-value (calculate-year occurred-at))
        (month-value (calculate-month occurred-at)))
    (let ((current-report (default-to
      {
        total-incidents: u0,
        severe-incidents: u0,
        affected-teams: u0,
        top-sport: "",
        avg-recovery: u0,
        clearance-rate: u0
      }
      (fetch-monthly-report year-value month-value))))
      (map-set monthly-injury-reports
        { year: year-value, month: month-value }
        (merge current-report {
          total-incidents: (+ (get total-incidents current-report) u1),
          severe-incidents: (if (>= severity severity-level-severe)
            (+ (get severe-incidents current-report) u1)
            (get severe-incidents current-report))
        })
      )
    )
  )
)

;; Calculates calendar year from blockchain block height
(define-private (calculate-year (block-height-value uint))
  (+ base-year (/ block-height-value blocks-per-year))
)

;; Calculates calendar month from blockchain block height
(define-private (calculate-month (block-height-value uint))
  (+ u1 (mod (/ block-height-value blocks-per-month) months-per-year))
)

;; Returns maximum value between two unsigned integers
(define-private (get-maximum (first-value uint) (second-value uint))
  (if (> first-value second-value) first-value second-value)
)

;; Checks if string contains any content
(define-private (string-has-content (input-string (string-ascii 200)))
  (> (len input-string) u0)
)

;; Checks if athlete currently has active injuries
(define-private (athlete-has-active-injuries (athlete-id uint))
  (match (fetch-athlete-profile athlete-id)
    athlete-data (> (get active-injuries athlete-data) u0)
    false
  )
)

;; Classifies numeric severity into descriptive category label
(define-private (get-severity-classification (severity uint))
  (if (<= severity severity-level-minor)
    "minor"
    (if (<= severity severity-level-moderate)
      "moderate"
      (if (<= severity severity-level-severe)
        "severe"
        "critical"
      )
    )
  )
)

;; Validates date is not in future
(define-private (validate-date-not-future (date uint) (max-date uint))
  (and (> date u0) (<= date max-date))
)

;; Calculates percentage with precision scaling factor
(define-private (calculate-percentage (numerator uint) (denominator uint))
  (if (> denominator u0)
    (/ (* numerator percentage-factor) denominator)
    u0
  )
)

;; Batch updates team statistics with optional recalculation (administrator only)
(define-public (batch-refresh-team-metrics 
  (team-name (string-ascii 50))
  (force-recalculation bool))
  (let ((clean-team (sanitize-string-50 team-name)))
    (begin
      (asserts! (is-eq tx-sender contract-administrator) ERR-OWNER-ONLY)
      (asserts! (validate-string-50 clean-team u1) ERR-INVALID-INPUT-DATA)
      
      (if force-recalculation
        (let ((reset-metrics {
          total-athletes: u0,
          total-injuries: u0,
          active-injuries: u0,
          cleared-injuries: u0,
          high-risk-count: u0,
          last-updated: block-height
        }))
          (map-set team-health-metrics
            { team-name: clean-team }
            reset-metrics
          )
        )
        true
      )
      (ok true)
    )
  )
)

;; Emergency clearance override for critical situations (administrator only)
(define-public (emergency-override-clearance 
  (injury-id uint)
  (justification (string-ascii 200)))
  (let ((validated-id injury-id)
        (clean-justification (sanitize-string-200 justification)))
    (begin
      (asserts! (is-eq tx-sender contract-administrator) ERR-OWNER-ONLY)
      (asserts! (validate-numeric-range validated-id u1 (var-get injury-id-counter)) ERR-INVALID-INPUT-DATA)
      (asserts! (validate-string-200 clean-justification u1) ERR-INVALID-INPUT-DATA)
      
      (match (fetch-injury-record validated-id)
        injury-data
          (let ((athlete-id (get athlete-id injury-data)))
            (map-set injury-database
              { injury-id: validated-id }
              (merge injury-data {
                is-cleared: true,
                cleared-at: (some block-height),
                cleared-by: (some tx-sender),
                recovery-time: (some u0),
                medical-notes: (some clean-justification)
              })
            )
            
            (match (fetch-athlete-profile athlete-id)
              athlete-data
                (let ((new-active (- (get active-injuries athlete-data) u1)))
                  (map-set athlete-registry
                    { athlete-id: athlete-id }
                    (merge athlete-data {
                      active-injuries: new-active,
                      is-cleared: (is-eq new-active u0)
                    })
                  )
                )
              false
            )
            
            (var-set total-clearances-issued (+ (var-get total-clearances-issued) u1))
            (ok true)
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Performs comprehensive risk assessment for team (medical staff only)
(define-public (conduct-team-risk-assessment (team-name (string-ascii 50)))
  (let ((clean-team (sanitize-string-50 team-name)))
    (begin
      (asserts! (verify-medical-staff tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (validate-string-50 clean-team u1) ERR-INVALID-INPUT-DATA)
      
      (match (fetch-team-health-metrics clean-team)
        team-data
          (let ((updated-metrics (merge team-data {
            last-updated: block-height
          })))
            (map-set team-health-metrics
              { team-name: clean-team }
              updated-metrics
            )
            (ok (get high-risk-count updated-metrics))
          )
        ERR-NOT-FOUND
      )
    )
  )
)

;; Generates comprehensive system health report (administrator or medical staff)
(define-public (generate-system-health-report)
  (begin
    (asserts! (or (is-eq tx-sender contract-administrator) 
                  (verify-medical-staff tx-sender)) ERR-UNAUTHORIZED-ACCESS)
    
    (let ((system-stats (fetch-system-statistics)))
      (ok {
        status: "operational",
        utilization: {
          total-athletes: (get total-athletes system-stats),
          total-injuries: (get total-injuries system-stats),
          total-clearances: (get total-clearances system-stats),
          pending-clearances: (get pending-clearances system-stats)
        },
        performance: {
          clearance-rate: (calculate-percentage 
            (get total-clearances system-stats) 
            (get total-injuries system-stats)),
          uptime-blocks: (get system-uptime system-stats),
          init-block: (var-get system-init-block)
        },
        integrity: "verified",
        generated-at: block-height
      })
    )
  )
)
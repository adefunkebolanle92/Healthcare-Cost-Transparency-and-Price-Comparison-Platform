;; Healthcare Affordability Assistance Contract
;; Connects patients with financial assistance programs

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-PROGRAM-NOT-FOUND (err u501))
(define-constant ERR-INVALID-INPUT (err u502))
(define-constant ERR-APPLICATION-NOT-FOUND (err u503))
(define-constant ERR-ALREADY-APPLIED (err u504))
(define-constant ERR-INELIGIBLE (err u505))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data structures
(define-map assistance-programs
  { program-id: (string-ascii 50) }
  {
    program-name: (string-ascii 100),
    sponsor-organization: (string-ascii 100),
    program-type: (string-ascii 30),
    max-income-threshold: uint,
    min-income-threshold: uint,
    max-assistance-amount: uint,
    coverage-percentage: uint,
    geographic-restriction: (optional (string-ascii 100)),
    procedure-restrictions: (optional (string-ascii 200)),
    is-active: bool,
    created-date: uint
  }
)

(define-map patient-applications
  { patient-id: principal, program-id: (string-ascii 50) }
  {
    application-date: uint,
    annual-income: uint,
    household-size: uint,
    medical-expenses: uint,
    requested-amount: uint,
    status: (string-ascii 20),
    approval-date: (optional uint),
    approved-amount: (optional uint),
    expiration-date: (optional uint)
  }
)

(define-map payment-plans
  { patient-id: principal, plan-id: uint }
  {
    provider-id: principal,
    total-amount: uint,
    monthly-payment: uint,
    interest-rate: uint,
    term-months: uint,
    remaining-balance: uint,
    next-payment-date: uint,
    status: (string-ascii 20),
    created-date: uint
  }
)

(define-map charity-care-eligibility
  { patient-id: principal, provider-id: principal }
  {
    income-level: uint,
    household-size: uint,
    eligibility-percentage: uint,
    approved-amount: uint,
    valid-until: uint,
    last-verified: uint
  }
)

(define-map government-programs
  { program-code: (string-ascii 20) }
  {
    program-name: (string-ascii 100),
    administering-agency: (string-ascii 100),
    eligibility-criteria: (string-ascii 300),
    benefit-amount: uint,
    application-process: (string-ascii 200),
    is-federal: bool,
    is-active: bool
  }
)

;; Data variables
(define-data-var total-programs uint u0)
(define-data-var total-applications uint u0)
(define-data-var plan-counter uint u0)

;; Public functions

;; Register assistance program
(define-public (register-assistance-program
  (program-id (string-ascii 50))
  (program-name (string-ascii 100))
  (sponsor-organization (string-ascii 100))
  (program-type (string-ascii 30))
  (max-income-threshold uint)
  (min-income-threshold uint)
  (max-assistance-amount uint)
  (coverage-percentage uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len program-id) u0) ERR-INVALID-INPUT)
    (asserts! (> (len program-name) u0) ERR-INVALID-INPUT)
    (asserts! (< min-income-threshold max-income-threshold) ERR-INVALID-INPUT)
    (asserts! (<= coverage-percentage u100) ERR-INVALID-INPUT)
    (map-set assistance-programs
      { program-id: program-id }
      {
        program-name: program-name,
        sponsor-organization: sponsor-organization,
        program-type: program-type,
        max-income-threshold: max-income-threshold,
        min-income-threshold: min-income-threshold,
        max-assistance-amount: max-assistance-amount,
        coverage-percentage: coverage-percentage,
        geographic-restriction: none,
        procedure-restrictions: none,
        is-active: true,
        created-date: block-height
      }
    )
    (var-set total-programs (+ (var-get total-programs) u1))
    (ok program-id)
  )
)

;; Apply for assistance program
(define-public (apply-for-assistance
  (program-id (string-ascii 50))
  (annual-income uint)
  (household-size uint)
  (medical-expenses uint)
  (requested-amount uint))
  (let (
    (patient-id tx-sender)
    (program (map-get? assistance-programs { program-id: program-id }))
    (existing-application (map-get? patient-applications { patient-id: patient-id, program-id: program-id }))
  )
    (asserts! (is-some program) ERR-PROGRAM-NOT-FOUND)
    (asserts! (is-none existing-application) ERR-ALREADY-APPLIED)
    (asserts! (> annual-income u0) ERR-INVALID-INPUT)
    (asserts! (> household-size u0) ERR-INVALID-INPUT)
    (asserts! (> requested-amount u0) ERR-INVALID-INPUT)
    (let ((program-data (unwrap-panic program)))
      (asserts! (get is-active program-data) ERR-PROGRAM-NOT-FOUND)
      (asserts! (and
        (>= annual-income (get min-income-threshold program-data))
        (<= annual-income (get max-income-threshold program-data))
      ) ERR-INELIGIBLE)
      (map-set patient-applications
        { patient-id: patient-id, program-id: program-id }
        {
          application-date: block-height,
          annual-income: annual-income,
          household-size: household-size,
          medical-expenses: medical-expenses,
          requested-amount: requested-amount,
          status: "pending",
          approval-date: none,
          approved-amount: none,
          expiration-date: none
        }
      )
      (var-set total-applications (+ (var-get total-applications) u1))
      (ok true)
    )
  )
)

;; Create payment plan
(define-public (create-payment-plan
  (provider-id principal)
  (total-amount uint)
  (monthly-payment uint)
  (interest-rate uint)
  (term-months uint))
  (let (
    (patient-id tx-sender)
    (plan-id (+ (var-get plan-counter) u1))
  )
    (asserts! (> total-amount u0) ERR-INVALID-INPUT)
    (asserts! (> monthly-payment u0) ERR-INVALID-INPUT)
    (asserts! (<= interest-rate u50) ERR-INVALID-INPUT) ;; Max 50% annual interest
    (asserts! (and (> term-months u0) (<= term-months u120)) ERR-INVALID-INPUT) ;; Max 10 years
    (map-set payment-plans
      { patient-id: patient-id, plan-id: plan-id }
      {
        provider-id: provider-id,
        total-amount: total-amount,
        monthly-payment: monthly-payment,
        interest-rate: interest-rate,
        term-months: term-months,
        remaining-balance: total-amount,
        next-payment-date: (+ block-height u30), ;; 30 blocks ~ 1 month
        status: "active",
        created-date: block-height
      }
    )
    (var-set plan-counter plan-id)
    (ok plan-id)
  )
)

;; Verify charity care eligibility
(define-public (verify-charity-care-eligibility
  (patient-id principal)
  (provider-id principal)
  (income-level uint)
  (household-size uint))
  (let (
    (eligibility-percentage (calculate-charity-care-percentage income-level household-size))
    (approved-amount (calculate-charity-care-amount income-level eligibility-percentage))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> income-level u0) ERR-INVALID-INPUT)
    (asserts! (> household-size u0) ERR-INVALID-INPUT)
    (map-set charity-care-eligibility
      { patient-id: patient-id, provider-id: provider-id }
      {
        income-level: income-level,
        household-size: household-size,
        eligibility-percentage: eligibility-percentage,
        approved-amount: approved-amount,
        valid-until: (+ block-height u365), ;; Valid for ~1 year
        last-verified: block-height
      }
    )
    (ok {
      eligibility-percentage: eligibility-percentage,
      approved-amount: approved-amount
    })
  )
)

;; Register government program
(define-public (register-government-program
  (program-code (string-ascii 20))
  (program-name (string-ascii 100))
  (administering-agency (string-ascii 100))
  (eligibility-criteria (string-ascii 300))
  (benefit-amount uint)
  (application-process (string-ascii 200))
  (is-federal bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> (len program-code) u0) ERR-INVALID-INPUT)
    (asserts! (> (len program-name) u0) ERR-INVALID-INPUT)
    (map-set government-programs
      { program-code: program-code }
      {
        program-name: program-name,
        administering-agency: administering-agency,
        eligibility-criteria: eligibility-criteria,
        benefit-amount: benefit-amount,
        application-process: application-process,
        is-federal: is-federal,
        is-active: true
      }
    )
    (ok program-code)
  )
)

;; Process assistance application
(define-public (process-assistance-application
  (patient-id principal)
  (program-id (string-ascii 50))
  (approved bool)
  (approved-amount (optional uint)))
  (let ((application (map-get? patient-applications { patient-id: patient-id, program-id: program-id })))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some application) ERR-APPLICATION-NOT-FOUND)
    (asserts! (is-eq (get status (unwrap-panic application)) "pending") ERR-INVALID-INPUT)
    (map-set patient-applications
      { patient-id: patient-id, program-id: program-id }
      (merge (unwrap-panic application) {
        status: (if approved "approved" "denied"),
        approval-date: (some block-height),
        approved-amount: approved-amount,
        expiration-date: (if approved (some (+ block-height u365)) none)
      })
    )
    (ok approved)
  )
)

;; Make payment plan payment
(define-public (make-payment-plan-payment (plan-id uint) (payment-amount uint))
  (let (
    (patient-id tx-sender)
    (plan (map-get? payment-plans { patient-id: patient-id, plan-id: plan-id }))
  )
    (asserts! (is-some plan) ERR-APPLICATION-NOT-FOUND)
    (asserts! (> payment-amount u0) ERR-INVALID-INPUT)
    (let ((plan-data (unwrap-panic plan)))
      (asserts! (is-eq (get status plan-data) "active") ERR-INVALID-INPUT)
      (asserts! (<= payment-amount (get remaining-balance plan-data)) ERR-INVALID-INPUT)
      (let ((new-balance (- (get remaining-balance plan-data) payment-amount)))
        (map-set payment-plans
          { patient-id: patient-id, plan-id: plan-id }
          (merge plan-data {
            remaining-balance: new-balance,
            next-payment-date: (+ block-height u30),
            status: (if (is-eq new-balance u0) "completed" "active")
          })
        )
        (ok new-balance)
      )
    )
  )
)

;; Read-only functions

;; Get assistance program
(define-read-only (get-assistance-program (program-id (string-ascii 50)))
  (map-get? assistance-programs { program-id: program-id })
)

;; Get patient application
(define-read-only (get-patient-application (patient-id principal) (program-id (string-ascii 50)))
  (map-get? patient-applications { patient-id: patient-id, program-id: program-id })
)

;; Get payment plan
(define-read-only (get-payment-plan (patient-id principal) (plan-id uint))
  (map-get? payment-plans { patient-id: patient-id, plan-id: plan-id })
)

;; Get charity care eligibility
(define-read-only (get-charity-care-eligibility (patient-id principal) (provider-id principal))
  (map-get? charity-care-eligibility { patient-id: patient-id, provider-id: provider-id })
)

;; Get government program
(define-read-only (get-government-program (program-code (string-ascii 20)))
  (map-get? government-programs { program-code: program-code })
)

;; Find eligible programs for patient
(define-read-only (find-eligible-programs (annual-income uint) (household-size uint))
  (let (
    (income-threshold-low (* annual-income u80))  ;; 80% of income
    (income-threshold-high (* annual-income u120)) ;; 120% of income
  )
    {
      income-range: { low: income-threshold-low, high: income-threshold-high },
      household-size: household-size,
      search-completed: true
    }
  )
)

;; Calculate assistance eligibility
(define-read-only (calculate-assistance-eligibility
  (annual-income uint)
  (household-size uint)
  (medical-expenses uint))
  (let (
    (federal-poverty-level (calculate-federal-poverty-level household-size))
    (income-percentage (/ (* annual-income u100) federal-poverty-level))
    (medical-burden (/ (* medical-expenses u100) annual-income))
  )
    {
      poverty-level-percentage: income-percentage,
      medical-expense-burden: medical-burden,
      likely-eligible: (or
        (<= income-percentage u250) ;; 250% of FPL
        (>= medical-burden u10)     ;; 10% medical burden
      )
    }
  )
)

;; Get total program statistics
(define-read-only (get-program-statistics)
  {
    total-programs: (var-get total-programs),
    total-applications: (var-get total-applications),
    total-payment-plans: (var-get plan-counter)
  }
)

;; Private functions

;; Calculate charity care percentage based on income and household size
(define-private (calculate-charity-care-percentage (income-level uint) (household-size uint))
  (let ((poverty-level (calculate-federal-poverty-level household-size)))
    (if (<= income-level poverty-level)
      u100 ;; 100% charity care
      (if (<= income-level (* poverty-level u2))
        u75  ;; 75% charity care
        (if (<= income-level (* poverty-level u3))
          u50 ;; 50% charity care
          u25 ;; 25% charity care
        )
      )
    )
  )
)

;; Calculate charity care amount
(define-private (calculate-charity-care-amount (income-level uint) (eligibility-percentage uint))
  (let ((base-amount u50000)) ;; $500 base amount
    (/ (* base-amount eligibility-percentage) u100)
  )
)

;; Calculate federal poverty level (simplified)
(define-private (calculate-federal-poverty-level (household-size uint))
  (+ u1400000 ;; Base $14,000 for individual
     (* (- household-size u1) u490000) ;; Add $4,900 per additional person
  )
)

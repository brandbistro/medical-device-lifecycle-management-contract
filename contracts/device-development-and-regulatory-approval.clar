;; Device Development and Regulatory Approval Smart Contract
;; Medical Device Lifecycle Management System

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))

;; Device categories
(define-constant CATEGORY_CLASS_I u1)
(define-constant CATEGORY_CLASS_II u2)
(define-constant CATEGORY_CLASS_III u3)
(define-constant CATEGORY_IMPLANTABLE u4)
(define-constant CATEGORY_DIAGNOSTIC u5)

;; Development phases
(define-constant PHASE_CONCEPT u1)
(define-constant PHASE_DESIGN u2)
(define-constant PHASE_PROTOTYPE u3)
(define-constant PHASE_TESTING u4)
(define-constant PHASE_REGULATORY u5)
(define-constant PHASE_APPROVED u6)

;; Data Variables
(define-data-var next-device-id uint u1)
(define-data-var next-approval-id uint u1)
(define-data-var total-devices uint u0)
(define-data-var approved-devices uint u0)
(define-data-var total-manufacturers uint u0)

;; Data Maps
(define-map medical-devices
  uint ;; device-id
  {
    device-name: (string-ascii 200),
    manufacturer: principal,
    device-category: uint,
    device-class: uint,
    description: (string-ascii 1000),
    intended-use: (string-ascii 500),
    target-population: (string-ascii 300),
    development-phase: uint,
    registration-date: uint,
    estimated-completion: uint,
    development-cost: uint,
    regulatory-pathway: (string-ascii 200),
    clinical-trial-required: bool,
    quality-standards: (list 10 (string-ascii 50)),
    project-manager: principal
  }
)

(define-map regulatory-approvals
  uint ;; approval-id
  {
    device-id: uint,
    regulatory-body: (string-ascii 100),
    approval-type: (string-ascii 100),
    application-date: uint,
    approval-date: (optional uint),
    approval-status: uint,
    approval-number: (optional (string-ascii 100)),
    conditions: (string-ascii 1000),
    valid-until: (optional uint),
    reviewer: (optional principal),
    review-notes: (string-ascii 2000),
    appeal-deadline: (optional uint)
  }
)

(define-map clinical-trials
  uint ;; trial-id
  {
    device-id: uint,
    trial-name: (string-ascii 200),
    principal-investigator: principal,
    start-date: uint,
    end-date: (optional uint),
    trial-phase: uint,
    participant-count: uint,
    primary-endpoint: (string-ascii 500),
    secondary-endpoints: (string-ascii 1000),
    inclusion-criteria: (string-ascii 1000),
    exclusion-criteria: (string-ascii 1000),
    trial-status: uint,
    interim-results: (string-ascii 2000),
    final-results: (optional (string-ascii 2000))
  }
)

(define-map quality-assessments
  uint ;; assessment-id
  {
    device-id: uint,
    assessor: principal,
    assessment-date: uint,
    iso-compliance: bool,
    fda-compliance: bool,
    ce-marking: bool,
    quality-score: uint,
    defects-identified: uint,
    corrective-actions: (string-ascii 1000),
    assessment-notes: (string-ascii 1000),
    next-assessment-date: uint,
    certification-status: uint
  }
)

(define-map manufacturers
  principal
  {
    company-name: (string-ascii 200),
    registration-number: (string-ascii 100),
    contact-person: (string-ascii 100),
    address: (string-ascii 300),
    phone: (string-ascii 50),
    email: (string-ascii 100),
    registration-date: uint,
    certification-level: uint,
    active-devices: uint,
    compliance-rating: uint,
    quality-management-system: bool
  }
)

(define-map development-milestones
  { device-id: uint, milestone-id: uint }
  {
    milestone-name: (string-ascii 200),
    target-date: uint,
    completion-date: (optional uint),
    responsible-team: principal,
    deliverables: (string-ascii 500),
    budget-allocated: uint,
    actual-cost: uint,
    completion-status: bool,
    quality-gate-passed: bool
  }
)

;; Private Functions
(define-private (is-authorized-manufacturer (user principal))
  (is-some (map-get? manufacturers user))
)

(define-private (validate-device-category (category uint))
  (and (>= category CATEGORY_CLASS_I) (<= category CATEGORY_DIAGNOSTIC))
)

(define-private (validate-development-phase (phase uint))
  (and (>= phase PHASE_CONCEPT) (<= phase PHASE_APPROVED))
)

(define-private (calculate-development-progress (device-id uint))
  ;; Simplified calculation based on completed milestones
  u75 ;; Mock 75% progress
)

;; Public Functions
(define-public (register-manufacturer
  (company-name (string-ascii 200))
  (registration-number (string-ascii 100))
  (contact-person (string-ascii 100))
  (address (string-ascii 300))
  (phone (string-ascii 50))
  (email (string-ascii 100))
)
  (begin
    (asserts! (> (len company-name) u0) ERR_INVALID_INPUT)
    (asserts! (> (len registration-number) u0) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? manufacturers tx-sender)) ERR_ALREADY_EXISTS)
    
    (map-set manufacturers
      tx-sender
      {
        company-name: company-name,
        registration-number: registration-number,
        contact-person: contact-person,
        address: address,
        phone: phone,
        email: email,
        registration-date: block-height,
        certification-level: u1,
        active-devices: u0,
        compliance-rating: u0,
        quality-management-system: false
      }
    )
    
    (var-set total-manufacturers (+ (var-get total-manufacturers) u1))
    (ok true)
  )
)

(define-public (register-medical-device
  (device-name (string-ascii 200))
  (device-category uint)
  (device-class uint)
  (description (string-ascii 1000))
  (intended-use (string-ascii 500))
  (target-population (string-ascii 300))
  (estimated-completion uint)
  (development-cost uint)
  (regulatory-pathway (string-ascii 200))
  (clinical-trial-required bool)
  (quality-standards (list 10 (string-ascii 50)))
)
  (let (
    (device-id (var-get next-device-id))
  )
    (asserts! (is-authorized-manufacturer tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (> (len device-name) u0) ERR_INVALID_INPUT)
    (asserts! (validate-device-category device-category) ERR_INVALID_INPUT)
    (asserts! (and (>= device-class u1) (<= device-class u3)) ERR_INVALID_INPUT)
    (asserts! (> estimated-completion block-height) ERR_INVALID_INPUT)
    
    (map-set medical-devices
      device-id
      {
        device-name: device-name,
        manufacturer: tx-sender,
        device-category: device-category,
        device-class: device-class,
        description: description,
        intended-use: intended-use,
        target-population: target-population,
        development-phase: PHASE_CONCEPT,
        registration-date: block-height,
        estimated-completion: estimated-completion,
        development-cost: development-cost,
        regulatory-pathway: regulatory-pathway,
        clinical-trial-required: clinical-trial-required,
        quality-standards: quality-standards,
        project-manager: tx-sender
      }
    )
    
    (var-set next-device-id (+ device-id u1))
    (var-set total-devices (+ (var-get total-devices) u1))
    
    (ok device-id)
  )
)

(define-public (update-development-phase
  (device-id uint)
  (new-phase uint)
  (progress-notes (string-ascii 500))
)
  (let (
    (device (unwrap! (map-get? medical-devices device-id) ERR_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get manufacturer device)) ERR_NOT_AUTHORIZED)
    (asserts! (validate-development-phase new-phase) ERR_INVALID_INPUT)
    (asserts! (> new-phase (get development-phase device)) ERR_INVALID_INPUT)
    
    (map-set medical-devices
      device-id
      (merge device { development-phase: new-phase })
    )
    
    (if (is-eq new-phase PHASE_APPROVED)
      (var-set approved-devices (+ (var-get approved-devices) u1))
      true
    )
    
    (ok true)
  )
)

(define-public (submit-regulatory-approval
  (device-id uint)
  (regulatory-body (string-ascii 100))
  (approval-type (string-ascii 100))
  (conditions (string-ascii 1000))
)
  (let (
    (approval-id (var-get next-approval-id))
    (device (unwrap! (map-get? medical-devices device-id) ERR_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get manufacturer device)) ERR_NOT_AUTHORIZED)
    (asserts! (>= (get development-phase device) PHASE_TESTING) ERR_INVALID_INPUT)
    (asserts! (> (len regulatory-body) u0) ERR_INVALID_INPUT)
    
    (map-set regulatory-approvals
      approval-id
      {
        device-id: device-id,
        regulatory-body: regulatory-body,
        approval-type: approval-type,
        application-date: block-height,
        approval-date: none,
        approval-status: u1, ;; Pending
        approval-number: none,
        conditions: conditions,
        valid-until: none,
        reviewer: none,
        review-notes: "",
        appeal-deadline: none
      }
    )
    
    (var-set next-approval-id (+ approval-id u1))
    (ok approval-id)
  )
)

;; Read-only functions
(define-read-only (get-device-details (device-id uint))
  (map-get? medical-devices device-id)
)

(define-read-only (get-manufacturer-info (manufacturer principal))
  (map-get? manufacturers manufacturer)
)

(define-read-only (get-approval-status (approval-id uint))
  (map-get? regulatory-approvals approval-id)
)

(define-read-only (get-system-statistics)
  {
    total-devices: (var-get total-devices),
    approved-devices: (var-get approved-devices),
    total-manufacturers: (var-get total-manufacturers),
    approval-rate: (if (> (var-get total-devices) u0)
                     (/ (* (var-get approved-devices) u100) (var-get total-devices))
                     u0)
  }
)

(define-read-only (is-contract-owner (user principal))
  (is-eq user CONTRACT_OWNER)
)


;; title: device-development-and-regulatory-approval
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


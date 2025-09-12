;; Post-Market Surveillance and Safety Monitoring Smart Contract
;; Medical Device Lifecycle Management System

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_INVALID_INPUT (err u400))
(define-constant ERR_NOT_FOUND (err u404))
(define-constant ERR_ALREADY_EXISTS (err u409))

;; Incident severity levels
(define-constant SEVERITY_LOW u1)
(define-constant SEVERITY_MODERATE u2)
(define-constant SEVERITY_HIGH u3)
(define-constant SEVERITY_CRITICAL u4)

;; Monitoring status
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_INVESTIGATION u2)
(define-constant STATUS_RESOLVED u3)
(define-constant STATUS_ESCALATED u4)

;; Report types
(define-constant REPORT_ADVERSE_EVENT u1)
(define-constant REPORT_MALFUNCTION u2)
(define-constant REPORT_USER_ERROR u3)
(define-constant REPORT_QUALITY_ISSUE u4)

;; Data Variables
(define-data-var next-incident-id uint u1)
(define-data-var next-surveillance-id uint u1)
(define-data-var total-incidents uint u0)
(define-data-var resolved-incidents uint u0)
(define-data-var active-surveillance uint u0)

;; Data Maps
(define-map safety-incidents
  uint ;; incident-id
  {
    device-id: uint,
    reporter: principal,
    report-type: uint,
    incident-date: uint,
    report-date: uint,
    severity-level: uint,
    patient-impact: bool,
    description: (string-ascii 2000),
    device-serial-number: (string-ascii 100),
    facility-name: (string-ascii 200),
    facility-location: (string-ascii 300),
    corrective-action-taken: (string-ascii 1000),
    investigation-status: uint,
    investigator: (optional principal),
    root-cause-analysis: (string-ascii 2000),
    preventive-measures: (string-ascii 1000)
  }
)

(define-map surveillance-programs
  uint ;; surveillance-id
  {
    device-id: uint,
    program-name: (string-ascii 200),
    coordinator: principal,
    start-date: uint,
    end-date: (optional uint),
    monitoring-frequency: uint,
    data-collection-methods: (string-ascii 500),
    target-metrics: (string-ascii 1000),
    participant-facilities: (list 20 principal),
    current-status: uint,
    data-points-collected: uint,
    compliance-rate: uint,
    interim-findings: (string-ascii 2000)
  }
)

(define-map performance-metrics
  { device-id: uint, metric-type: (string-ascii 50) }
  {
    measurement-value: uint,
    measurement-date: uint,
    reporting-facility: principal,
    measurement-context: (string-ascii 500),
    baseline-comparison: uint,
    trend-analysis: (string-ascii 300),
    alert-threshold-exceeded: bool,
    action-required: bool
  }
)

(define-map recall-notifications
  uint ;; recall-id
  {
    device-id: uint,
    recall-type: uint,
    recall-date: uint,
    reason-for-recall: (string-ascii 1000),
    affected-lot-numbers: (list 50 (string-ascii 50)),
    distribution-channels: (string-ascii 500),
    notification-method: (string-ascii 200),
    expected-completion-date: uint,
    recall-coordinator: principal,
    regulatory-notification: bool,
    customer-notification: bool,
    media-notification: bool,
    recall-effectiveness: uint
  }
)

(define-map authorized-reporters
  principal
  {
    organization-name: (string-ascii 200),
    reporter-type: uint, ;; 1=healthcare provider, 2=manufacturer, 3=patient
    contact-information: (string-ascii 300),
    authorization-date: uint,
    reports-submitted: uint,
    report-quality-score: uint,
    active-status: bool
  }
)

(define-map corrective-actions
  uint ;; action-id
  {
    incident-id: uint,
    action-type: uint,
    action-description: (string-ascii 1000),
    responsible-party: principal,
    implementation-date: uint,
    completion-date: (optional uint),
    effectiveness-assessment: (string-ascii 500),
    follow-up-required: bool,
    regulatory-reporting: bool,
    cost-estimate: uint,
    approval-status: uint
  }
)

;; Private Functions
(define-private (is-authorized-reporter (user principal))
  (match (map-get? authorized-reporters user)
    reporter (get active-status reporter)
    false
  )
)

(define-private (validate-severity-level (level uint))
  (and (>= level SEVERITY_LOW) (<= level SEVERITY_CRITICAL))
)

(define-private (validate-report-type (report-type uint))
  (and (>= report-type REPORT_ADVERSE_EVENT) (<= report-type REPORT_QUALITY_ISSUE))
)

(define-private (calculate-risk-score (severity uint) (frequency uint) (patient-impact bool))
  (let (
    (base-score (* severity frequency))
    (impact-multiplier (if patient-impact u2 u1))
  )
    (* base-score impact-multiplier)
  )
)

;; Public Functions
(define-public (register-authorized-reporter
  (organization-name (string-ascii 200))
  (reporter-type uint)
  (contact-information (string-ascii 300))
)
  (begin
    (asserts! (> (len organization-name) u0) ERR_INVALID_INPUT)
    (asserts! (and (>= reporter-type u1) (<= reporter-type u3)) ERR_INVALID_INPUT)
    (asserts! (is-none (map-get? authorized-reporters tx-sender)) ERR_ALREADY_EXISTS)
    
    (map-set authorized-reporters
      tx-sender
      {
        organization-name: organization-name,
        reporter-type: reporter-type,
        contact-information: contact-information,
        authorization-date: block-height,
        reports-submitted: u0,
        report-quality-score: u0,
        active-status: true
      }
    )
    
    (ok true)
  )
)

(define-public (report-safety-incident
  (device-id uint)
  (report-type uint)
  (incident-date uint)
  (severity-level uint)
  (patient-impact bool)
  (description (string-ascii 2000))
  (device-serial-number (string-ascii 100))
  (facility-name (string-ascii 200))
  (facility-location (string-ascii 300))
  (corrective-action-taken (string-ascii 1000))
)
  (let (
    (incident-id (var-get next-incident-id))
  )
    (asserts! (is-authorized-reporter tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (validate-report-type report-type) ERR_INVALID_INPUT)
    (asserts! (validate-severity-level severity-level) ERR_INVALID_INPUT)
    (asserts! (<= incident-date block-height) ERR_INVALID_INPUT)
    (asserts! (> (len description) u0) ERR_INVALID_INPUT)
    
    (map-set safety-incidents
      incident-id
      {
        device-id: device-id,
        reporter: tx-sender,
        report-type: report-type,
        incident-date: incident-date,
        report-date: block-height,
        severity-level: severity-level,
        patient-impact: patient-impact,
        description: description,
        device-serial-number: device-serial-number,
        facility-name: facility-name,
        facility-location: facility-location,
        corrective-action-taken: corrective-action-taken,
        investigation-status: STATUS_ACTIVE,
        investigator: none,
        root-cause-analysis: "",
        preventive-measures: ""
      }
    )
    
    (var-set next-incident-id (+ incident-id u1))
    (var-set total-incidents (+ (var-get total-incidents) u1))
    
    (ok incident-id)
  )
)

(define-public (create-surveillance-program
  (device-id uint)
  (program-name (string-ascii 200))
  (monitoring-frequency uint)
  (data-collection-methods (string-ascii 500))
  (target-metrics (string-ascii 1000))
  (participant-facilities (list 20 principal))
)
  (let (
    (surveillance-id (var-get next-surveillance-id))
  )
    (asserts! (> (len program-name) u0) ERR_INVALID_INPUT)
    (asserts! (> monitoring-frequency u0) ERR_INVALID_INPUT)
    (asserts! (> (len data-collection-methods) u0) ERR_INVALID_INPUT)
    
    (map-set surveillance-programs
      surveillance-id
      {
        device-id: device-id,
        program-name: program-name,
        coordinator: tx-sender,
        start-date: block-height,
        end-date: none,
        monitoring-frequency: monitoring-frequency,
        data-collection-methods: data-collection-methods,
        target-metrics: target-metrics,
        participant-facilities: participant-facilities,
        current-status: STATUS_ACTIVE,
        data-points-collected: u0,
        compliance-rate: u0,
        interim-findings: ""
      }
    )
    
    (var-set next-surveillance-id (+ surveillance-id u1))
    (var-set active-surveillance (+ (var-get active-surveillance) u1))
    
    (ok surveillance-id)
  )
)

(define-public (update-incident-investigation
  (incident-id uint)
  (investigation-status uint)
  (root-cause-analysis (string-ascii 2000))
  (preventive-measures (string-ascii 1000))
)
  (let (
    (incident (unwrap! (map-get? safety-incidents incident-id) ERR_NOT_FOUND))
  )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER)
                  (is-eq tx-sender (get reporter incident))) ERR_NOT_AUTHORIZED)
    (asserts! (and (>= investigation-status STATUS_ACTIVE) 
                   (<= investigation-status STATUS_ESCALATED)) ERR_INVALID_INPUT)
    
    (map-set safety-incidents
      incident-id
      (merge incident {
        investigation-status: investigation-status,
        investigator: (some tx-sender),
        root-cause-analysis: root-cause-analysis,
        preventive-measures: preventive-measures
      })
    )
    
    (if (is-eq investigation-status STATUS_RESOLVED)
      (var-set resolved-incidents (+ (var-get resolved-incidents) u1))
      true
    )
    
    (ok true)
  )
)

(define-public (record-performance-metric
  (device-id uint)
  (metric-type (string-ascii 50))
  (measurement-value uint)
  (measurement-context (string-ascii 500))
  (baseline-comparison uint)
)
  (begin
    (asserts! (is-authorized-reporter tx-sender) ERR_NOT_AUTHORIZED)
    (asserts! (> (len metric-type) u0) ERR_INVALID_INPUT)
    
    (map-set performance-metrics
      { device-id: device-id, metric-type: metric-type }
      {
        measurement-value: measurement-value,
        measurement-date: block-height,
        reporting-facility: tx-sender,
        measurement-context: measurement-context,
        baseline-comparison: baseline-comparison,
        trend-analysis: "",
        alert-threshold-exceeded: (> measurement-value u90),
        action-required: (> measurement-value u95)
      }
    )
    
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-incident-details (incident-id uint))
  (map-get? safety-incidents incident-id)
)

(define-read-only (get-surveillance-program (surveillance-id uint))
  (map-get? surveillance-programs surveillance-id)
)

(define-read-only (get-performance-metric (device-id uint) (metric-type (string-ascii 50)))
  (map-get? performance-metrics { device-id: device-id, metric-type: metric-type })
)

(define-read-only (get-system-statistics)
  {
    total-incidents: (var-get total-incidents),
    resolved-incidents: (var-get resolved-incidents),
    active-surveillance: (var-get active-surveillance),
    resolution-rate: (if (> (var-get total-incidents) u0)
                       (/ (* (var-get resolved-incidents) u100) (var-get total-incidents))
                       u0)
  }
)

(define-read-only (is-contract-owner (user principal))
  (is-eq user CONTRACT_OWNER)
)


;; title: post-market-surveillance-and-safety-monitoring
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


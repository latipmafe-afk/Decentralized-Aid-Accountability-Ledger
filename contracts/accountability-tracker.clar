(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ORGANIZATION-NOT-FOUND (err u101))
(define-constant ERR-PROJECT-NOT-FOUND (err u102))
(define-constant ERR-DONOR-NOT-FOUND (err u103))
(define-constant ERR-DISBURSEMENT-NOT-FOUND (err u104))
(define-constant ERR-INVALID-AMOUNT (err u105))
(define-constant ERR-PROJECT-INACTIVE (err u106))
(define-constant ERR-INSUFFICIENT-FUNDS (err u107))
(define-constant ERR-ALREADY-EXISTS (err u108))
(define-constant ERR-MILESTONE-NOT-FOUND (err u109))
(define-constant ERR-MILESTONE-COMPLETED (err u110))
(define-constant ERR-INVALID-STATUS (err u111))
(define-constant ERR-AUDIT-NOT-FOUND (err u112))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-DONATION-AMOUNT u1000)
(define-constant MAX-DONATION-AMOUNT u100000000)
(define-constant AUDIT-DURATION u5000)
(define-constant STATUS-PENDING u0)
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-COMPLETED u2)
(define-constant STATUS-SUSPENDED u3)
(define-constant AUDIT-PASSED u1)
(define-constant AUDIT-FAILED u2)
(define-constant AUDIT-PENDING u0)

(define-data-var organization-counter uint u0)
(define-data-var project-counter uint u0)
(define-data-var disbursement-counter uint u0)
(define-data-var audit-counter uint u0)
(define-data-var total-donations uint u0)
(define-data-var total-disbursements uint u0)
(define-data-var total-organizations uint u0)

(define-map organizations
  uint
  {
    name: (string-ascii 256),
    contact: principal,
    registration-number: (string-ascii 128),
    description: (string-ascii 512),
    verified: bool,
    created-at: uint,
    total-received: uint,
    projects-count: uint,
    reputation-score: uint
  }
)

(define-map projects
  uint
  {
    organization-id: uint,
    name: (string-ascii 256),
    description: (string-ascii 512),
    target-amount: uint,
    raised-amount: uint,
    disbursed-amount: uint,
    status: uint,
    created-at: uint,
    completion-deadline: uint,
    beneficiaries-count: uint,
    location: (string-ascii 128)
  }
)

(define-map donors
  principal
  {
    total-donated: uint,
    projects-supported: uint,
    first-donation: uint,
    verification-level: uint,
    reputation: uint
  }
)

(define-map disbursements
  uint
  {
    project-id: uint,
    amount: uint,
    recipient: principal,
    purpose: (string-ascii 256),
    disbursed-at: uint,
    milestone-id: uint,
    approved-by: principal,
    receipt-hash: (string-ascii 64),
    status: uint
  }
)

(define-map project-milestones
  {project-id: uint, milestone-id: uint}
  {
    description: (string-ascii 256),
    target-amount: uint,
    deadline: uint,
    completed: bool,
    completion-date: uint,
    evidence-hash: (string-ascii 64)
  }
)

(define-map project-donations
  {project-id: uint, donor: principal}
  {
    amount: uint,
    donated-at: uint,
    anonymous: bool
  }
)

(define-map audits
  uint
  {
    project-id: uint,
    auditor: principal,
    audit-type: (string-ascii 64),
    findings: (string-ascii 512),
    recommendation: (string-ascii 256),
    status: uint,
    conducted-at: uint,
    next-audit-due: uint
  }
)

(define-map project-auditors
  uint
  (list 10 principal)
)

(define-map organization-projects
  uint
  (list 50 uint)
)

(define-map donor-projects
  principal
  (list 100 uint)
)

(define-read-only (get-organization (org-id uint))
  (map-get? organizations org-id)
)

(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

(define-read-only (get-donor-info (donor principal))
  (map-get? donors donor)
)

(define-read-only (get-disbursement (disbursement-id uint))
  (map-get? disbursements disbursement-id)
)

(define-read-only (get-project-milestone (project-id uint) (milestone-id uint))
  (map-get? project-milestones {project-id: project-id, milestone-id: milestone-id})
)

(define-read-only (get-project-donation (project-id uint) (donor principal))
  (map-get? project-donations {project-id: project-id, donor: donor})
)

(define-read-only (get-audit (audit-id uint))
  (map-get? audits audit-id)
)

(define-read-only (get-platform-stats)
  {
    total-organizations: (var-get total-organizations),
    total-donations: (var-get total-donations),
    total-disbursements: (var-get total-disbursements),
    active-projects: (len (get-active-projects)),
    current-block: stacks-block-height
  }
)

(define-read-only (calculate-project-efficiency (project-id uint))
  (match (get-project project-id)
    project-data
    (if (> (get raised-amount project-data) u0)
      (/ (* (get disbursed-amount project-data) u100) (get raised-amount project-data))
      u0
    )
    u0
  )
)

(define-read-only (get-organization-reputation (org-id uint))
  (match (get-organization org-id)
    org-data (get reputation-score org-data)
    u0
  )
)

(define-private (add-project-to-organization (org-id uint) (project-id uint))
  (let (
    (current-projects (default-to (list) (map-get? organization-projects org-id)))
  )
    (map-set organization-projects org-id
      (unwrap-panic (as-max-len? (append current-projects project-id) u50))
    )
  )
)

(define-private (add-project-to-donor (donor principal) (project-id uint))
  (let (
    (current-projects (default-to (list) (map-get? donor-projects donor)))
  )
    (map-set donor-projects donor
      (unwrap-panic (as-max-len? (append current-projects project-id) u100))
    )
  )
)

(define-private (update-organization-stats (org-id uint) (amount uint))
  (match (get-organization org-id)
    org-data
    (map-set organizations org-id
      (merge org-data {
        total-received: (+ (get total-received org-data) amount)
      })
    )
    false
  )
)

(define-private (update-donor-stats (donor principal) (amount uint) (project-id uint))
  (let (
    (current-donor (default-to {total-donated: u0, projects-supported: u0, first-donation: stacks-block-height, verification-level: u0, reputation: u50} (get-donor-info donor)))
  )
    (map-set donors donor
      (merge current-donor {
        total-donated: (+ (get total-donated current-donor) amount),
        projects-supported: (+ (get projects-supported current-donor) u1)
      })
    )
    (add-project-to-donor donor project-id)
  )
)

(define-public (register-organization
  (name (string-ascii 256))
  (registration-number (string-ascii 128))
  (description (string-ascii 512)))
  (let (
    (org-id (+ (var-get organization-counter) u1))
  )
    (map-set organizations org-id
      {
        name: name,
        contact: tx-sender,
        registration-number: registration-number,
        description: description,
        verified: false,
        created-at: stacks-block-height,
        total-received: u0,
        projects-count: u0,
        reputation-score: u50
      }
    )
    (var-set organization-counter org-id)
    (var-set total-organizations (+ (var-get total-organizations) u1))
    (ok org-id)
  )
)

(define-public (verify-organization (org-id uint))
  (let (
    (org-data (unwrap! (get-organization org-id) ERR-ORGANIZATION-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set organizations org-id
      (merge org-data {verified: true})
    )
    (ok true)
  )
)

(define-public (create-project
  (org-id uint)
  (name (string-ascii 256))
  (description (string-ascii 512))
  (target-amount uint)
  (completion-deadline uint)
  (beneficiaries-count uint)
  (location (string-ascii 128)))
  (let (
    (project-id (+ (var-get project-counter) u1))
    (org-data (unwrap! (get-organization org-id) ERR-ORGANIZATION-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get contact org-data)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= target-amount MIN-DONATION-AMOUNT) (<= target-amount MAX-DONATION-AMOUNT)) ERR-INVALID-AMOUNT)
    (asserts! (> completion-deadline stacks-block-height) ERR-INVALID-STATUS)
    
    (map-set projects project-id
      {
        organization-id: org-id,
        name: name,
        description: description,
        target-amount: target-amount,
        raised-amount: u0,
        disbursed-amount: u0,
        status: STATUS-ACTIVE,
        created-at: stacks-block-height,
        completion-deadline: completion-deadline,
        beneficiaries-count: beneficiaries-count,
        location: location
      }
    )
    
    (map-set organizations org-id
      (merge org-data {projects-count: (+ (get projects-count org-data) u1)})
    )
    
    (add-project-to-organization org-id project-id)
    (var-set project-counter project-id)
    (ok project-id)
  )
)

(define-public (donate-to-project (project-id uint) (amount uint) (anonymous bool))
  (let (
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (is-eq (get status project-data) STATUS-ACTIVE) ERR-PROJECT-INACTIVE)
    (asserts! (and (>= amount MIN-DONATION-AMOUNT) (<= amount MAX-DONATION-AMOUNT)) ERR-INVALID-AMOUNT)
    
    (map-set project-donations {project-id: project-id, donor: tx-sender}
      {
        amount: amount,
        donated-at: stacks-block-height,
        anonymous: anonymous
      }
    )
    
    (map-set projects project-id
      (merge project-data {
        raised-amount: (+ (get raised-amount project-data) amount)
      })
    )
    
    (update-organization-stats (get organization-id project-data) amount)
    (update-donor-stats tx-sender amount project-id)
    (var-set total-donations (+ (var-get total-donations) amount))
    
    (ok true)
  )
)

(define-public (create-milestone
  (project-id uint)
  (milestone-id uint)
  (description (string-ascii 256))
  (target-amount uint)
  (deadline uint))
  (let (
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get contact (unwrap-panic (get-organization (get organization-id project-data))))) ERR-NOT-AUTHORIZED)
    (asserts! (> deadline stacks-block-height) ERR-INVALID-STATUS)
    
    (map-set project-milestones {project-id: project-id, milestone-id: milestone-id}
      {
        description: description,
        target-amount: target-amount,
        deadline: deadline,
        completed: false,
        completion-date: u0,
        evidence-hash: ""
      }
    )
    
    (ok true)
  )
)

(define-public (complete-milestone
  (project-id uint)
  (milestone-id uint)
  (evidence-hash (string-ascii 64)))
  (let (
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
    (milestone-data (unwrap! (get-project-milestone project-id milestone-id) ERR-MILESTONE-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender (get contact (unwrap-panic (get-organization (get organization-id project-data))))) ERR-NOT-AUTHORIZED)
    (asserts! (not (get completed milestone-data)) ERR-MILESTONE-COMPLETED)
    
    (map-set project-milestones {project-id: project-id, milestone-id: milestone-id}
      (merge milestone-data {
        completed: true,
        completion-date: stacks-block-height,
        evidence-hash: evidence-hash
      })
    )
    
    (ok true)
  )
)

(define-public (disburse-funds
  (project-id uint)
  (amount uint)
  (recipient principal)
  (purpose (string-ascii 256))
  (milestone-id uint)
  (receipt-hash (string-ascii 64)))
  (let (
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
    (disbursement-id (+ (var-get disbursement-counter) u1))
  )
    (asserts! (is-eq tx-sender (get contact (unwrap-panic (get-organization (get organization-id project-data))))) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status project-data) STATUS-ACTIVE) ERR-PROJECT-INACTIVE)
    (asserts! (<= (+ (get disbursed-amount project-data) amount) (get raised-amount project-data)) ERR-INSUFFICIENT-FUNDS)
    
    (map-set disbursements disbursement-id
      {
        project-id: project-id,
        amount: amount,
        recipient: recipient,
        purpose: purpose,
        disbursed-at: stacks-block-height,
        milestone-id: milestone-id,
        approved-by: tx-sender,
        receipt-hash: receipt-hash,
        status: STATUS-COMPLETED
      }
    )
    
    (map-set projects project-id
      (merge project-data {
        disbursed-amount: (+ (get disbursed-amount project-data) amount)
      })
    )
    
    (var-set disbursement-counter disbursement-id)
    (var-set total-disbursements (+ (var-get total-disbursements) amount))
    
    (ok disbursement-id)
  )
)

(define-public (conduct-audit
  (project-id uint)
  (audit-type (string-ascii 64))
  (findings (string-ascii 512))
  (recommendation (string-ascii 256))
  (audit-status uint))
  (let (
    (audit-id (+ (var-get audit-counter) u1))
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    
    (map-set audits audit-id
      {
        project-id: project-id,
        auditor: tx-sender,
        audit-type: audit-type,
        findings: findings,
        recommendation: recommendation,
        status: audit-status,
        conducted-at: stacks-block-height,
        next-audit-due: (+ stacks-block-height AUDIT-DURATION)
      }
    )
    
    (var-set audit-counter audit-id)
    (ok audit-id)
  )
)

(define-public (suspend-project (project-id uint) (reason (string-ascii 256)))
  (let (
    (project-data (unwrap! (get-project project-id) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set projects project-id
      (merge project-data {status: STATUS-SUSPENDED})
    )
    (ok true)
  )
)

(define-read-only (get-active-projects)
  (filter is-project-active (list 
    u1 u2 u3 u4 u5 u6 u7 u8 u9 u10
    u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
    u21 u22 u23 u24 u25 u26 u27 u28 u29 u30
    u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
    u41 u42 u43 u44 u45 u46 u47 u48 u49 u50
  ))
)

(define-private (is-project-active (project-id uint))
  (match (get-project project-id)
    project-data (is-eq (get status project-data) STATUS-ACTIVE)
    false
  )
)

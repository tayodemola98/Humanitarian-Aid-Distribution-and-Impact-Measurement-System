;; Organization Coordination Contract
;; Manages multi-organization collaboration and resource sharing

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-ORGANIZATION-NOT-FOUND (err u501))
(define-constant ERR-PARTNERSHIP-NOT-FOUND (err u502))
(define-constant ERR-ORGANIZATION-ALREADY-EXISTS (err u503))
(define-constant ERR-INVALID-ROLE (err u504))
(define-constant ERR-PARTNERSHIP-ALREADY-EXISTS (err u505))

;; Data Variables
(define-data-var next-organization-id uint u1)
(define-data-var next-partnership-id uint u1)
(define-data-var next-resource-share-id uint u1)

;; Data Maps
(define-map organizations
  { organization-id: uint }
  {
    name: (string-ascii 200),
    organization-type: (string-ascii 100),
    contact-person: principal,
    location: (string-ascii 200),
    specialization: (string-ascii 300),
    capacity-level: uint,
    active: bool,
    registration-date: uint,
    verification-status: bool
  }
)

(define-map partnerships
  { partnership-id: uint }
  {
    primary-org-id: uint,
    partner-org-id: uint,
    partnership-type: (string-ascii 100),
    start-date: uint,
    end-date: uint,
    shared-resources: (string-ascii 500),
    coordination-level: uint,
    active: bool
  }
)

(define-map resource-sharing
  { resource-share-id: uint }
  {
    sharing-org-id: uint,
    receiving-org-id: uint,
    resource-type: (string-ascii 100),
    quantity: uint,
    sharing-date: uint,
    return-date: uint,
    terms: (string-ascii 500),
    status: (string-ascii 50)
  }
)

(define-map organization-roles
  { organization-id: uint, role-type: (string-ascii 100) }
  {
    assigned: bool,
    assignment-date: uint,
    permissions: (string-ascii 300)
  }
)

(define-map coordination-activities
  { activity-id: uint }
  {
    coordinating-org-id: uint,
    participating-orgs: (string-ascii 500),
    activity-type: (string-ascii 100),
    location: (string-ascii 200),
    start-date: uint,
    end-date: uint,
    description: (string-ascii 1000),
    status: (string-ascii 50)
  }
)

(define-data-var next-activity-id uint u1)

;; Organization Management Functions
(define-public (register-organization
  (name (string-ascii 200))
  (organization-type (string-ascii 100))
  (contact-person principal)
  (location (string-ascii 200))
  (specialization (string-ascii 300))
  (capacity-level uint))
  (let
    (
      (organization-id (var-get next-organization-id))
    )
    (asserts! (is-none (map-get? organizations { organization-id: organization-id })) ERR-ORGANIZATION-ALREADY-EXISTS)
    (map-set organizations
      { organization-id: organization-id }
      {
        name: name,
        organization-type: organization-type,
        contact-person: contact-person,
        location: location,
        specialization: specialization,
        capacity-level: capacity-level,
        active: true,
        registration-date: block-height,
        verification-status: false
      }
    )
    (var-set next-organization-id (+ organization-id u1))
    (ok organization-id)
  )
)

(define-public (verify-organization (organization-id uint))
  (let
    (
      (organization (unwrap! (map-get? organizations { organization-id: organization-id }) ERR-ORGANIZATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set organizations
      { organization-id: organization-id }
      (merge organization { verification-status: true })
    )
    (ok true)
  )
)

(define-public (assign-organization-role
  (organization-id uint)
  (role-type (string-ascii 100))
  (permissions (string-ascii 300)))
  (let
    (
      (organization (unwrap! (map-get? organizations { organization-id: organization-id }) ERR-ORGANIZATION-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set organization-roles
      { organization-id: organization-id, role-type: role-type }
      {
        assigned: true,
        assignment-date: block-height,
        permissions: permissions
      }
    )
    (ok true)
  )
)

;; Partnership Management Functions
(define-public (create-partnership
  (primary-org-id uint)
  (partner-org-id uint)
  (partnership-type (string-ascii 100))
  (end-date uint)
  (shared-resources (string-ascii 500))
  (coordination-level uint))
  (let
    (
      (partnership-id (var-get next-partnership-id))
      (primary-org (unwrap! (map-get? organizations { organization-id: primary-org-id }) ERR-ORGANIZATION-NOT-FOUND))
      (partner-org (unwrap! (map-get? organizations { organization-id: partner-org-id }) ERR-ORGANIZATION-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (get contact-person primary-org)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? partnerships { partnership-id: partnership-id })) ERR-PARTNERSHIP-ALREADY-EXISTS)
    (map-set partnerships
      { partnership-id: partnership-id }
      {
        primary-org-id: primary-org-id,
        partner-org-id: partner-org-id,
        partnership-type: partnership-type,
        start-date: block-height,
        end-date: end-date,
        shared-resources: shared-resources,
        coordination-level: coordination-level,
        active: true
      }
    )
    (var-set next-partnership-id (+ partnership-id u1))
    (ok partnership-id)
  )
)

;; Resource Sharing Functions
(define-public (share-resource
  (receiving-org-id uint)
  (resource-type (string-ascii 100))
  (quantity uint)
  (return-date uint)
  (terms (string-ascii 500)))
  (let
    (
      (resource-share-id (var-get next-resource-share-id))
      (sharing-org-id u1) ;; This would be determined by the calling organization
    )
    (map-set resource-sharing
      { resource-share-id: resource-share-id }
      {
        sharing-org-id: sharing-org-id,
        receiving-org-id: receiving-org-id,
        resource-type: resource-type,
        quantity: quantity,
        sharing-date: block-height,
        return-date: return-date,
        terms: terms,
        status: "active"
      }
    )
    (var-set next-resource-share-id (+ resource-share-id u1))
    (ok resource-share-id)
  )
)

(define-public (update-resource-sharing-status
  (resource-share-id uint)
  (new-status (string-ascii 50)))
  (let
    (
      (resource-share (unwrap! (map-get? resource-sharing { resource-share-id: resource-share-id }) ERR-NOT-AUTHORIZED))
    )
    (map-set resource-sharing
      { resource-share-id: resource-share-id }
      (merge resource-share { status: new-status })
    )
    (ok true)
  )
)

;; Coordination Activity Functions
(define-public (create-coordination-activity
  (participating-orgs (string-ascii 500))
  (activity-type (string-ascii 100))
  (location (string-ascii 200))
  (end-date uint)
  (description (string-ascii 1000)))
  (let
    (
      (activity-id (var-get next-activity-id))
      (coordinating-org-id u1) ;; This would be determined by the calling organization
    )
    (map-set coordination-activities
      { activity-id: activity-id }
      {
        coordinating-org-id: coordinating-org-id,
        participating-orgs: participating-orgs,
        activity-type: activity-type,
        location: location,
        start-date: block-height,
        end-date: end-date,
        description: description,
        status: "planned"
      }
    )
    (var-set next-activity-id (+ activity-id u1))
    (ok activity-id)
  )
)

(define-public (update-activity-status
  (activity-id uint)
  (new-status (string-ascii 50)))
  (let
    (
      (activity (unwrap! (map-get? coordination-activities { activity-id: activity-id }) ERR-NOT-AUTHORIZED))
    )
    (map-set coordination-activities
      { activity-id: activity-id }
      (merge activity { status: new-status })
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-organization (organization-id uint))
  (map-get? organizations { organization-id: organization-id })
)

(define-read-only (get-partnership (partnership-id uint))
  (map-get? partnerships { partnership-id: partnership-id })
)

(define-read-only (get-resource-sharing (resource-share-id uint))
  (map-get? resource-sharing { resource-share-id: resource-share-id })
)

(define-read-only (get-organization-role (organization-id uint) (role-type (string-ascii 100)))
  (map-get? organization-roles { organization-id: organization-id, role-type: role-type })
)

(define-read-only (get-coordination-activity (activity-id uint))
  (map-get? coordination-activities { activity-id: activity-id })
)

(define-read-only (get-next-organization-id)
  (var-get next-organization-id)
)

(define-read-only (get-next-partnership-id)
  (var-get next-partnership-id)
)

(define-read-only (get-next-resource-share-id)
  (var-get next-resource-share-id)
)

(define-read-only (get-next-activity-id)
  (var-get next-activity-id)
)

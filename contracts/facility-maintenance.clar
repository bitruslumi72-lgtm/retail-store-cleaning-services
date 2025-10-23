(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))

(define-map cleaning-schedules
  { location-id: uint, schedule-id: uint }
  {
    store-name: (string-ascii 100),
    frequency: (string-ascii 20),
    service-type: (string-ascii 50),
    assigned-staff: principal,
    next-service: uint
  }
)

(define-map quality-inspections
  { location-id: uint, inspection-id: uint }
  {
    inspector: principal,
    inspection-date: uint,
    score: uint,
    notes: (string-utf8 256),
    passed: bool
  }
)

(define-map supply-inventory
  { location-id: uint, item-id: uint }
  {
    item-name: (string-ascii 50),
    quantity: uint,
    reorder-level: uint,
    last-updated: uint
  }
)

(define-data-var schedule-nonce uint u0)
(define-data-var inspection-nonce uint u0)
(define-data-var item-nonce uint u0)

(define-read-only (get-schedule (location-id uint) (schedule-id uint))
  (map-get? cleaning-schedules { location-id: location-id, schedule-id: schedule-id })
)

(define-read-only (get-inspection (location-id uint) (inspection-id uint))
  (map-get? quality-inspections { location-id: location-id, inspection-id: inspection-id })
)

(define-read-only (get-supply-item (location-id uint) (item-id uint))
  (map-get? supply-inventory { location-id: location-id, item-id: item-id })
)

(define-public (create-schedule (location-id uint) (store-name (string-ascii 100)) (frequency (string-ascii 20)) (service-type (string-ascii 50)) (assigned-staff principal) (next-service uint))
  (let
    (
      (new-id (+ (var-get schedule-nonce) u1))
    )
    (map-set cleaning-schedules
      { location-id: location-id, schedule-id: new-id }
      {
        store-name: store-name,
        frequency: frequency,
        service-type: service-type,
        assigned-staff: assigned-staff,
        next-service: next-service
      }
    )
    (var-set schedule-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-next-service (location-id uint) (schedule-id uint) (next-service uint))
  (let
    (
      (schedule (unwrap! (map-get? cleaning-schedules { location-id: location-id, schedule-id: schedule-id }) err-not-found))
    )
    (map-set cleaning-schedules
      { location-id: location-id, schedule-id: schedule-id }
      (merge schedule { next-service: next-service })
    )
    (ok true)
  )
)

(define-public (record-inspection (location-id uint) (inspection-date uint) (score uint) (notes (string-utf8 256)) (passed bool))
  (let
    (
      (new-id (+ (var-get inspection-nonce) u1))
    )
    (map-set quality-inspections
      { location-id: location-id, inspection-id: new-id }
      {
        inspector: tx-sender,
        inspection-date: inspection-date,
        score: score,
        notes: notes,
        passed: passed
      }
    )
    (var-set inspection-nonce new-id)
    (ok new-id)
  )
)

(define-public (add-supply-item (location-id uint) (item-name (string-ascii 50)) (quantity uint) (reorder-level uint))
  (let
    (
      (new-id (+ (var-get item-nonce) u1))
    )
    (map-set supply-inventory
      { location-id: location-id, item-id: new-id }
      {
        item-name: item-name,
        quantity: quantity,
        reorder-level: reorder-level,
        last-updated: stacks-block-height
      }
    )
    (var-set item-nonce new-id)
    (ok new-id)
  )
)

(define-public (update-supply-quantity (location-id uint) (item-id uint) (new-quantity uint))
  (let
    (
      (item (unwrap! (map-get? supply-inventory { location-id: location-id, item-id: item-id }) err-not-found))
    )
    (map-set supply-inventory
      { location-id: location-id, item-id: item-id }
      (merge item { quantity: new-quantity, last-updated: stacks-block-height })
    )
    (ok true)
  )
)


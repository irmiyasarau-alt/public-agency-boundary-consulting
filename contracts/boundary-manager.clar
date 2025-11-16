
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u1))
(define-constant ERR-INVALID-BOUNDARY (err u2))
(define-constant ERR-BOUNDARY-EXISTS (err u3))
(define-constant ERR-INVALID-AREA (err u4))

(define-map boundaries
  { boundary-id: uint }
  {
    name: (string-ascii 100),
    jurisdiction-a: (string-ascii 50),
    jurisdiction-b: (string-ascii 50),
    length-meters: uint,
    status: (string-ascii 20),
    created-at: uint,
    negotiation-notes: (string-ascii 500)
  }
)

(define-map service-areas
  { area-id: uint }
  {
    boundary-id: uint,
    service-type: (string-ascii 100),
    population-served: uint,
    coverage-percentage: uint,
    operator: principal
  }
)

(define-data-var boundary-counter uint u0)
(define-data-var area-counter uint u0)
(define-data-var contract-paused bool false)

(define-public (register-boundary
  (name (string-ascii 100))
  (jurisdiction-a (string-ascii 50))
  (jurisdiction-b (string-ascii 50))
  (length-meters uint)
  (notes (string-ascii 500))
)
  (begin
    (asserts! (not (var-get contract-paused)) (err u5))
    (asserts! (> length-meters u0) ERR-INVALID-BOUNDARY)
    (let (
      (boundary-id (var-get boundary-counter))
    )
      (map-insert boundaries
        { boundary-id: boundary-id }
        {
          name: name,
          jurisdiction-a: jurisdiction-a,
          jurisdiction-b: jurisdiction-b,
          length-meters: length-meters,
          status: "pending",
          created-at: u0,
          negotiation-notes: notes
        }
      )
      (var-set boundary-counter (+ boundary-id u1))
      (ok boundary-id)
    )
  )
)

(define-public (update-boundary-status
  (boundary-id uint)
  (new-status (string-ascii 20))
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (let ((boundary (map-get? boundaries { boundary-id: boundary-id })))
      (asserts! (is-some boundary) ERR-INVALID-BOUNDARY)
      (map-set boundaries
        { boundary-id: boundary-id }
        (merge (unwrap! boundary ERR-INVALID-BOUNDARY)
          { status: new-status }
        )
      )
      (ok true)
    )
  )
)

(define-public (add-service-area
  (boundary-id uint)
  (service-type (string-ascii 100))
  (population uint)
  (coverage-percent uint)
)
  (begin
    (asserts! (not (var-get contract-paused)) (err u5))
    (asserts! (<= coverage-percent u100) ERR-INVALID-AREA)
    (asserts! (is-some (map-get? boundaries { boundary-id: boundary-id })) ERR-INVALID-BOUNDARY)
    (let (
      (area-id (var-get area-counter))
    )
      (map-insert service-areas
        { area-id: area-id }
        {
          boundary-id: boundary-id,
          service-type: service-type,
          population-served: population,
          coverage-percentage: coverage-percent,
          operator: tx-sender
        }
      )
      (var-set area-counter (+ area-id u1))
      (ok area-id)
    )
  )
)

(define-read-only (get-boundary (boundary-id uint))
  (map-get? boundaries { boundary-id: boundary-id })
)

(define-read-only (get-service-area (area-id uint))
  (map-get? service-areas { area-id: area-id })
)

(define-read-only (get-boundary-count)
  (ok (var-get boundary-counter))
)

(define-read-only (get-area-count)
  (ok (var-get area-counter))
)

(define-public (set-pause (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused paused)
    (ok paused)
  )
)


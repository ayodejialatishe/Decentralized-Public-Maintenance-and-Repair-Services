;; Contractor Bidding and Selection Contract
;; Manages competitive bidding for maintenance projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-BID (err u201))
(define-constant ERR-BID-EXISTS (err u202))
(define-constant ERR-BIDDING-CLOSED (err u203))
(define-constant ERR-CONTRACTOR-NOT-REGISTERED (err u204))
(define-constant ERR-INVALID-TIMELINE (err u205))

;; Data Variables
(define-data-var next-bid-id uint u1)
(define-data-var total-bids uint u0)

;; Data Maps
(define-map registered-contractors
  { contractor: principal }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    specialties: (list 10 (string-ascii 50)),
    rating: uint,
    completed-projects: uint,
    registration-date: uint,
    is-active: bool
  }
)

(define-map project-bids
  { work-order-id: uint }
  {
    is-open: bool,
    deadline: uint,
    min-rating-required: uint,
    bid-ids: (list 50 uint),
    selected-bid: (optional uint),
    selection-date: (optional uint)
  }
)

(define-map bids
  { bid-id: uint }
  {
    work-order-id: uint,
    contractor: principal,
    bid-amount: uint,
    estimated-timeline: uint,
    proposal: (string-ascii 1000),
    submitted-at: uint,
    is-selected: bool
  }
)

(define-map contractor-bids
  { contractor: principal }
  { bid-ids: (list 100 uint) }
)

;; Public Functions

;; Register a contractor
(define-public (register-contractor (name (string-ascii 100)) (license-number (string-ascii 50)) (specialties (list 10 (string-ascii 50))))
  (begin
    (asserts! (is-none (map-get? registered-contractors { contractor: tx-sender })) ERR-BID-EXISTS)

    (map-set registered-contractors
      { contractor: tx-sender }
      {
        name: name,
        license-number: license-number,
        specialties: specialties,
        rating: u5,
        completed-projects: u0,
        registration-date: block-height,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Open bidding for a work order
(define-public (open-bidding (work-order-id uint) (deadline uint) (min-rating-required uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> deadline block-height) ERR-INVALID-BID)
    (asserts! (and (>= min-rating-required u1) (<= min-rating-required u10)) ERR-INVALID-BID)

    (map-set project-bids
      { work-order-id: work-order-id }
      {
        is-open: true,
        deadline: deadline,
        min-rating-required: min-rating-required,
        bid-ids: (list),
        selected-bid: none,
        selection-date: none
      }
    )
    (ok true)
  )
)

;; Submit a bid
(define-public (submit-bid (work-order-id uint) (bid-amount uint) (estimated-timeline uint) (proposal (string-ascii 1000)))
  (let (
    (bid-id (var-get next-bid-id))
    (project-bidding (unwrap! (map-get? project-bids { work-order-id: work-order-id }) ERR-INVALID-BID))
    (contractor-info (unwrap! (map-get? registered-contractors { contractor: tx-sender }) ERR-CONTRACTOR-NOT-REGISTERED))
  )
    (asserts! (get is-open project-bidding) ERR-BIDDING-CLOSED)
    (asserts! (< block-height (get deadline project-bidding)) ERR-BIDDING-CLOSED)
    (asserts! (get is-active contractor-info) ERR-CONTRACTOR-NOT-REGISTERED)
    (asserts! (>= (get rating contractor-info) (get min-rating-required project-bidding)) ERR-NOT-AUTHORIZED)
    (asserts! (> bid-amount u0) ERR-INVALID-BID)
    (asserts! (> estimated-timeline u0) ERR-INVALID-TIMELINE)

    ;; Create the bid
    (map-set bids
      { bid-id: bid-id }
      {
        work-order-id: work-order-id,
        contractor: tx-sender,
        bid-amount: bid-amount,
        estimated-timeline: estimated-timeline,
        proposal: proposal,
        submitted-at: block-height,
        is-selected: false
      }
    )

    ;; Update project bids list
    (let ((current-bids (get bid-ids project-bidding)))
      (map-set project-bids
        { work-order-id: work-order-id }
        (merge project-bidding { bid-ids: (unwrap! (as-max-len? (append current-bids bid-id) u50) ERR-INVALID-BID) })
      )
    )

    ;; Update contractor bids list
    (let ((contractor-bid-list (default-to (list) (get bid-ids (map-get? contractor-bids { contractor: tx-sender })))))
      (map-set contractor-bids
        { contractor: tx-sender }
        { bid-ids: (unwrap! (as-max-len? (append contractor-bid-list bid-id) u100) ERR-INVALID-BID) }
      )
    )

    (var-set next-bid-id (+ bid-id u1))
    (var-set total-bids (+ (var-get total-bids) u1))
    (ok bid-id)
  )
)

;; Select winning bid
(define-public (select-bid (work-order-id uint) (winning-bid-id uint))
  (let (
    (project-bidding (unwrap! (map-get? project-bids { work-order-id: work-order-id }) ERR-INVALID-BID))
    (winning-bid (unwrap! (map-get? bids { bid-id: winning-bid-id }) ERR-INVALID-BID))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get is-open project-bidding) ERR-BIDDING-CLOSED)
    (asserts! (is-eq (get work-order-id winning-bid) work-order-id) ERR-INVALID-BID)

    ;; Close bidding and select winner
    (map-set project-bids
      { work-order-id: work-order-id }
      (merge project-bidding {
        is-open: false,
        selected-bid: (some winning-bid-id),
        selection-date: (some block-height)
      })
    )

    ;; Mark winning bid
    (map-set bids
      { bid-id: winning-bid-id }
      (merge winning-bid { is-selected: true })
    )

    (ok true)
  )
)

;; Update contractor rating
(define-public (update-contractor-rating (contractor principal) (new-rating uint))
  (let ((contractor-info (unwrap! (map-get? registered-contractors { contractor: contractor }) ERR-CONTRACTOR-NOT-REGISTERED)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-rating u1) (<= new-rating u10)) ERR-INVALID-BID)

    (map-set registered-contractors
      { contractor: contractor }
      (merge contractor-info { rating: new-rating })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get contractor information
(define-read-only (get-contractor-info (contractor principal))
  (map-get? registered-contractors { contractor: contractor })
)

;; Get project bidding information
(define-read-only (get-project-bidding (work-order-id uint))
  (map-get? project-bids { work-order-id: work-order-id })
)

;; Get bid details
(define-read-only (get-bid (bid-id uint))
  (map-get? bids { bid-id: bid-id })
)

;; Get contractor's bids
(define-read-only (get-contractor-bids (contractor principal))
  (map-get? contractor-bids { contractor: contractor })
)

;; Get total bids count
(define-read-only (get-total-bids)
  (var-get total-bids)
)

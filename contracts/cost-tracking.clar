;; Maintenance Cost Tracking Contract
;; Monitors spending and identifies cost-saving opportunities

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u500))
(define-constant ERR-INVALID-EXPENSE (err u501))
(define-constant ERR-INVALID-BUDGET (err u502))
(define-constant ERR-BUDGET-EXCEEDED (err u503))
(define-constant ERR-INVALID-CATEGORY (err u504))
(define-constant ERR-INVALID-PERIOD (err u505))

;; Data Variables
(define-data-var next-expense-id uint u1)
(define-data-var next-budget-id uint u1)
(define-data-var total-expenses uint u0)
(define-data-var total-budget-allocated uint u0)

;; Data Maps
(define-map expense-records
  { expense-id: uint }
  {
    work-order-id: (optional uint),
    department: (string-ascii 50),
    category: (string-ascii 50),
    contractor: (optional principal),
    amount: uint,
    description: (string-ascii 200),
    date: uint,
    is-approved: bool,
    budget-period: uint
  }
)

(define-map budget-allocations
  { budget-id: uint }
  {
    department: (string-ascii 50),
    category: (string-ascii 50),
    allocated-amount: uint,
    spent-amount: uint,
    remaining-amount: uint,
    budget-period: uint,
    created-at: uint,
    is-active: bool
  }
)

(define-map department-expenses
  { department: (string-ascii 50), budget-period: uint }
  {
    total-spent: uint,
    expense-ids: (list 500 uint)
  }
)

(define-map category-expenses
  { category: (string-ascii 50), budget-period: uint }
  {
    total-spent: uint,
    expense-ids: (list 500 uint)
  }
)

(define-map contractor-payments
  { contractor: principal, budget-period: uint }
  {
    total-paid: uint,
    expense-ids: (list 100 uint)
  }
)

(define-map budget-periods
  { budget-period: uint }
  {
    start-block: uint,
    end-block: uint,
    total-allocated: uint,
    total-spent: uint,
    is-active: bool
  }
)

;; Public Functions

;; Create budget period
(define-public (create-budget-period (budget-period uint) (start-block uint) (end-block uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (< start-block end-block) ERR-INVALID-PERIOD)
    (asserts! (is-none (map-get? budget-periods { budget-period: budget-period })) ERR-INVALID-PERIOD)

    (map-set budget-periods
      { budget-period: budget-period }
      {
        start-block: start-block,
        end-block: end-block,
        total-allocated: u0,
        total-spent: u0,
        is-active: true
      }
    )
    (ok true)
  )
)

;; Set budget allocation
(define-public (set-budget-allocation (department (string-ascii 50)) (category (string-ascii 50)) (allocated-amount uint) (budget-period uint))
  (let ((budget-id (var-get next-budget-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> allocated-amount u0) ERR-INVALID-BUDGET)
    (asserts! (is-some (map-get? budget-periods { budget-period: budget-period })) ERR-INVALID-PERIOD)

    (map-set budget-allocations
      { budget-id: budget-id }
      {
        department: department,
        category: category,
        allocated-amount: allocated-amount,
        spent-amount: u0,
        remaining-amount: allocated-amount,
        budget-period: budget-period,
        created-at: block-height,
        is-active: true
      }
    )

    ;; Update total allocated for period
    (let ((period-info (unwrap! (map-get? budget-periods { budget-period: budget-period }) ERR-INVALID-PERIOD)))
      (map-set budget-periods
        { budget-period: budget-period }
        (merge period-info { total-allocated: (+ (get total-allocated period-info) allocated-amount) })
      )
    )

    (var-set next-budget-id (+ budget-id u1))
    (var-set total-budget-allocated (+ (var-get total-budget-allocated) allocated-amount))
    (ok budget-id)
  )
)

;; Record expense
(define-public (record-expense (work-order-id (optional uint)) (department (string-ascii 50)) (category (string-ascii 50)) (contractor (optional principal)) (amount uint) (description (string-ascii 200)) (budget-period uint))
  (let ((expense-id (var-get next-expense-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-EXPENSE)
    (asserts! (is-some (map-get? budget-periods { budget-period: budget-period })) ERR-INVALID-PERIOD)

    (map-set expense-records
      { expense-id: expense-id }
      {
        work-order-id: work-order-id,
        department: department,
        category: category,
        contractor: contractor,
        amount: amount,
        description: description,
        date: block-height,
        is-approved: true,
        budget-period: budget-period
      }
    )

    ;; Update department expenses
    (let ((dept-expenses (default-to { total-spent: u0, expense-ids: (list) } (map-get? department-expenses { department: department, budget-period: budget-period }))))
      (map-set department-expenses
        { department: department, budget-period: budget-period }
        {
          total-spent: (+ (get total-spent dept-expenses) amount),
          expense-ids: (unwrap! (as-max-len? (append (get expense-ids dept-expenses) expense-id) u500) ERR-INVALID-EXPENSE)
        }
      )
    )

    ;; Update category expenses
    (let ((cat-expenses (default-to { total-spent: u0, expense-ids: (list) } (map-get? category-expenses { category: category, budget-period: budget-period }))))
      (map-set category-expenses
        { category: category, budget-period: budget-period }
        {
          total-spent: (+ (get total-spent cat-expenses) amount),
          expense-ids: (unwrap! (as-max-len? (append (get expense-ids cat-expenses) expense-id) u500) ERR-INVALID-EXPENSE)
        }
      )
    )

    ;; Update contractor payments if applicable
    (match contractor
      some-contractor (let ((contractor-payments-data (default-to { total-paid: u0, expense-ids: (list) } (map-get? contractor-payments { contractor: some-contractor, budget-period: budget-period }))))
        (map-set contractor-payments
          { contractor: some-contractor, budget-period: budget-period }
          {
            total-paid: (+ (get total-paid contractor-payments-data) amount),
            expense-ids: (unwrap! (as-max-len? (append (get expense-ids contractor-payments-data) expense-id) u100) ERR-INVALID-EXPENSE)
          }
        )
      )
      true
    )

    ;; Update budget period total spent
    (let ((period-info (unwrap! (map-get? budget-periods { budget-period: budget-period }) ERR-INVALID-PERIOD)))
      (map-set budget-periods
        { budget-period: budget-period }
        (merge period-info { total-spent: (+ (get total-spent period-info) amount) })
      )
    )

    (var-set next-expense-id (+ expense-id u1))
    (var-set total-expenses (+ (var-get total-expenses) amount))
    (ok expense-id)
  )
)

;; Update budget allocation
(define-public (update-budget-allocation (budget-id uint) (new-allocated-amount uint))
  (let ((budget (unwrap! (map-get? budget-allocations { budget-id: budget-id }) ERR-INVALID-BUDGET)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-allocated-amount u0) ERR-INVALID-BUDGET)
    (asserts! (>= new-allocated-amount (get spent-amount budget)) ERR-BUDGET-EXCEEDED)

    (map-set budget-allocations
      { budget-id: budget-id }
      (merge budget {
        allocated-amount: new-allocated-amount,
        remaining-amount: (- new-allocated-amount (get spent-amount budget))
      })
    )
    (ok true)
  )
)

;; Close budget period
(define-public (close-budget-period (budget-period uint))
  (let ((period-info (unwrap! (map-get? budget-periods { budget-period: budget-period }) ERR-INVALID-PERIOD)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active period-info) ERR-INVALID-PERIOD)

    (map-set budget-periods
      { budget-period: budget-period }
      (merge period-info { is-active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get expense record
(define-read-only (get-expense (expense-id uint))
  (map-get? expense-records { expense-id: expense-id })
)

;; Get budget allocation
(define-read-only (get-budget-allocation (budget-id uint))
  (map-get? budget-allocations { budget-id: budget-id })
)

;; Get department expenses for period
(define-read-only (get-department-expenses (department (string-ascii 50)) (budget-period uint))
  (map-get? department-expenses { department: department, budget-period: budget-period })
)

;; Get category expenses for period
(define-read-only (get-category-expenses (category (string-ascii 50)) (budget-period uint))
  (map-get? category-expenses { category: category, budget-period: budget-period })
)

;; Get contractor payments for period
(define-read-only (get-contractor-payments (contractor principal) (budget-period uint))
  (map-get? contractor-payments { contractor: contractor, budget-period: budget-period })
)

;; Get budget period information
(define-read-only (get-budget-period (budget-period uint))
  (map-get? budget-periods { budget-period: budget-period })
)

;; Get total expenses
(define-read-only (get-total-expenses)
  (var-get total-expenses)
)

;; Get total budget allocated
(define-read-only (get-total-budget-allocated)
  (var-get total-budget-allocated)
)

;; Calculate budget utilization percentage
(define-read-only (get-budget-utilization (budget-period uint))
  (let ((period-info (map-get? budget-periods { budget-period: budget-period })))
    (match period-info
      some-period (if (> (get total-allocated some-period) u0)
        (some (/ (* (get total-spent some-period) u100) (get total-allocated some-period)))
        (some u0)
      )
      none
    )
  )
)

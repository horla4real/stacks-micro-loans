;; Micro-Lending Protocol for Stacks
;; Enables peer-to-peer micro-loans with automated repayment tracking

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_INVALID_AMOUNT (err u201))
(define-constant ERR_LOAN_NOT_FOUND (err u202))
(define-constant ERR_LOAN_ACTIVE (err u203))
(define-constant ERR_INSUFFICIENT_COLLATERAL (err u204))
(define-constant ERR_PAYMENT_FAILED (err u205))

(define-data-var loan-counter uint u0)
(define-data-var total-volume uint u0)

(define-map loans uint {
    borrower: principal,
    lender: principal,
    amount: uint,
    collateral: uint,
    interest-rate: uint,
    duration-blocks: uint,
    status: (string-ascii 20),
    created-at: uint,
    due-at: uint
})

(define-map user-loan-count principal uint)

;; Create loan request
(define-public (request-loan (amount uint) (collateral uint) (interest-rate uint) (duration-blocks uint))
    (let ((loan-id (+ (var-get loan-counter) u1)))
        (asserts! (> amount u0) ERR_INVALID_AMOUNT)
        (asserts! (>= collateral amount) ERR_INSUFFICIENT_COLLATERAL)
        (asserts! (<= interest-rate u50) ERR_INVALID_AMOUNT) ;; Max 50% interest
        (try! (stx-transfer? collateral tx-sender (as-contract tx-sender)))
        (map-set loans loan-id {
            borrower: tx-sender,
            lender: CONTRACT_OWNER, ;; Placeholder until funded
            amount: amount,
            collateral: collateral,
            interest-rate: interest-rate,
            duration-blocks: duration-blocks,
            status: "requested",
            created-at: stacks-block-height,
            due-at: (+ stacks-block-height duration-blocks)
        })
        (var-set loan-counter loan-id)
        (ok loan-id)
    )
)

;; Fund a loan request
(define-public (fund-loan (loan-id uint))
    (let ((loan (unwrap! (map-get? loans loan-id) ERR_LOAN_NOT_FOUND)))
        (asserts! (is-eq (get status loan) "requested") ERR_LOAN_ACTIVE)
        (try! (stx-transfer? (get amount loan) tx-sender (get borrower loan)))
        (map-set loans loan-id (merge loan { 
            lender: tx-sender, 
            status: "active",
            due-at: (+ stacks-block-height (get duration-blocks loan))
        }))
        (var-set total-volume (+ (var-get total-volume) (get amount loan)))
        (ok true)
    )
)

;; Repay loan
(define-public (repay-loan (loan-id uint))
    (let ((loan (unwrap! (map-get? loans loan-id) ERR_LOAN_NOT_FOUND))
          (total-repayment (+ (get amount loan) (/ (* (get amount loan) (get interest-rate loan)) u100))))
        (asserts! (is-eq (get borrower loan) tx-sender) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status loan) "active") ERR_LOAN_ACTIVE)
        (try! (stx-transfer? total-repayment tx-sender (get lender loan)))
        (try! (as-contract (stx-transfer? (get collateral loan) tx-sender (get borrower loan))))
        (map-set loans loan-id (merge loan { status: "repaid" }))
        (ok total-repayment)
    )
)

;; Liquidate overdue loan
(define-public (liquidate-loan (loan-id uint))
    (let ((loan (unwrap! (map-get? loans loan-id) ERR_LOAN_NOT_FOUND)))
        (asserts! (is-eq (get lender loan) tx-sender) ERR_NOT_AUTHORIZED)
        (asserts! (is-eq (get status loan) "active") ERR_LOAN_ACTIVE)
        (asserts! (> stacks-block-height (get due-at loan)) ERR_NOT_AUTHORIZED)
        (try! (as-contract (stx-transfer? (get collateral loan) tx-sender (get lender loan))))
        (map-set loans loan-id (merge loan { status: "liquidated" }))
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-loan (loan-id uint))
    (map-get? loans loan-id)
)

(define-read-only (get-total-loans)
    (var-get loan-counter)
)

(define-read-only (get-total-volume)
    (var-get total-volume)
)
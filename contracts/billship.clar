;; BillShip - Blockchain Logistics Invoice Reconciliation Smart Contract
;; A decentralized invoice reconciliation system for logistics operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-payment-failed (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-already-paid (err u108))
(define-constant err-disputed (err u109))
(define-constant err-not-authorized-participant (err u110))

;; Status constants
(define-constant status-pending u0)
(define-constant status-shipped u1)
(define-constant status-delivered u2)
(define-constant status-verified u3)
(define-constant status-paid u4)
(define-constant status-disputed u5)
(define-constant status-resolved u6)

;; Data Variables
(define-data-var invoice-nonce uint u0)
(define-data-var shipment-nonce uint u0)
(define-data-var payment-nonce uint u0)
(define-data-var dispute-nonce uint u0)

;; Data Maps

;; Invoice data structure
(define-map invoices
  { invoice-id: uint }
  {
    shipper: principal,
    carrier: principal,
    receiver: principal,
    amount: uint,
    invoice-number: (string-ascii 50),
    description: (string-utf8 500),
    status: uint,
    created-at: uint,
    verified-at: (optional uint),
    paid-at: (optional uint)
  }
)

;; Shipment data structure
(define-map shipments
  { shipment-id: uint }
  {
    invoice-id: uint,
    tracking-number: (string-ascii 100),
    origin: (string-utf8 200),
    destination: (string-utf8 200),
    carrier: principal,
    shipped-at: uint,
    delivered-at: (optional uint),
    status: uint
  }
)

;; Payment data structure
(define-map payments
  { payment-id: uint }
  {
    invoice-id: uint,
    payer: principal,
    amount: uint,
    payment-method: (string-ascii 50),
    processed-at: uint,
    reconciled: bool
  }
)

;; Dispute data structure
(define-map disputes
  { dispute-id: uint }
  {
    invoice-id: uint,
    filed-by: principal,
    reason: (string-utf8 500),
    filed-at: uint,
    resolved-at: (optional uint),
    resolution: (optional (string-utf8 500)),
    status: uint
  }
)

;; Participant registry
(define-map authorized-shippers { shipper: principal } { authorized: bool, registered-at: uint })
(define-map authorized-carriers { carrier: principal } { authorized: bool, registered-at: uint })
(define-map authorized-receivers { receiver: principal } { authorized: bool, registered-at: uint })

;; Invoice to shipment mapping
(define-map invoice-shipments { invoice-id: uint } { shipment-id: uint })

;; Invoice to payment mapping
(define-map invoice-payments { invoice-id: uint } { payment-id: uint })

;; Read-only functions

(define-read-only (get-invoice (invoice-id uint))
  (map-get? invoices { invoice-id: invoice-id })
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-payment (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

(define-read-only (get-dispute (dispute-id uint))
  (map-get? disputes { dispute-id: dispute-id })
)

(define-read-only (get-invoice-shipment (invoice-id uint))
  (map-get? invoice-shipments { invoice-id: invoice-id })
)

(define-read-only (get-invoice-payment (invoice-id uint))
  (map-get? invoice-payments { invoice-id: invoice-id })
)

(define-read-only (is-authorized-shipper (shipper principal))
  (default-to false (get authorized (map-get? authorized-shippers { shipper: shipper })))
)

(define-read-only (is-authorized-carrier (carrier principal))
  (default-to false (get authorized (map-get? authorized-carriers { carrier: carrier })))
)

(define-read-only (is-authorized-receiver (receiver principal))
  (default-to false (get authorized (map-get? authorized-receivers { receiver: receiver })))
)

(define-read-only (get-current-invoice-nonce)
  (var-get invoice-nonce)
)

(define-read-only (get-current-shipment-nonce)
  (var-get shipment-nonce)
)

(define-read-only (get-current-payment-nonce)
  (var-get payment-nonce)
)

(define-read-only (get-current-dispute-nonce)
  (var-get dispute-nonce)
)

;; Private functions

(define-private (increment-invoice-nonce)
  (let ((current-nonce (var-get invoice-nonce)))
    (var-set invoice-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (increment-shipment-nonce)
  (let ((current-nonce (var-get shipment-nonce)))
    (var-set shipment-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (increment-payment-nonce)
  (let ((current-nonce (var-get payment-nonce)))
    (var-set payment-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (increment-dispute-nonce)
  (let ((current-nonce (var-get dispute-nonce)))
    (var-set dispute-nonce (+ current-nonce u1))
    current-nonce
  )
)

;; Public functions

;; Register participants
(define-public (register-shipper (shipper principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-shippers 
      { shipper: shipper } 
      { authorized: true, registered-at: stacks-block-height }
    ))
  )
)

(define-public (register-carrier (carrier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-carriers 
      { carrier: carrier } 
      { authorized: true, registered-at: stacks-block-height }
    ))
  )
)

(define-public (register-receiver (receiver principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-receivers 
      { receiver: receiver } 
      { authorized: true, registered-at: stacks-block-height }
    ))
  )
)

;; Revoke participant authorization
(define-public (revoke-shipper (shipper principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-shippers 
      { shipper: shipper } 
      { authorized: false, registered-at: stacks-block-height }
    ))
  )
)

(define-public (revoke-carrier (carrier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-carriers 
      { carrier: carrier } 
      { authorized: false, registered-at: stacks-block-height }
    ))
  )
)

(define-public (revoke-receiver (receiver principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-receivers 
      { receiver: receiver } 
      { authorized: false, registered-at: stacks-block-height }
    ))
  )
)

;; Create invoice
(define-public (create-invoice 
  (amount uint)
  (carrier principal)
  (receiver principal)
  (invoice-number (string-ascii 50))
  (description (string-utf8 500))
)
  (let
    (
      (invoice-id (increment-invoice-nonce))
    )
    (asserts! (is-authorized-shipper tx-sender) err-not-authorized-participant)
    (asserts! (is-authorized-carrier carrier) err-not-authorized-participant)
    (asserts! (is-authorized-receiver receiver) err-not-authorized-participant)
    (asserts! (> amount u0) err-invalid-amount)
    (ok (map-set invoices
      { invoice-id: invoice-id }
      {
        shipper: tx-sender,
        carrier: carrier,
        receiver: receiver,
        amount: amount,
        invoice-number: invoice-number,
        description: description,
        status: status-pending,
        created-at: stacks-block-height,
        verified-at: none,
        paid-at: none
      }
    ))
  )
)

;; Record shipment
(define-public (record-shipment
  (invoice-id uint)
  (tracking-number (string-ascii 100))
  (origin (string-utf8 200))
  (destination (string-utf8 200))
)
  (let
    (
      (shipment-id (increment-shipment-nonce))
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get carrier invoice)) err-unauthorized)
    (asserts! (is-eq (get status invoice) status-pending) err-invalid-status)
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: status-shipped })
    )
    (map-set shipments
      { shipment-id: shipment-id }
      {
        invoice-id: invoice-id,
        tracking-number: tracking-number,
        origin: origin,
        destination: destination,
        carrier: tx-sender,
        shipped-at: stacks-block-height,
        delivered-at: none,
        status: status-shipped
      }
    )
    (ok (map-set invoice-shipments
      { invoice-id: invoice-id }
      { shipment-id: shipment-id }
    ))
  )
)

;; Mark shipment as delivered
(define-public (mark-delivered (invoice-id uint))
  (let
    (
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
      (shipment-mapping (unwrap! (get-invoice-shipment invoice-id) err-not-found))
      (shipment-id (get shipment-id shipment-mapping))
      (shipment (unwrap! (get-shipment shipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get carrier invoice)) err-unauthorized)
    (asserts! (is-eq (get status invoice) status-shipped) err-invalid-status)
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: status-delivered })
    )
    (ok (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment { 
        delivered-at: (some stacks-block-height),
        status: status-delivered 
      })
    ))
  )
)

;; Verify invoice by receiver
(define-public (verify-invoice (invoice-id uint))
  (let
    (
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get receiver invoice)) err-unauthorized)
    (asserts! (is-eq (get status invoice) status-delivered) err-invalid-status)
    (ok (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { 
        status: status-verified,
        verified-at: (some stacks-block-height)
      })
    ))
  )
)

;; Process payment
(define-public (process-payment
  (invoice-id uint)
)
  (let
    (
      (payment-id (increment-payment-nonce))
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
      (amount (get amount invoice))
    )
    (asserts! (is-eq tx-sender (get receiver invoice)) err-unauthorized)
    (asserts! (is-eq (get status invoice) status-verified) err-invalid-status)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (get shipper invoice)))
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { 
        status: status-paid,
        paid-at: (some stacks-block-height)
      })
    )
    (map-set payments
      { payment-id: payment-id }
      {
        invoice-id: invoice-id,
        payer: tx-sender,
        amount: amount,
        payment-method: "STX",
        processed-at: stacks-block-height,
        reconciled: true
      }
    )
    (ok (map-set invoice-payments
      { invoice-id: invoice-id }
      { payment-id: payment-id }
    ))
  )
)

;; File dispute
(define-public (file-dispute
  (invoice-id uint)
  (reason (string-utf8 500))
)
  (let
    (
      (dispute-id (increment-dispute-nonce))
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
    )
    (asserts! 
      (or 
        (is-eq tx-sender (get shipper invoice))
        (is-eq tx-sender (get carrier invoice))
        (is-eq tx-sender (get receiver invoice))
      )
      err-unauthorized
    )
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: status-disputed })
    )
    (ok (map-set disputes
      { dispute-id: dispute-id }
      {
        invoice-id: invoice-id,
        filed-by: tx-sender,
        reason: reason,
        filed-at: stacks-block-height,
        resolved-at: none,
        resolution: none,
        status: status-disputed
      }
    ))
  )
)

;; Resolve dispute (owner only)
(define-public (resolve-dispute
  (dispute-id uint)
  (resolution (string-utf8 500))
  (new-invoice-status uint)
)
  (let
    (
      (dispute (unwrap! (get-dispute dispute-id) err-not-found))
      (invoice-id (get invoice-id dispute))
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status dispute) status-disputed) err-invalid-status)
    (map-set disputes
      { dispute-id: dispute-id }
      (merge dispute {
        resolved-at: (some stacks-block-height),
        resolution: (some resolution),
        status: status-resolved
      })
    )
    (ok (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: new-invoice-status })
    ))
  )
)

;; Update invoice status (owner only - for administrative purposes)
(define-public (update-invoice-status
  (invoice-id uint)
  (new-status uint)
)
  (let
    (
      (invoice (unwrap! (get-invoice invoice-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice { status: new-status })
    ))
  )
)

;; title: billship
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


;; Renewable Energy Marketplace Contract
;; A decentralized platform for trading surplus renewable energy between neighbors

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-listing-inactive (err u106))
(define-constant err-insufficient-energy (err u107))
(define-constant err-invalid-price (err u108))
(define-constant err-self-purchase (err u109))
(define-constant err-already-confirmed (err u110))
(define-constant err-not-purchaser (err u111))

;; Data Variables
(define-data-var next-producer-id uint u1)
(define-data-var next-listing-id uint u1)
(define-data-var next-transaction-id uint u1)
(define-data-var platform-fee-percentage uint u2) ;; 2% platform fee
(define-data-var total-energy-traded uint u0)
(define-data-var total-transactions uint u0)

;; Data Maps

;; Producer Registry
(define-map producers
  principal
  {
    producer-id: uint,
    name: (string-ascii 50),
    capacity-kwh: uint,
    total-energy-sold: uint,
    total-revenue: uint,
    active: bool,
    registration-block: uint
  }
)

;; Consumer Registry
(define-map consumers
  principal
  {
    total-energy-purchased: uint,
    total-spent: uint,
    registration-block: uint
  }
)

;; Energy Listings
(define-map energy-listings
  uint
  {
    listing-id: uint,
    producer: principal,
    energy-amount-kwh: uint,
    price-per-kwh: uint,
    available: bool,
    created-block: uint,
    remaining-kwh: uint
  }
)

;; Transaction Records
(define-map transactions
  uint
  {
    transaction-id: uint,
    listing-id: uint,
    producer: principal,
    consumer: principal,
    energy-amount-kwh: uint,
    total-price: uint,
    platform-fee: uint,
    delivery-confirmed: bool,
    transaction-block: uint
  }
)

;; Producer Listings Index
(define-map producer-listings-index
  { producer: principal, index: uint }
  uint
)

(define-map producer-listing-count
  principal
  uint
)

;; Consumer Transactions Index
(define-map consumer-transactions-index
  { consumer: principal, index: uint }
  uint
)

(define-map consumer-transaction-count
  principal
  uint
)

;; Read-Only Functions

(define-read-only (get-producer (producer-address principal))
  (map-get? producers producer-address)
)

(define-read-only (get-consumer (consumer-address principal))
  (map-get? consumers consumer-address)
)

(define-read-only (get-listing (listing-id uint))
  (map-get? energy-listings listing-id)
)

(define-read-only (get-transaction (transaction-id uint))
  (map-get? transactions transaction-id)
)

(define-read-only (get-platform-fee-percentage)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (get-total-energy-traded)
  (ok (var-get total-energy-traded))
)

(define-read-only (get-total-transactions)
  (ok (var-get total-transactions))
)

(define-read-only (get-producer-listing-count (producer-address principal))
  (ok (default-to u0 (map-get? producer-listing-count producer-address)))
)

(define-read-only (get-consumer-transaction-count (consumer-address principal))
  (ok (default-to u0 (map-get? consumer-transaction-count consumer-address)))
)

(define-read-only (get-producer-listing-by-index (producer-address principal) (index uint))
  (match (map-get? producer-listings-index { producer: producer-address, index: index })
    listing-id (get-listing listing-id)
    none
  )
)

(define-read-only (get-consumer-transaction-by-index (consumer-address principal) (index uint))
  (match (map-get? consumer-transactions-index { consumer: consumer-address, index: index })
    transaction-id (get-transaction transaction-id)
    none
  )
)

(define-read-only (calculate-platform-fee (amount uint))
  (ok (/ (* amount (var-get platform-fee-percentage)) u100))
)

(define-read-only (is-producer (address principal))
  (ok (is-some (map-get? producers address)))
)

(define-read-only (is-consumer (address principal))
  (ok (is-some (map-get? consumers address)))
)

;; Public Functions

;; Register as an energy producer
(define-public (register-producer (name (string-ascii 50)) (capacity-kwh uint))
  (let
    (
      (caller tx-sender)
      (producer-id (var-get next-producer-id))
    )
    (asserts! (> capacity-kwh u0) err-invalid-amount)
    (asserts! (is-none (map-get? producers caller)) err-already-exists)
    
    (map-set producers caller {
      producer-id: producer-id,
      name: name,
      capacity-kwh: capacity-kwh,
      total-energy-sold: u0,
      total-revenue: u0,
      active: true,
      registration-block: stacks-block-height
    })
    
    (var-set next-producer-id (+ producer-id u1))
    (ok producer-id)
  )
)

;; Register as an energy consumer
(define-public (register-consumer)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? consumers caller)) err-already-exists)
    
    (map-set consumers caller {
      total-energy-purchased: u0,
      total-spent: u0,
      registration-block: stacks-block-height
    })
    
    (ok true)
  )
)

;; Create an energy listing
(define-public (create-listing (energy-amount-kwh uint) (price-per-kwh uint))
  (let
    (
      (caller tx-sender)
      (listing-id (var-get next-listing-id))
      (producer-data (unwrap! (map-get? producers caller) err-not-found))
      (current-count (default-to u0 (map-get? producer-listing-count caller)))
    )
    (asserts! (get active producer-data) err-unauthorized)
    (asserts! (> energy-amount-kwh u0) err-invalid-amount)
    (asserts! (> price-per-kwh u0) err-invalid-price)
    
    (map-set energy-listings listing-id {
      listing-id: listing-id,
      producer: caller,
      energy-amount-kwh: energy-amount-kwh,
      price-per-kwh: price-per-kwh,
      available: true,
      created-block: stacks-block-height,
      remaining-kwh: energy-amount-kwh
    })
    
    (map-set producer-listings-index { producer: caller, index: current-count } listing-id)
    (map-set producer-listing-count caller (+ current-count u1))
    
    (var-set next-listing-id (+ listing-id u1))
    (ok listing-id)
  )
)

;; Purchase energy from a listing
(define-public (purchase-energy (listing-id uint) (energy-amount-kwh uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? energy-listings listing-id) err-not-found))
      (producer-address (get producer listing))
      (total-price (* energy-amount-kwh (get price-per-kwh listing)))
      (platform-fee (unwrap! (calculate-platform-fee total-price) err-invalid-amount))
      (producer-payment (- total-price platform-fee))
      (transaction-id (var-get next-transaction-id))
      (consumer-data (default-to 
        { total-energy-purchased: u0, total-spent: u0, registration-block: stacks-block-height }
        (map-get? consumers caller)
      ))
      (producer-data (unwrap! (map-get? producers producer-address) err-not-found))
      (consumer-tx-count (default-to u0 (map-get? consumer-transaction-count caller)))
    )
    (asserts! (not (is-eq caller producer-address)) err-self-purchase)
    (asserts! (get available listing) err-listing-inactive)
    (asserts! (>= (get remaining-kwh listing) energy-amount-kwh) err-insufficient-energy)
    (asserts! (> energy-amount-kwh u0) err-invalid-amount)
    
    ;; Transfer payment to producer
    (try! (stx-transfer? producer-payment caller producer-address))
    
    ;; Transfer platform fee to contract owner
    (try! (stx-transfer? platform-fee caller contract-owner))
    
    ;; Update listing
    (map-set energy-listings listing-id (merge listing {
      remaining-kwh: (- (get remaining-kwh listing) energy-amount-kwh),
      available: (> (- (get remaining-kwh listing) energy-amount-kwh) u0)
    }))
    
    ;; Update producer stats
    (map-set producers producer-address (merge producer-data {
      total-energy-sold: (+ (get total-energy-sold producer-data) energy-amount-kwh),
      total-revenue: (+ (get total-revenue producer-data) producer-payment)
    }))
    
    ;; Update consumer stats
    (map-set consumers caller {
      total-energy-purchased: (+ (get total-energy-purchased consumer-data) energy-amount-kwh),
      total-spent: (+ (get total-spent consumer-data) total-price),
      registration-block: (get registration-block consumer-data)
    })
    
    ;; Create transaction record
    (map-set transactions transaction-id {
      transaction-id: transaction-id,
      listing-id: listing-id,
      producer: producer-address,
      consumer: caller,
      energy-amount-kwh: energy-amount-kwh,
      total-price: total-price,
      platform-fee: platform-fee,
      delivery-confirmed: false,
      transaction-block: stacks-block-height
    })
    
    ;; Index transaction for consumer
    (map-set consumer-transactions-index { consumer: caller, index: consumer-tx-count } transaction-id)
    (map-set consumer-transaction-count caller (+ consumer-tx-count u1))
    
    ;; Update global stats
    (var-set total-energy-traded (+ (var-get total-energy-traded) energy-amount-kwh))
    (var-set total-transactions (+ (var-get total-transactions) u1))
    (var-set next-transaction-id (+ transaction-id u1))
    
    (ok transaction-id)
  )
)

;; Confirm energy delivery
(define-public (confirm-delivery (transaction-id uint))
  (let
    (
      (caller tx-sender)
      (transaction (unwrap! (map-get? transactions transaction-id) err-not-found))
    )
    (asserts! (is-eq caller (get consumer transaction)) err-not-purchaser)
    (asserts! (not (get delivery-confirmed transaction)) err-already-confirmed)
    
    (map-set transactions transaction-id (merge transaction {
      delivery-confirmed: true
    }))
    
    (ok true)
  )
)

;; Update producer capacity
(define-public (update-capacity (new-capacity-kwh uint))
  (let
    (
      (caller tx-sender)
      (producer-data (unwrap! (map-get? producers caller) err-not-found))
    )
    (asserts! (> new-capacity-kwh u0) err-invalid-amount)
    
    (map-set producers caller (merge producer-data {
      capacity-kwh: new-capacity-kwh
    }))
    
    (ok true)
  )
)

;; Update producer status
(define-public (toggle-producer-status)
  (let
    (
      (caller tx-sender)
      (producer-data (unwrap! (map-get? producers caller) err-not-found))
    )
    (map-set producers caller (merge producer-data {
      active: (not (get active producer-data))
    }))
    
    (ok (not (get active producer-data)))
  )
)

;; Cancel a listing
(define-public (cancel-listing (listing-id uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? energy-listings listing-id) err-not-found))
    )
    (asserts! (is-eq caller (get producer listing)) err-unauthorized)
    (asserts! (get available listing) err-listing-inactive)
    
    (map-set energy-listings listing-id (merge listing {
      available: false
    }))
    
    (ok true)
  )
)

;; Update listing price
(define-public (update-listing-price (listing-id uint) (new-price-per-kwh uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? energy-listings listing-id) err-not-found))
    )
    (asserts! (is-eq caller (get producer listing)) err-unauthorized)
    (asserts! (get available listing) err-listing-inactive)
    (asserts! (> new-price-per-kwh u0) err-invalid-price)
    
    (map-set energy-listings listing-id (merge listing {
      price-per-kwh: new-price-per-kwh
    }))
    
    (ok true)
  )
)

;; Admin function to update platform fee
(define-public (set-platform-fee (new-fee-percentage uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee-percentage u10) err-invalid-amount) ;; Max 10% fee
    (var-set platform-fee-percentage new-fee-percentage)
    (ok true)
  )
)

;; title: energy-marketplace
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


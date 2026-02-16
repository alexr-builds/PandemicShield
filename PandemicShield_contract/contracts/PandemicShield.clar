;; title: PandemicShield
;; version: 1.0.0
;; summary: Pandemic resilience and healthcare infrastructure synthetic asset protocol
;; description: A decentralized protocol for creating, managing, and trading synthetic assets
;;              representing healthcare infrastructure investments and pandemic preparedness resources

;; traits
;;

;; token definitions
(define-fungible-token pandemic-shield-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-asset-not-found (err u104))
(define-constant err-asset-already-exists (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-asset-inactive (err u107))

;; Asset types
(define-constant ASSET-TYPE-HOSPITAL u1)
(define-constant ASSET-TYPE-VACCINE u2)
(define-constant ASSET-TYPE-EQUIPMENT u3)
(define-constant ASSET-TYPE-RESEARCH u4)

;; data vars
(define-data-var asset-id-nonce uint u0)
(define-data-var protocol-fee-percentage uint u250) ;; 2.5% (250 basis points)
(define-data-var total-value-locked uint u0)

;; data maps
(define-map synthetic-assets
    uint
    {
        name: (string-ascii 50),
        asset-type: uint,
        price: uint,
        total-supply: uint,
        creator: principal,
        active: bool,
        created-at: uint
    }
)

(define-map user-balances
    { user: principal, asset-id: uint }
    { balance: uint }
)

(define-map user-total-invested
    principal
    uint
)

(define-map asset-metadata
    uint
    {
        description: (string-utf8 256),
        location: (string-ascii 100),
        risk-score: uint ;; 1-100, lower is safer
    }
)

;; private functions

(define-private (get-next-asset-id)
    (let ((current-id (var-get asset-id-nonce)))
        (var-set asset-id-nonce (+ current-id u1))
        current-id
    )
)

(define-private (calculate-fee (amount uint))
    (/ (* amount (var-get protocol-fee-percentage)) u10000)
)

;; read only functions

(define-read-only (get-asset-info (asset-id uint))
    (map-get? synthetic-assets asset-id)
)

(define-read-only (get-asset-metadata (asset-id uint))
    (map-get? asset-metadata asset-id)
)

(define-read-only (get-user-balance (user principal) (asset-id uint))
    (default-to
        { balance: u0 }
        (map-get? user-balances { user: user, asset-id: asset-id })
    )
)

(define-read-only (get-user-total-invested (user principal))
    (default-to u0 (map-get? user-total-invested user))
)

(define-read-only (get-protocol-fee-percentage)
    (var-get protocol-fee-percentage)
)

(define-read-only (get-total-value-locked)
    (var-get total-value-locked)
)

(define-read-only (get-current-asset-id)
    (var-get asset-id-nonce)
)

;; public functions

(define-public (create-synthetic-asset
    (name (string-ascii 50))
    (asset-type uint)
    (initial-price uint)
    (description (string-utf8 256))
    (location (string-ascii 100))
    (risk-score uint)
)
    (let
        (
            (new-asset-id (get-next-asset-id))
        )
        (asserts! (> initial-price u0) err-invalid-price)
        (asserts! (<= risk-score u100) err-invalid-amount)
        (asserts! (or
            (is-eq asset-type ASSET-TYPE-HOSPITAL)
            (is-eq asset-type ASSET-TYPE-VACCINE)
            (is-eq asset-type ASSET-TYPE-EQUIPMENT)
            (is-eq asset-type ASSET-TYPE-RESEARCH)
        ) err-invalid-amount)

        (map-set synthetic-assets new-asset-id {
            name: name,
            asset-type: asset-type,
            price: initial-price,
            total-supply: u0,
            creator: tx-sender,
            active: true,
            created-at: stacks-block-height
        })

        (map-set asset-metadata new-asset-id {
            description: description,
            location: location,
            risk-score: risk-score
        })

        (ok new-asset-id)
    )
)

(define-public (mint-synthetic-asset (asset-id uint) (amount uint))
    (let
        (
            (asset-info (unwrap! (map-get? synthetic-assets asset-id) err-asset-not-found))
            (current-balance (get balance (get-user-balance tx-sender asset-id)))
            (fee (calculate-fee amount))
            (net-amount (- amount fee))
            (total-cost (* amount (get price asset-info)))
        )
        (asserts! (get active asset-info) err-asset-inactive)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update user balance
        (map-set user-balances
            { user: tx-sender, asset-id: asset-id }
            { balance: (+ current-balance net-amount) }
        )

        ;; Update asset total supply
        (map-set synthetic-assets asset-id
            (merge asset-info { total-supply: (+ (get total-supply asset-info) net-amount) })
        )

        ;; Update user total invested
        (map-set user-total-invested tx-sender
            (+ (get-user-total-invested tx-sender) total-cost)
        )

        ;; Update total value locked
        (var-set total-value-locked (+ (var-get total-value-locked) total-cost))

        ;; Mint protocol tokens
        (try! (ft-mint? pandemic-shield-token net-amount tx-sender))

        (ok net-amount)
    )
)

(define-public (burn-synthetic-asset (asset-id uint) (amount uint))
    (let
        (
            (asset-info (unwrap! (map-get? synthetic-assets asset-id) err-asset-not-found))
            (current-balance (get balance (get-user-balance tx-sender asset-id)))
            (redemption-value (* amount (get price asset-info)))
        )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update user balance
        (map-set user-balances
            { user: tx-sender, asset-id: asset-id }
            { balance: (- current-balance amount) }
        )

        ;; Update asset total supply
        (map-set synthetic-assets asset-id
            (merge asset-info { total-supply: (- (get total-supply asset-info) amount) })
        )

        ;; Update total value locked
        (var-set total-value-locked (- (var-get total-value-locked) redemption-value))

        ;; Burn protocol tokens
        (try! (ft-burn? pandemic-shield-token amount tx-sender))

        (ok redemption-value)
    )
)

(define-public (update-asset-price (asset-id uint) (new-price uint))
    (let
        (
            (asset-info (unwrap! (map-get? synthetic-assets asset-id) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get creator asset-info)) err-not-authorized)
        (asserts! (> new-price u0) err-invalid-price)

        (map-set synthetic-assets asset-id
            (merge asset-info { price: new-price })
        )

        (ok true)
    )
)

(define-public (toggle-asset-status (asset-id uint))
    (let
        (
            (asset-info (unwrap! (map-get? synthetic-assets asset-id) err-asset-not-found))
        )
        (asserts! (is-eq tx-sender (get creator asset-info)) err-not-authorized)

        (map-set synthetic-assets asset-id
            (merge asset-info { active: (not (get active asset-info)) })
        )

        (ok true)
    )
)

(define-public (transfer-asset (asset-id uint) (amount uint) (recipient principal))
    (let
        (
            (sender-balance (get balance (get-user-balance tx-sender asset-id)))
            (recipient-balance (get balance (get-user-balance recipient asset-id)))
        )
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update sender balance
        (map-set user-balances
            { user: tx-sender, asset-id: asset-id }
            { balance: (- sender-balance amount) }
        )

        ;; Update recipient balance
        (map-set user-balances
            { user: recipient, asset-id: asset-id }
            { balance: (+ recipient-balance amount) }
        )

        ;; Transfer protocol tokens
        (try! (ft-transfer? pandemic-shield-token amount tx-sender recipient))

        (ok true)
    )
)

(define-public (set-protocol-fee (new-fee-percentage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee-percentage u1000) err-invalid-amount) ;; Max 10%
        (var-set protocol-fee-percentage new-fee-percentage)
        (ok true)
    )
)

;; Vortiq - Decentralized Starship Trading Platform
;; A sophisticated blockchain-based starship manufacturing and trading hub
;; Built on Stacks for secure, transparent space commerce

;; Error Codes
(define-constant ERR-NOT-COMMANDER (err u300))
(define-constant ERR-SHIP-NOT-FOUND (err u301))
(define-constant ERR-INSUFFICIENT-CREDITS (err u302))
(define-constant ERR-INVALID-CREDITS (err u303))
(define-constant ERR-ALREADY-DOCKED (err u304))
(define-constant ERR-NOT-DOCKED (err u305))

;; Data Maps
(define-map starships
    { ship-id: uint }
    {
        manufacturer: principal,
        specifications: (string-ascii 256),
        built-at: uint,
        space-worthy: bool
    }
)

(define-map docking-bay
    { ship-id: uint }
    {
        listing-price: uint,
        commander: principal,
        docked-status: bool
    }
)

(define-map manufacturer-fleet
    { manufacturer: principal }
    { total-ships: uint }
)

;; Admin Variables
(define-data-var station-chief principal tx-sender)
(define-data-var next-ship-id uint u1)
(define-data-var docking-fee uint u30) ;; 3.0% docking fee (30 basis points)

;; Read-only Functions
(define-read-only (scan-ship (ship-id uint))
    (map-get? starships { ship-id: ship-id })
)

(define-read-only (check-docking (ship-id uint))
    (map-get? docking-bay { ship-id: ship-id })
)

(define-read-only (fleet-status (manufacturer principal))
    (default-to { total-ships: u0 }
        (map-get? manufacturer-fleet { manufacturer: manufacturer })
    )
)

(define-read-only (identify-manufacturer (ship-id uint))
    (let ((vessel (scan-ship ship-id)))
        (match vessel
            data (ok (get manufacturer data))
            (err ERR-SHIP-NOT-FOUND)
        )
    )
)

(define-read-only (get-platform-stats)
    {
        station-chief: (var-get station-chief),
        next-ship-id: (var-get next-ship-id),
        docking-fee: (var-get docking-fee)
    }
)

;; Private Functions
(define-private (is-station-chief)
    (is-eq tx-sender (var-get station-chief))
)

(define-private (calculate-docking-fee (credits uint))
    (/ (* credits (var-get docking-fee)) u1000)
)

;; Public Functions
(define-public (manufacture-ship (specifications (string-ascii 256)) (space-worthy bool))
    (let
        (
            (ship-id (var-get next-ship-id))
            (current-fleet (get total-ships (fleet-status tx-sender)))
        )
        ;; Create new starship record
        (map-set starships
            { ship-id: ship-id }
            {
                manufacturer: tx-sender,
                specifications: specifications,
                built-at: stacks-block-height,
                space-worthy: space-worthy
            }
        )
        ;; Update manufacturer fleet count
        (map-set manufacturer-fleet
            { manufacturer: tx-sender }
            { total-ships: (+ current-fleet u1) }
        )
        ;; Increment ship ID counter
        (var-set next-ship-id (+ ship-id u1))
        (ok ship-id)
    )
)

(define-public (transfer-ship (ship-id uint) (new-owner principal))
    (let ((vessel (scan-ship ship-id)))
        (match vessel
            info (if (and
                (is-eq (get manufacturer info) tx-sender)
                (get space-worthy info)
            )
                (begin
                    (map-set starships
                        { ship-id: ship-id }
                        (merge info { manufacturer: new-owner })
                    )
                    (ok true)
                )
                ERR-NOT-COMMANDER
            )
            ERR-SHIP-NOT-FOUND
        )
    )
)

(define-public (dock-for-trade (ship-id uint) (credits uint))
    (let ((vessel (scan-ship ship-id)))
        (match vessel
            info
            (if (and
                (is-eq (get manufacturer info) tx-sender)
                (> credits u0)
            )
                (begin
                    (map-set docking-bay
                        { ship-id: ship-id }
                        {
                            listing-price: credits,
                            commander: tx-sender,
                            docked-status: true
                        }
                    )
                    (ok true)
                )
                (if (not (> credits u0))
                    ERR-INVALID-CREDITS
                    ERR-NOT-COMMANDER
                )
            )
            ERR-SHIP-NOT-FOUND
        )
    )
)

(define-public (undock-ship (ship-id uint))
    (let ((dock-info (check-docking ship-id)))
        (match dock-info
            status
            (if (is-eq (get commander status) tx-sender)
                (begin
                    (map-delete docking-bay { ship-id: ship-id })
                    (ok true)
                )
                ERR-NOT-COMMANDER
            )
            ERR-NOT-DOCKED
        )
    )
)

(define-public (acquire-ship (ship-id uint))
    (let (
        (dock-data (check-docking ship-id))
        (vessel-data (scan-ship ship-id))
    )
        (match dock-data
            docking
            (match vessel-data
                ship
                (if (and
                    (get docked-status docking)
                    (is-eq (get manufacturer ship) (get commander docking))
                )
                    (let (
                        (price (get listing-price docking))
                        (seller (get commander docking))
                        (station-cut (calculate-docking-fee price))
                        (seller-payment (- price station-cut))
                    )
                        (begin
                            ;; Transfer payment to seller (minus platform fee)
                            (try! (stx-transfer? seller-payment tx-sender seller))
                            ;; Transfer platform fee to station chief
                            (try! (stx-transfer? station-cut tx-sender (var-get station-chief)))
                            ;; Transfer ship ownership to buyer
                            (map-set starships
                                { ship-id: ship-id }
                                (merge ship { manufacturer: tx-sender })
                            )
                            ;; Remove ship from docking bay
                            (map-delete docking-bay { ship-id: ship-id })
                            (ok true)
                        )
                    )
                    ERR-NOT-DOCKED
                )
                ERR-SHIP-NOT-FOUND
            )
            ERR-NOT-DOCKED
        )
    )
)

;; Administrative Functions
(define-public (update-docking-fee (new-fee uint))
    (begin
        (asserts! (is-station-chief) ERR-NOT-COMMANDER)
        (asserts! (<= new-fee u1000) ERR-INVALID-CREDITS) ;; Max 100% fee
        (var-set docking-fee new-fee)
        (ok true)
    )
)

(define-public (appoint-station-chief (new-chief principal))
    (begin
        (asserts! (is-station-chief) ERR-NOT-COMMANDER)
        (var-set station-chief new-chief)
        (ok true)
    )
)

;; Emergency Functions
(define-public (emergency-undock (ship-id uint))
    (begin
        (asserts! (is-station-chief) ERR-NOT-COMMANDER)
        (map-delete docking-bay { ship-id: ship-id })
        (ok true)
    )
)
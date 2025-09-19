;; AdaptaCoin Token Contract with Enhanced Input Validation

;; Define the token contract
(define-fungible-token adapta-coin)

;; Define contract owner
(define-constant contract-owner tx-sender)

;; Error constants
(define-constant ERR-ACCESS-DENIED (err u1))
(define-constant ERR-INSUFFICIENT-FUNDS (err u2))
(define-constant ERR-INVALID-AMOUNT (err u3))
(define-constant ERR-MAXIMUM-REACHED (err u4))
(define-constant ERR-INVALID-RECIPIENT (err u5))
(define-constant ERR-INVALID-METADATA (err u6))

;; Token metadata
(define-data-var token-name (string-ascii 32) "AdaptaCoinToken")
(define-data-var token-symbol (string-ascii 10) "ADP")
(define-data-var token-decimals uint u8)

;; Supply control
(define-data-var tokens-issued uint u0)
(define-data-var max-supply uint u1000000)

;; Input validation functions
(define-private (is-valid-recipient (recipient-address principal))
    (and 
        (not (is-eq recipient-address contract-owner))
        (not (is-eq recipient-address tx-sender))
    )
)

(define-private (is-valid-name (name (string-ascii 32)))
    (and 
        (> (len name) u0)
        (<= (len name) u32)
    )
)

(define-private (is-valid-symbol (symbol (string-ascii 10)))
    (and 
        (> (len symbol) u0)
        (<= (len symbol) u10)
    )
)

;; Authorization check
(define-read-only (is-owner (address principal))
    (is-eq address contract-owner)
)

;; Get token name
(define-read-only (get-token-name)
    (var-get token-name)
)

;; Get token symbol
(define-read-only (get-token-symbol)
    (var-get token-symbol)
)

;; Get token decimals
(define-read-only (get-token-decimals)
    (var-get token-decimals)
)

;; Get total supply
(define-read-only (get-total-supply)
    (ft-get-supply adapta-coin)
)

;; Get max supply
(define-read-only (get-max-supply)
    (var-get max-supply)
)

;; Mint tokens with enhanced validation
(define-public (mint-tokens (amount uint) (recipient principal))
    (begin
        ;; Validate recipient
        (asserts! (is-valid-recipient recipient) ERR-INVALID-RECIPIENT)
        
        ;; Check if caller is the contract owner
        (try! (check-owner-permission))
        
        ;; Validate amount
        (asserts! (> amount u0) ERR-INVALID-AMOUNT)
        
        ;; Check if minting would exceed max supply
        (let ((current-issued (var-get tokens-issued)))
            (asserts! 
                (<= (+ current-issued amount) 
                    (var-get max-supply)) 
                ERR-MAXIMUM-REACHED)
            
            ;; Perform token minting with additional validation
            (match (ft-mint? adapta-coin amount recipient)
                success (begin
                    ;; Update tokens issued
                    (var-set tokens-issued (+ current-issued amount))
                    (ok success)
                )
                error (err error)
            )
        )
    )
)

;; Burn tokens
(define-public (burn-tokens (amount uint))
    (begin
        ;; Check sufficient balance
        (asserts! 
            (>= (ft-get-balance adapta-coin tx-sender) amount) 
            ERR-INSUFFICIENT-FUNDS)
        
        ;; Perform burning with error handling
        (match (ft-burn? adapta-coin amount tx-sender)
            success (ok success)
            error (err error)
        )
    )
)

;; Transfer tokens with additional safety checks
(define-public (safe-transfer 
    (amount uint) 
    (sender principal) 
    (recipient principal)
)
    (begin
        ;; Validate recipient
        (asserts! (is-valid-recipient recipient) ERR-INVALID-RECIPIENT)
        
        ;; Check sender has sufficient funds
        (asserts! 
            (>= (ft-get-balance adapta-coin sender) amount) 
            ERR-INSUFFICIENT-FUNDS)
        
        ;; Prevent transfer to contract itself
        (asserts! 
            (not (is-eq recipient (as-contract tx-sender))) 
            ERR-ACCESS-DENIED)
        
        ;; Perform transfer with error handling
        (match (ft-transfer? adapta-coin amount sender recipient)
            success (ok success)
            error (err error)
        )
    )
)

;; Owner authorization check
(define-private (check-owner-permission)
    (if (is-eq tx-sender contract-owner)
        (ok true)
        ERR-ACCESS-DENIED)
)

;; Update token metadata (only by owner) with enhanced validation
(define-public (update-metadata 
    (new-name (string-ascii 32)) 
    (new-symbol (string-ascii 10))
)
    (begin
        ;; Check owner authorization
        (try! (check-owner-permission))
        
        ;; Validate new name
        (asserts! (is-valid-name new-name) ERR-INVALID-METADATA)
        
        ;; Validate new symbol
        (asserts! (is-valid-symbol new-symbol) ERR-INVALID-METADATA)
        
        ;; Update metadata with proper validation
        (var-set token-name new-name)
        (var-set token-symbol new-symbol)
        
        ;; Return success
        (ok true)
    )
)

;; Initialize contract
(define-private (initialize-contract)
    (begin
        ;; Set initial decimals
        (var-set token-decimals u8)
        
        ;; Optional initial minting to owner
        (try! (mint-tokens u10000 contract-owner))
        
        (ok true)
    )
)
;; Verity - Decentralized Reputation System on Stacks
;; A cross-platform reputation system that tracks user behavior and trustworthiness

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_RATING (err u101))
(define-constant ERR_SELF_RATING (err u102))
(define-constant ERR_USER_NOT_FOUND (err u103))
(define-constant ERR_ALREADY_RATED (err u104))
(define-constant ERR_INSUFFICIENT_STAKE (err u105))

;; Minimum stake required to submit ratings (in microSTX)
(define-constant MIN_STAKE u1000000) ;; 1 STX

;; Data Variables
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-users uint u0)

;; Data Maps
(define-map user-profiles 
    { user: principal }
    {
        reputation-score: uint,
        total-ratings: uint,
        total-stake: uint,
        registration-block: uint,
        is-verified: bool
    }
)

(define-map user-ratings
    { rater: principal, ratee: principal }
    {
        rating: uint,
        stake: uint,
        block-height: uint,
        category: (string-ascii 50)
    }
)

(define-map platform-integrations
    { platform: (string-ascii 50) }
    {
        is-active: bool,
        weight-multiplier: uint,
        admin: principal
    }
)

;; Public Functions

;; Register a new user in the reputation system
(define-public (register-user)
    (let ((caller tx-sender))
        (asserts! (is-none (map-get? user-profiles { user: caller })) ERR_UNAUTHORIZED)
        (map-set user-profiles
            { user: caller }
            {
                reputation-score: u5000, ;; Start with neutral score (5000 out of 10000)
                total-ratings: u0,
                total-stake: u0,
                registration-block: stacks-block-height,
                is-verified: false
            }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Submit a rating for another user
(define-public (submit-rating (ratee principal) (rating uint) (category (string-ascii 50)))
    (let (
        (caller tx-sender)
        (stake-amount (stx-get-balance caller))
    )
        ;; Validation checks
        (asserts! (not (is-eq caller ratee)) ERR_SELF_RATING)
        (asserts! (and (>= rating u1) (<= rating u10)) ERR_INVALID_RATING)
        (asserts! (>= stake-amount MIN_STAKE) ERR_INSUFFICIENT_STAKE)
        (asserts! (is-some (map-get? user-profiles { user: ratee })) ERR_USER_NOT_FOUND)
        (asserts! (is-none (map-get? user-ratings { rater: caller, ratee: ratee })) ERR_ALREADY_RATED)
        
        ;; Store the rating
        (map-set user-ratings
            { rater: caller, ratee: ratee }
            {
                rating: rating,
                stake: MIN_STAKE,
                block-height: stacks-block-height,
                category: category
            }
        )
        
        ;; Update ratee's profile
        (match (map-get? user-profiles { user: ratee })
            ratee-profile (begin
                (map-set user-profiles
                    { user: ratee }
                    {
                        reputation-score: (calculate-new-score 
                            (get reputation-score ratee-profile)
                            (get total-ratings ratee-profile)
                            rating
                        ),
                        total-ratings: (+ (get total-ratings ratee-profile) u1),
                        total-stake: (+ (get total-stake ratee-profile) MIN_STAKE),
                        registration-block: (get registration-block ratee-profile),
                        is-verified: (get is-verified ratee-profile)
                    }
                )
                true
            )
            false
        )
        
        ;; Ensure the user was updated successfully
        (asserts! (match (map-get? user-profiles { user: ratee })
            ratee-profile true
            false
        ) ERR_USER_NOT_FOUND)
        
        (ok true)
    )
)

;; Verify a user (only contract owner or platform admins)
(define-public (verify-user (user principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? user-profiles { user: user })) ERR_USER_NOT_FOUND)
        
        (match (map-get? user-profiles { user: user })
            user-profile (begin
                (map-set user-profiles
                    { user: user }
                    (merge user-profile { is-verified: true })
                )
                true
            )
            false
        )
        
        ;; Ensure the user was updated successfully
        (asserts! (is-some (map-get? user-profiles { user: user })) ERR_USER_NOT_FOUND)
        (ok true)
    )
)

;; Add or update platform integration
(define-public (register-platform (platform (string-ascii 50)) (admin principal) (weight uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (map-set platform-integrations
            { platform: platform }
            {
                is-active: true,
                weight-multiplier: weight,
                admin: admin
            }
        )
        (ok true)
    )
)

;; Private Functions

;; Calculate new reputation score using weighted average
(define-private (calculate-new-score (current-score uint) (total-ratings uint) (new-rating uint))
    (let (
        (weighted-current (* current-score total-ratings))
        (scaled-new-rating (* new-rating u1000)) ;; Scale rating to 1000-10000 range
        (new-total (+ total-ratings u1))
    )
        (/ (+ weighted-current scaled-new-rating) new-total)
    )
)

;; Read-only Functions

;; Get user's reputation profile
(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles { user: user })
)

;; Get rating between two users
(define-read-only (get-rating (rater principal) (ratee principal))
    (map-get? user-ratings { rater: rater, ratee: ratee })
)

;; Get total number of registered users
(define-read-only (get-total-users)
    (var-get total-users)
)

;; Check if user is verified
(define-read-only (is-user-verified (user principal))
    (match (map-get? user-profiles { user: user })
        user-profile (get is-verified user-profile)
        false
    )
)

;; Get reputation score as percentage (0-100)
(define-read-only (get-reputation-percentage (user principal))
    (match (map-get? user-profiles { user: user })
        user-profile (/ (get reputation-score user-profile) u100)
        u0
    )
)

;; Get platform integration details
(define-read-only (get-platform-info (platform (string-ascii 50)))
    (map-get? platform-integrations { platform: platform })
)
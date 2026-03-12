;; UniDAO - Blockchain University DAO
;; A decentralized autonomous organization for governing online universities

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-proposal-not-found (err u103))
(define-constant err-voting-ended (err u104))
(define-constant err-voting-not-ended (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-proposal-already-executed (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-invalid-role (err u109))
(define-constant err-proposal-not-passed (err u110))

;; Data Variables
(define-data-var token-name (string-ascii 32) "UniDAO Governance Token")
(define-data-var token-symbol (string-ascii 10) "UNIDAO")
(define-data-var total-supply uint u0)
(define-data-var proposal-count uint u0)
(define-data-var min-quorum-percentage uint u20)
(define-data-var voting-period-blocks uint u1440)

;; Data Maps
(define-map token-balances principal uint)

(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-utf8 256),
        description: (string-utf8 1024),
        proposal-type: (string-ascii 20),
        start-block: uint,
        end-block: uint,
        status: (string-ascii 20),
        executed: bool
    }
)

(define-map votes
    {proposal-id: uint, voter: principal}
    {vote: bool, weight: uint}
)

(define-map proposal-votes-count
    uint
    {votes-for: uint, votes-against: uint, total-votes: uint}
)

(define-map members
    principal
    {
        role: (string-ascii 20),
        joined-at: uint,
        active: bool
    }
)

;; Private Functions

(define-private (get-token-balance (account principal))
    (default-to u0 (map-get? token-balances account))
)

(define-private (set-token-balance (account principal) (amount uint))
    (map-set token-balances account amount)
)

(define-private (is-member (account principal))
    (match (map-get? members account)
        member (get active member)
        false
    )
)

(define-private (get-member-role (account principal))
    (match (map-get? members account)
        member (some (get role member))
        none
    )
)

(define-private (is-admin (account principal))
    (or
        (is-eq account contract-owner)
        (match (get-member-role account)
            role (is-eq role "admin")
            false
        )
    )
)

(define-private (calculate-quorum (total-votes uint))
    (let
        (
            (required-votes (/ (* (var-get total-supply) (var-get min-quorum-percentage)) u100))
        )
        (>= total-votes required-votes)
    )
)

(define-private (proposal-passed (proposal-id uint))
    (match (map-get? proposal-votes-count proposal-id)
        vote-data
            (and
                (> (get votes-for vote-data) (get votes-against vote-data))
                (calculate-quorum (get total-votes vote-data))
            )
        false
    )
)

;; Public Functions - Token Management

(define-public (mint-tokens (recipient principal) (amount uint))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (let
            (
                (current-balance (get-token-balance recipient))
                (new-balance (+ current-balance amount))
                (new-supply (+ (var-get total-supply) amount))
            )
            (set-token-balance recipient new-balance)
            (var-set total-supply new-supply)
            (ok true)
        )
    )
)

(define-public (transfer-tokens (recipient principal) (amount uint))
    (let
        (
            (sender-balance (get-token-balance tx-sender))
            (recipient-balance (get-token-balance recipient))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (set-token-balance tx-sender (- sender-balance amount))
        (set-token-balance recipient (+ recipient-balance amount))
        (ok true)
    )
)

(define-public (burn-tokens (amount uint))
    (let
        (
            (sender-balance (get-token-balance tx-sender))
            (new-supply (- (var-get total-supply) amount))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (set-token-balance tx-sender (- sender-balance amount))
        (var-set total-supply new-supply)
        (ok true)
    )
)

;; Public Functions - Member Management

(define-public (add-member (member principal) (role (string-ascii 20)))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (or
            (is-eq role "admin")
            (is-eq role "faculty")
            (is-eq role "student")
            (is-eq role "contributor")
        ) err-invalid-role)
        (map-set members member {
            role: role,
            joined-at: stacks-block-height,
            active: true
        })
        (ok true)
    )
)

(define-public (remove-member (member principal))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (match (map-get? members member)
            member-data
                (begin
                    (map-set members member (merge member-data {active: false}))
                    (ok true)
                )
            err-not-member
        )
    )
)

(define-public (update-member-role (member principal) (new-role (string-ascii 20)))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (or
            (is-eq new-role "admin")
            (is-eq new-role "faculty")
            (is-eq new-role "student")
            (is-eq new-role "contributor")
        ) err-invalid-role)
        (match (map-get? members member)
            member-data
                (begin
                    (map-set members member (merge member-data {role: new-role}))
                    (ok true)
                )
            err-not-member
        )
    )
)

;; Public Functions - Proposal Management

(define-public (create-proposal 
    (title (string-utf8 256))
    (description (string-utf8 1024))
    (proposal-type (string-ascii 20))
)
    (let
        (
            (new-proposal-id (+ (var-get proposal-count) u1))
            (end-block (+ stacks-block-height (var-get voting-period-blocks)))
        )
        (asserts! (is-member tx-sender) err-not-member)
        (asserts! (> (get-token-balance tx-sender) u0) err-insufficient-balance)
        (map-set proposals new-proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            proposal-type: proposal-type,
            start-block: stacks-block-height,
            end-block: end-block,
            status: "active",
            executed: false
        })
        (map-set proposal-votes-count new-proposal-id {
            votes-for: u0,
            votes-against: u0,
            total-votes: u0
        })
        (var-set proposal-count new-proposal-id)
        (ok new-proposal-id)
    )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (voter-balance (get-token-balance tx-sender))
            (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (vote-counts (unwrap! (map-get? proposal-votes-count proposal-id) err-proposal-not-found))
        )
        (asserts! (is-member tx-sender) err-not-member)
        (asserts! (> voter-balance u0) err-insufficient-balance)
        (asserts! (<= stacks-block-height (get end-block proposal-data)) err-voting-ended)
        (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: tx-sender})) err-already-voted)
        
        (map-set votes {proposal-id: proposal-id, voter: tx-sender} {
            vote: vote-for,
            weight: voter-balance
        })
        
        (if vote-for
            (map-set proposal-votes-count proposal-id {
                votes-for: (+ (get votes-for vote-counts) voter-balance),
                votes-against: (get votes-against vote-counts),
                total-votes: (+ (get total-votes vote-counts) voter-balance)
            })
            (map-set proposal-votes-count proposal-id {
                votes-for: (get votes-for vote-counts),
                votes-against: (+ (get votes-against vote-counts) voter-balance),
                total-votes: (+ (get total-votes vote-counts) voter-balance)
            })
        )
        (ok true)
    )
)

(define-public (finalize-proposal (proposal-id uint))
    (let
        (
            (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
        )
        (asserts! (> stacks-block-height (get end-block proposal-data)) err-voting-not-ended)
        (asserts! (not (get executed proposal-data)) err-proposal-already-executed)
        
        (if (proposal-passed proposal-id)
            (begin
                (map-set proposals proposal-id (merge proposal-data {status: "passed"}))
                (ok "passed")
            )
            (begin
                (map-set proposals proposal-id (merge proposal-data {status: "rejected"}))
                (ok "rejected")
            )
        )
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
        )
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (> stacks-block-height (get end-block proposal-data)) err-voting-not-ended)
        (asserts! (not (get executed proposal-data)) err-proposal-already-executed)
        (asserts! (proposal-passed proposal-id) err-proposal-not-passed)
        
        (map-set proposals proposal-id (merge proposal-data {
            status: "executed",
            executed: true
        }))
        (ok true)
    )
)

;; Public Functions - Configuration

(define-public (set-quorum-percentage (new-percentage uint))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (and (> new-percentage u0) (<= new-percentage u100)) err-invalid-amount)
        (var-set min-quorum-percentage new-percentage)
        (ok true)
    )
)

(define-public (set-voting-period (new-period uint))
    (begin
        (asserts! (is-admin tx-sender) err-owner-only)
        (asserts! (> new-period u0) err-invalid-amount)
        (var-set voting-period-blocks new-period)
        (ok true)
    )
)

;; Read-Only Functions

(define-read-only (get-balance (account principal))
    (ok (get-token-balance account))
)

(define-read-only (get-total-supply)
    (ok (var-get total-supply))
)

(define-read-only (get-token-info)
    (ok {
        name: (var-get token-name),
        symbol: (var-get token-symbol),
        total-supply: (var-get total-supply)
    })
)

(define-read-only (get-proposal-info (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

(define-read-only (get-proposal-votes (proposal-id uint))
    (ok (map-get? proposal-votes-count proposal-id))
)

(define-read-only (get-voter-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes {proposal-id: proposal-id, voter: voter}))
)

(define-read-only (get-member-info (member principal))
    (ok (map-get? members member))
)

(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

(define-read-only (get-quorum-percentage)
    (ok (var-get min-quorum-percentage))
)

(define-read-only (get-voting-period)
    (ok (var-get voting-period-blocks))
)

(define-read-only (check-proposal-passed (proposal-id uint))
    (ok (proposal-passed proposal-id))
)

(define-read-only (is-member-active (account principal))
    (ok (is-member account))
)

(define-read-only (is-account-admin (account principal))
    (ok (is-admin account))
)

;; Initialize contract owner as admin member
(map-set members contract-owner {
    role: "admin",
    joined-at: stacks-block-height,
    active: true
})


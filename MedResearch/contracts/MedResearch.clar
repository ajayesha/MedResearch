;; MedResearch - Stacks-powered platform for medical research funding
;; A decentralized platform for supporting healthcare innovation and medical research

;; Contract constants
(define-constant RESEARCH_DIRECTOR tx-sender)
(define-constant ERR_PERMISSION_DENIED (err u400))
(define-constant ERR_INVALID_DONATION (err u401))
(define-constant ERR_STUDY_NOT_FOUND (err u402))
(define-constant ERR_STUDY_CONCLUDED (err u403))
(define-constant ERR_STUDY_ONGOING (err u404))
(define-constant ERR_MILESTONE_REACHED (err u405))
(define-constant ERR_WALLET_INSUFFICIENT (err u406))
(define-constant ERR_GRANTS_DISBURSED (err u407))

;; Research facility fee (1% = 100 basis points)
(define-constant FACILITY_FEE u100)
(define-constant FEE_BASIS u10000)

;; Data variables
(define-data-var next-study-id uint u1)
(define-data-var facility-endowment uint u0)

;; Medical research study data structure
(define-map research-studies
    uint
    {
        principal-investigator: principal,
        study-title: (string-ascii 100),
        research-abstract: (string-ascii 500),
        funding-milestone: uint,
        accumulated-grants: uint,
        conclusion-block: uint,
        grants-released: bool,
        study-recruiting: bool
    }
)

;; Research donations tracking
(define-map donor-contributions
    {study-id: uint, donor: principal}
    uint
)

;; Donor roster for each study
(define-map study-donors
    uint
    (list 1000 principal)
)

;; Donor giving history
(define-map donor-records
    principal
    (list 100 {study-id: uint, donation-amount: uint, research-block: uint})
)

;; Study statistics
(define-map study-statistics
    uint
    {
        donor-base: uint,
        median-donation: uint,
        largest-donation: uint
    }
)

;; Read-only functions

;; Get research study information
(define-read-only (get-study-details (study-id uint))
    (map-get? research-studies study-id)
)

;; Get donor contribution for specific study
(define-read-only (get-donor-contribution (study-id uint) (donor principal))
    (default-to u0 (map-get? donor-contributions {study-id: study-id, donor: donor}))
)

;; Get study statistics
(define-read-only (get-study-statistics (study-id uint))
    (map-get? study-statistics study-id)
)

;; Get donor's research support history
(define-read-only (get-donor-records (donor principal))
    (default-to (list) (map-get? donor-records donor))
)

;; Get study donors
(define-read-only (get-study-donors (study-id uint))
    (default-to (list) (map-get? study-donors study-id))
)

;; Get facility endowment balance
(define-read-only (get-facility-endowment)
    (var-get facility-endowment)
)

;; Check if study is accepting donations
(define-read-only (is-study-accepting-donations (study-id uint))
    (match (map-get? research-studies study-id)
        study (and 
            (get study-recruiting study)
            (< block-height (get conclusion-block study))
            (< (get accumulated-grants study) (get funding-milestone study))
        )
        false
    )
)

;; Calculate facility fee
(define-read-only (calculate-facility-fee (amount uint))
    (/ (* amount FACILITY_FEE) FEE_BASIS)
)

;; Public functions

;; Initiate a new medical research study
(define-public (initiate-research-study 
    (study-title (string-ascii 100))
    (research-abstract (string-ascii 500))
    (funding-milestone uint)
    (research-duration uint)
)
    (let
        (
            (study-id (var-get next-study-id))
            (conclusion-block (+ block-height research-duration))
        )
        (asserts! (> funding-milestone u0) ERR_INVALID_DONATION)
        (asserts! (> research-duration u0) ERR_INVALID_DONATION)
        
        ;; Create research study
        (map-set research-studies study-id
            {
                principal-investigator: tx-sender,
                study-title: study-title,
                research-abstract: research-abstract,
                funding-milestone: funding-milestone,
                accumulated-grants: u0,
                conclusion-block: conclusion-block,
                grants-released: false,
                study-recruiting: true
            }
        )
        
        ;; Initialize study statistics
        (map-set study-statistics study-id
            {
                donor-base: u0,
                median-donation: u0,
                largest-donation: u0
            }
        )
        
        ;; Increment study ID
        (var-set next-study-id (+ study-id u1))
        
        (print {
            event: "research-study-initiated",
            study-id: study-id,
            investigator: tx-sender,
            milestone: funding-milestone,
            deadline: conclusion-block
        })
        
        (ok study-id)
    )
)

;; Donate to medical research study
(define-public (donate-to-study (study-id uint) (donation-amount uint))
    (let
        (
            (study (unwrap! (map-get? research-studies study-id) ERR_STUDY_NOT_FOUND))
            (existing-donation (get-donor-contribution study-id tx-sender))
            (facility-fee (calculate-facility-fee donation-amount))
            (net-donation (- donation-amount facility-fee))
            (new-grants (+ (get accumulated-grants study) net-donation))
            (stats (default-to {donor-base: u0, median-donation: u0, largest-donation: u0} 
                               (map-get? study-statistics study-id)))
            (is-new-donor (is-eq existing-donation u0))
            (new-donor-count (if is-new-donor (+ (get donor-base stats) u1) (get donor-base stats)))
            (total-donor-contribution (+ existing-donation donation-amount))
            (new-largest-donation (if (> total-donor-contribution (get largest-donation stats)) 
                                     total-donor-contribution 
                                     (get largest-donation stats)))
        )
        
        ;; Validations
        (asserts! (> donation-amount u0) ERR_INVALID_DONATION)
        (asserts! (is-study-accepting-donations study-id) ERR_STUDY_CONCLUDED)
        (asserts! (>= (stx-get-balance tx-sender) donation-amount) ERR_WALLET_INSUFFICIENT)
        
        ;; Transfer STX (facility fee to contract, donation to study)
        (try! (stx-transfer? facility-fee tx-sender (as-contract tx-sender)))
        
        ;; Update facility endowment
        (var-set facility-endowment (+ (var-get facility-endowment) facility-fee))
        
        ;; Update study
        (map-set research-studies study-id (merge study {accumulated-grants: new-grants}))
        
        ;; Update donation record
        (map-set donor-contributions 
            {study-id: study-id, donor: tx-sender} 
            total-donor-contribution
        )
        
        ;; Update study statistics
        (map-set study-statistics study-id
            {
                donor-base: new-donor-count,
                median-donation: (if (> new-donor-count u0) (/ new-grants new-donor-count) u0),
                largest-donation: new-largest-donation
            }
        )
        
        ;; Add donor to study donors list (if new donor)
        (if is-new-donor
            (let ((current-donors (get-study-donors study-id)))
                (map-set study-donors study-id 
                    (unwrap! (as-max-len? (append current-donors tx-sender) u1000) ERR_INVALID_DONATION))
            )
            true
        )
        
        ;; Update donor records
        (let
            (
                (donor-history (get-donor-records tx-sender))
                (new-record {study-id: study-id, donation-amount: donation-amount, research-block: block-height})
            )
            (map-set donor-records tx-sender
                (unwrap! (as-max-len? (append donor-history new-record) u100) ERR_INVALID_DONATION))
        )
        
        (print {
            event: "study-donation-received",
            study-id: study-id,
            donor: tx-sender,
            donation: donation-amount,
            net-amount: net-donation,
            facility-fee: facility-fee,
            total-grants: new-grants
        })
        
        (ok true)
    )
)

;; Release research grants (investigator only)
(define-public (release-research-grants (study-id uint))
    (let
        (
            (study (unwrap! (map-get? research-studies study-id) ERR_STUDY_NOT_FOUND))
            (grant-amount (get accumulated-grants study))
        )
        
        ;; Validations
        (asserts! (is-eq tx-sender (get principal-investigator study)) ERR_PERMISSION_DENIED)
        (asserts! (>= block-height (get conclusion-block study)) ERR_STUDY_ONGOING)
        (asserts! (not (get grants-released study)) ERR_GRANTS_DISBURSED)
        (asserts! (> grant-amount u0) ERR_WALLET_INSUFFICIENT)
        
        ;; Mark as released
        (map-set research-studies study-id (merge study {grants-released: true}))
        
        ;; Transfer grants to investigator
        (try! (as-contract (stx-transfer? grant-amount tx-sender (get principal-investigator study))))
        
        (print {
            event: "research-grants-released",
            study-id: study-id,
            investigator: (get principal-investigator study),
            amount: grant-amount
        })
        
        (ok grant-amount)
    )
)

;; Halt study recruitment (investigator only)
(define-public (halt-study-recruitment (study-id uint))
    (let
        (
            (study (unwrap! (map-get? research-studies study-id) ERR_STUDY_NOT_FOUND))
        )
        
        (asserts! (is-eq tx-sender (get principal-investigator study)) ERR_PERMISSION_DENIED)
        
        (map-set research-studies study-id (merge study {study-recruiting: false}))
        
        (print {
            event: "study-recruitment-halted",
            study-id: study-id,
            investigator: tx-sender
        })
        
        (ok true)
    )
)

;; Withdraw facility fees (director only)
(define-public (withdraw-facility-fees)
    (let
        (
            (endowment-balance (var-get facility-endowment))
        )
        
        (asserts! (is-eq tx-sender RESEARCH_DIRECTOR) ERR_PERMISSION_DENIED)
        (asserts! (> endowment-balance u0) ERR_WALLET_INSUFFICIENT)
        
        (var-set facility-endowment u0)
        (try! (as-contract (stx-transfer? endowment-balance tx-sender RESEARCH_DIRECTOR)))
        
        (print {
            event: "facility-fees-withdrawn",
            amount: endowment-balance,
            director: RESEARCH_DIRECTOR
        })
        
        (ok endowment-balance)
    )
)

;; Emergency study termination (director only)
(define-public (emergency-terminate-study (study-id uint))
    (let
        (
            (study (unwrap! (map-get? research-studies study-id) ERR_STUDY_NOT_FOUND))
        )
        
        (asserts! (is-eq tx-sender RESEARCH_DIRECTOR) ERR_PERMISSION_DENIED)
        
        (map-set research-studies study-id (merge study {study-recruiting: false}))
        
        (print {
            event: "emergency-termination",
            study-id: study-id,
            director: tx-sender
        })
        
        (ok true)
    )
)
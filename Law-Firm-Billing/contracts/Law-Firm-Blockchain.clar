;; Legal Services Management Platform Smart Contract
;; A decentralized blockchain system for comprehensive legal practice operations.
;; Manages client portfolios, attorney credentials, case workflows, automated time-based billing,
;; invoice generation with automated payment processing, platform fee distribution, and retainer fund management.
;; Provides transparent, immutable record-keeping for all legal service transactions and client-attorney interactions.

;; Contract administrator address
(define-constant contract-administrator tx-sender)

;; Access control error codes
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-NOT-CONTRACT-ADMINISTRATOR (err u101))

;; Entity existence and status error codes
(define-constant ERR-CLIENT-NOT-FOUND (err u200))
(define-constant ERR-CLIENT-ALREADY-EXISTS (err u201))
(define-constant ERR-CLIENT-ACCOUNT-INACTIVE (err u202))
(define-constant ERR-ATTORNEY-NOT-FOUND (err u203))
(define-constant ERR-ATTORNEY-ALREADY-EXISTS (err u204))
(define-constant ERR-ATTORNEY-ACCOUNT-INACTIVE (err u205))
(define-constant ERR-CASE-NOT-FOUND (err u206))
(define-constant ERR-CASE-ALREADY-EXISTS (err u207))
(define-constant ERR-CASE-ALREADY-CLOSED (err u208))

;; Financial operation error codes
(define-constant ERR-INVALID-PAYMENT-AMOUNT (err u300))
(define-constant ERR-INVALID-HOURLY-RATE (err u301))
(define-constant ERR-PAYMENT-AMOUNT-INSUFFICIENT (err u302))
(define-constant ERR-INVOICE-NOT-FOUND (err u303))
(define-constant ERR-INVOICE-ALREADY-PAID (err u304))
(define-constant ERR-INVOICE-ALREADY-CANCELLED (err u305))
(define-constant ERR-PAYMENT-PAST-DUE (err u306))
(define-constant ERR-INVALID-PLATFORM-FEE (err u307))
(define-constant ERR-INVALID-RETAINER-AMOUNT (err u308))
(define-constant ERR-INSUFFICIENT-ACCOUNT-BALANCE (err u309))

;; Time tracking validation error codes
(define-constant ERR-TIME-ENTRY-NOT-FOUND (err u400))
(define-constant ERR-INVALID-TIME-DURATION (err u401))
(define-constant ERR-TIME-ALREADY-INVOICED (err u402))
(define-constant ERR-INVALID-BILLABLE-STATUS (err u403))

;; Input validation error codes
(define-constant ERR-INVALID-EMAIL-FORMAT (err u500))
(define-constant ERR-INVALID-NAME-LENGTH (err u501))
(define-constant ERR-INVALID-SPECIALIZATION-FORMAT (err u502))
(define-constant ERR-INVALID-CASE-TITLE (err u503))
(define-constant ERR-INVALID-DESCRIPTION-LENGTH (err u504))
(define-constant ERR-INVALID-STATUS-VALUE (err u505))
(define-constant ERR-INVALID-DUE-DATE (err u506))
(define-constant ERR-INVALID-PRINCIPAL-ADDRESS (err u507))
(define-constant ERR-REQUIRED-FIELD-MISSING (err u508))

;; Billing rate boundary constants
(define-constant minimum-hourly-rate-usd u50)
(define-constant maximum-hourly-rate-usd u10000)
(define-constant minimum-billable-minutes u1)
(define-constant maximum-daily-minutes u1440)
(define-constant default-platform-fee-percentage u5)
(define-constant maximum-platform-fee-percentage u20)

;; Mathematical calculation constants
(define-constant minutes-in-one-hour u60)
(define-constant percentage-calculation-base u100)
(define-constant decimal-precision-multiplier u100)
(define-constant time-billing-calculation-divisor u6000)

;; Sequential identifier counters for all entities
(define-data-var next-available-client-id uint u1)
(define-data-var next-available-attorney-id uint u1)
(define-data-var next-available-time-entry-id uint u1)
(define-data-var next-available-invoice-id uint u1)
(define-data-var next-available-case-id uint u1)
(define-data-var next-available-payment-id uint u1)
(define-data-var current-platform-fee-rate uint default-platform-fee-percentage)

;; Client account records with registration and balance tracking
(define-map client-accounts 
    uint 
    {
        full-name: (string-ascii 100),
        wallet-address: principal,
        account-active-status: bool,
        registration-block-height: uint,
        account-balance: uint
    }
)

;; Attorney professional profiles with rate and earnings tracking
(define-map attorney-profiles 
    uint 
    {
        full-name: (string-ascii 100),
        wallet-address: principal,
        billing-rate-per-hour: uint,
        legal-specialization: (string-ascii 50),
        profile-active-status: bool,
        registration-block-height: uint,
        cumulative-earnings: uint
    }
)

;; Legal case records linking clients and attorneys
(define-map legal-cases
    uint
    {
        assigned-client-id: uint,
        assigned-attorney-id: uint,
        case-title: (string-ascii 200),
        case-description: (string-ascii 500),
        current-status: (string-ascii 20),
        creation-block-height: uint,
        last-update-block-height: uint,
        total-amount-billed: uint
    }
)

;; Time tracking entries for billable attorney work
(define-map billable-time-entries 
    uint 
    {
        related-case-id: uint,
        performing-attorney-id: uint,
        billing-client-id: uint,
        work-description: (string-ascii 500),
        duration-in-minutes: uint,
        applied-hourly-rate: uint,
        calculated-amount: uint,
        entry-block-height: uint,
        is-billable-work: bool,
        has-been-invoiced: bool
    }
)

;; Invoice records for service billing
(define-map service-invoices 
    uint 
    {
        billed-client-id: uint,
        billing-attorney-id: uint,
        associated-case-id: uint,
        invoice-total-amount: uint,
        amount-paid-to-date: uint,
        payment-status: (string-ascii 20),
        due-date-block-height: uint,
        invoice-creation-block-height: uint,
        payment-completion-block-height: (optional uint)
    }
)

;; Payment transaction records with fee distribution
(define-map payment-transactions
    uint
    {
        paid-invoice-id: uint,
        paying-client-id: uint,
        receiving-attorney-id: uint,
        gross-payment-amount: uint,
        platform-service-fee: uint,
        attorney-net-amount: uint,
        transaction-block-height: uint
    }
)

;; Retainer agreements between clients and attorneys
(define-map client-retainer-agreements
    { client-id: uint, attorney-id: uint }
    {
        initial-deposit-amount: uint,
        remaining-balance: uint,
        agreement-active-status: bool,
        agreement-creation-block-height: uint
    }
)

;; Retrieve client account information by unique identifier
(define-read-only (get-client-account (client-id uint))
    (map-get? client-accounts client-id)
)

;; Retrieve attorney profile information by unique identifier
(define-read-only (get-attorney-profile (attorney-id uint))
    (map-get? attorney-profiles attorney-id)
)

;; Retrieve legal case information by unique identifier
(define-read-only (get-legal-case (case-id uint))
    (map-get? legal-cases case-id)
)

;; Retrieve billable time entry by unique identifier
(define-read-only (get-time-entry (entry-id uint))
    (map-get? billable-time-entries entry-id)
)

;; Retrieve service invoice by unique identifier
(define-read-only (get-service-invoice (invoice-id uint))
    (map-get? service-invoices invoice-id)
)

;; Retrieve current platform fee percentage rate
(define-read-only (get-current-platform-fee)
    (var-get current-platform-fee-rate)
)

;; Calculate billable amount from work duration and hourly rate using precision arithmetic
(define-read-only (calculate-billable-amount (work-minutes uint) (hourly-rate uint))
    (let ((minutes-with-decimal-precision (* work-minutes decimal-precision-multiplier)))
        (/ (* minutes-with-decimal-precision hourly-rate) time-billing-calculation-divisor)
    )
)

;; Retrieve retainer agreement details between client and attorney
(define-read-only (get-retainer-agreement (client-id uint) (attorney-id uint))
    (map-get? client-retainer-agreements { 
        client-id: client-id, 
        attorney-id: attorney-id 
    })
)

;; Verify if client account is currently active
(define-read-only (is-client-account-active (client-id uint))
    (match (get-client-account client-id)
        client-data (get account-active-status client-data)
        false
    )
)

;; Verify if attorney profile is currently active
(define-read-only (is-attorney-profile-active (attorney-id uint))
    (match (get-attorney-profile attorney-id)
        attorney-data (get profile-active-status attorney-data)
        false
    )
)

;; Retrieve payment transaction details by unique identifier
(define-read-only (get-payment-transaction (payment-id uint))
    (map-get? payment-transactions payment-id)
)

;; Retrieve comprehensive platform statistics and metrics
(define-read-only (get-platform-statistics)
    {
        total-registered-clients: (- (var-get next-available-client-id) u1),
        total-registered-attorneys: (- (var-get next-available-attorney-id) u1),
        total-active-cases: (- (var-get next-available-case-id) u1),
        total-generated-invoices: (- (var-get next-available-invoice-id) u1),
        total-time-entries: (- (var-get next-available-time-entry-id) u1),
        total-processed-payments: (- (var-get next-available-payment-id) u1),
        current-platform-fee: (var-get current-platform-fee-rate)
    }
)

;; Check if invoice has exceeded its due date
(define-read-only (is-invoice-past-due (invoice-id uint))
    (match (get-service-invoice invoice-id)
        invoice-data (and 
                        (is-eq (get payment-status invoice-data) "pending")
                        (< (get due-date-block-height invoice-data) block-height))
        false
    )
)

;; Get remaining balance in retainer agreement
(define-read-only (get-available-retainer-balance (client-id uint) (attorney-id uint))
    (match (get-retainer-agreement client-id attorney-id)
        retainer-data (get remaining-balance retainer-data)
        u0
    )
)

;; Get cumulative earnings for specific attorney
(define-read-only (get-attorney-lifetime-earnings (attorney-id uint))
    (match (get-attorney-profile attorney-id)
        attorney-data (get cumulative-earnings attorney-data)
        u0
    )
)

;; Get billing status and calculated amount for time entry
(define-read-only (get-time-entry-billing-details (time-id uint))
    (match (get-time-entry time-id)
        time-data {
            is-billable: (get is-billable-work time-data),
            is-invoiced: (get has-been-invoiced time-data),
            bill-amount: (get calculated-amount time-data)
        }
        {
            is-billable: false,
            is-invoiced: false,
            bill-amount: u0
        }
    )
)

;; Validate hourly rate falls within acceptable business range
(define-private (is-valid-hourly-rate (rate uint))
    (and (>= rate minimum-hourly-rate-usd) 
         (<= rate maximum-hourly-rate-usd))
)

;; Validate time duration is within acceptable daily limits
(define-private (is-valid-time-duration (minutes uint))
    (and (>= minutes minimum-billable-minutes) 
         (<= minutes maximum-daily-minutes))
)

;; Validate name meets minimum and maximum length requirements
(define-private (is-valid-name-format (name (string-ascii 100)))
    (and (> (len name) u1) 
         (< (len name) u100))
)

;; Validate legal specialization field meets length requirements
(define-private (is-valid-specialization-field (specialization (string-ascii 50)))
    (and (> (len specialization) u1) 
         (< (len specialization) u50))
)

;; Validate case title meets length requirements
(define-private (is-valid-case-title-format (title (string-ascii 200)))
    (and (> (len title) u1) 
         (< (len title) u200))
)

;; Validate description meets length requirements
(define-private (is-valid-description-format (description (string-ascii 500)))
    (and (> (len description) u1) 
         (< (len description) u500))
)

;; Validate principal address is not the zero address
(define-private (is-valid-principal-address (address principal))
    (not (is-eq address 'SP000000000000000000002Q6VF78))
)

;; Verify if transaction sender is contract administrator
(define-private (is-contract-administrator)
    (is-eq tx-sender contract-administrator)
)

;; Validate case status matches allowed values
(define-private (is-valid-case-status (status (string-ascii 20)))
    (or (is-eq status "active") 
        (or (is-eq status "closed") 
            (is-eq status "pending")))
)

;; Validate invoice status matches allowed values
(define-private (is-valid-invoice-status (status (string-ascii 20)))
    (or (is-eq status "pending") 
        (or (is-eq status "paid") 
            (or (is-eq status "overdue") 
                (is-eq status "cancelled"))))
)

;; Validate case identifier is within allocated range
(define-private (is-valid-case-identifier (case-id uint))
    (and (>= case-id u1) 
         (< case-id (var-get next-available-case-id)))
)

;; Validate client identifier is within allocated range
(define-private (is-valid-client-identifier (client-id uint))
    (and (>= client-id u1) 
         (< client-id (var-get next-available-client-id)))
)

;; Validate attorney identifier is within allocated range
(define-private (is-valid-attorney-identifier (attorney-id uint))
    (and (>= attorney-id u1) 
         (< attorney-id (var-get next-available-attorney-id)))
)

;; Register new client account in the platform system
(define-public (register-new-client 
    (client-full-name (string-ascii 100)) 
    (client-wallet-address principal))
    (let ((new-client-id (var-get next-available-client-id)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-name-format client-full-name) ERR-INVALID-NAME-LENGTH)
        (asserts! (is-valid-principal-address client-wallet-address) ERR-INVALID-PRINCIPAL-ADDRESS)
        (asserts! (is-none (map-get? client-accounts new-client-id)) ERR-CLIENT-ALREADY-EXISTS)
        
        (map-set client-accounts new-client-id {
            full-name: client-full-name,
            wallet-address: client-wallet-address,
            account-active-status: true,
            registration-block-height: block-height,
            account-balance: u0
        })
        
        (var-set next-available-client-id (+ new-client-id u1))
        (ok new-client-id)
    )
)

;; Register new attorney profile with billing rate and specialization
(define-public (register-new-attorney 
    (attorney-full-name (string-ascii 100)) 
    (attorney-wallet-address principal) 
    (hourly-billing-rate uint) 
    (legal-specialization (string-ascii 50)))
    (let ((new-attorney-id (var-get next-available-attorney-id)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-name-format attorney-full-name) ERR-INVALID-NAME-LENGTH)
        (asserts! (is-valid-principal-address attorney-wallet-address) ERR-INVALID-PRINCIPAL-ADDRESS)
        (asserts! (is-valid-specialization-field legal-specialization) ERR-INVALID-SPECIALIZATION-FORMAT)
        (asserts! (is-valid-hourly-rate hourly-billing-rate) ERR-INVALID-HOURLY-RATE)
        (asserts! (is-none (map-get? attorney-profiles new-attorney-id)) ERR-ATTORNEY-ALREADY-EXISTS)
        
        (map-set attorney-profiles new-attorney-id {
            full-name: attorney-full-name,
            wallet-address: attorney-wallet-address,
            billing-rate-per-hour: hourly-billing-rate,
            legal-specialization: legal-specialization,
            profile-active-status: true,
            registration-block-height: block-height,
            cumulative-earnings: u0
        })
        
        (var-set next-available-attorney-id (+ new-attorney-id u1))
        (ok new-attorney-id)
    )
)

;; Create new legal case linking client and attorney
(define-public (create-new-case 
    (client-id uint) 
    (attorney-id uint) 
    (case-title (string-ascii 200)) 
    (case-description (string-ascii 500)))
    (let ((new-case-id (var-get next-available-case-id)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client-account client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney-profile attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (is-client-account-active client-id) ERR-CLIENT-ACCOUNT-INACTIVE)
        (asserts! (is-attorney-profile-active attorney-id) ERR-ATTORNEY-ACCOUNT-INACTIVE)
        (asserts! (is-valid-case-title-format case-title) ERR-INVALID-CASE-TITLE)
        (asserts! (is-valid-description-format case-description) ERR-INVALID-DESCRIPTION-LENGTH)
        
        (map-set legal-cases new-case-id {
            assigned-client-id: client-id,
            assigned-attorney-id: attorney-id,
            case-title: case-title,
            case-description: case-description,
            current-status: "active",
            creation-block-height: block-height,
            last-update-block-height: block-height,
            total-amount-billed: u0
        })
        
        (var-set next-available-case-id (+ new-case-id u1))
        (ok new-case-id)
    )
)

;; Record billable time entry for attorney work on case
(define-public (record-billable-time 
    (case-id uint) 
    (attorney-id uint) 
    (work-description (string-ascii 500)) 
    (work-duration-minutes uint) 
    (is-billable bool))
    (let ((new-time-entry-id (var-get next-available-time-entry-id))
          (case-details (unwrap! (get-legal-case case-id) ERR-CASE-NOT-FOUND))
          (attorney-details (unwrap! (get-attorney-profile attorney-id) ERR-ATTORNEY-NOT-FOUND))
          (client-id (get assigned-client-id case-details))
          (hourly-rate (get billing-rate-per-hour attorney-details))
          (calculated-bill-amount (calculate-billable-amount work-duration-minutes hourly-rate)))
        
        (asserts! (or (is-contract-administrator) 
                      (is-eq tx-sender (get wallet-address attorney-details))) 
                  ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-time-duration work-duration-minutes) ERR-INVALID-TIME-DURATION)
        (asserts! (is-valid-description-format work-description) ERR-INVALID-DESCRIPTION-LENGTH)
        (asserts! (is-eq (get assigned-attorney-id case-details) attorney-id) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (is-eq (get current-status case-details) "closed")) ERR-CASE-ALREADY-CLOSED)
        
        (map-set billable-time-entries new-time-entry-id {
            related-case-id: case-id,
            performing-attorney-id: attorney-id,
            billing-client-id: client-id,
            work-description: work-description,
            duration-in-minutes: work-duration-minutes,
            applied-hourly-rate: hourly-rate,
            calculated-amount: calculated-bill-amount,
            entry-block-height: block-height,
            is-billable-work: is-billable,
            has-been-invoiced: false
        })
        
        (var-set next-available-time-entry-id (+ new-time-entry-id u1))
        (ok new-time-entry-id)
    )
)

;; Generate service invoice for client billing
(define-public (create-service-invoice 
    (client-id uint) 
    (attorney-id uint) 
    (case-id uint) 
    (invoice-total uint)
    (due-in-blocks uint))
    (let ((new-invoice-id (var-get next-available-invoice-id))
          (invoice-due-date (+ block-height due-in-blocks)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-some (get-client-account client-id)) ERR-CLIENT-NOT-FOUND)
        (asserts! (is-some (get-attorney-profile attorney-id)) ERR-ATTORNEY-NOT-FOUND)
        (asserts! (is-some (get-legal-case case-id)) ERR-CASE-NOT-FOUND)
        (asserts! (> due-in-blocks u0) ERR-INVALID-DUE-DATE)
        (asserts! (> invoice-total u0) ERR-INVALID-PAYMENT-AMOUNT)
        
        (map-set service-invoices new-invoice-id {
            billed-client-id: client-id,
            billing-attorney-id: attorney-id,
            associated-case-id: case-id,
            invoice-total-amount: invoice-total,
            amount-paid-to-date: u0,
            payment-status: "pending",
            due-date-block-height: invoice-due-date,
            invoice-creation-block-height: block-height,
            payment-completion-block-height: none
        })
        
        (var-set next-available-invoice-id (+ new-invoice-id u1))
        (ok new-invoice-id)
    )
)

;; Process invoice payment with automatic platform fee distribution
(define-public (process-invoice-payment (invoice-id uint) (payment-amount uint))
    (let ((invoice-details (unwrap! (get-service-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
          (client-details (unwrap! (get-client-account (get billed-client-id invoice-details)) 
                                        ERR-CLIENT-NOT-FOUND))
          (attorney-details (unwrap! (get-attorney-profile (get billing-attorney-id invoice-details))
                                       ERR-ATTORNEY-NOT-FOUND))
          (invoice-total (get invoice-total-amount invoice-details))
          (platform-fee (/ (* invoice-total (var-get current-platform-fee-rate)) 
                                   percentage-calculation-base))
          (attorney-net-payment (- invoice-total platform-fee))
          (new-payment-id (var-get next-available-payment-id)))
        
        (asserts! (is-eq tx-sender (get wallet-address client-details)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get payment-status invoice-details) "pending") ERR-INVOICE-ALREADY-PAID)
        (asserts! (>= payment-amount invoice-total) ERR-PAYMENT-AMOUNT-INSUFFICIENT)
        
        (try! (stx-transfer? attorney-net-payment tx-sender (get wallet-address attorney-details)))
        (try! (stx-transfer? platform-fee tx-sender contract-administrator))
        
        (map-set payment-transactions new-payment-id {
            paid-invoice-id: invoice-id,
            paying-client-id: (get billed-client-id invoice-details),
            receiving-attorney-id: (get billing-attorney-id invoice-details),
            gross-payment-amount: invoice-total,
            platform-service-fee: platform-fee,
            attorney-net-amount: attorney-net-payment,
            transaction-block-height: block-height
        })
        
        (map-set service-invoices invoice-id (merge invoice-details {
            amount-paid-to-date: invoice-total,
            payment-status: "paid",
            payment-completion-block-height: (some block-height)
        }))
        
        (map-set attorney-profiles (get billing-attorney-id invoice-details) 
                 (merge attorney-details { 
                     cumulative-earnings: (+ (get cumulative-earnings attorney-details) attorney-net-payment)
                 }))
        
        (var-set next-available-payment-id (+ new-payment-id u1))
        (ok true)
    )
)

;; Establish retainer agreement with initial deposit
(define-public (establish-retainer-agreement 
    (client-id uint) 
    (attorney-id uint) 
    (initial-deposit-amount uint))
    (let ((client-details (unwrap! (get-client-account client-id) ERR-CLIENT-NOT-FOUND))
          (attorney-details (unwrap! (get-attorney-profile attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (is-eq tx-sender (get wallet-address client-details)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-client-account-active client-id) ERR-CLIENT-ACCOUNT-INACTIVE)
        (asserts! (is-attorney-profile-active attorney-id) ERR-ATTORNEY-ACCOUNT-INACTIVE)
        (asserts! (> initial-deposit-amount u0) ERR-INVALID-RETAINER-AMOUNT)
        
        (try! (stx-transfer? initial-deposit-amount tx-sender (as-contract tx-sender)))
        
        (map-set client-retainer-agreements 
            { client-id: client-id, attorney-id: attorney-id }
            {
                initial-deposit-amount: initial-deposit-amount,
                remaining-balance: initial-deposit-amount,
                agreement-active-status: true,
                agreement-creation-block-height: block-height
            }
        )
        (ok true)
    )
)

;; Deduct payment from retainer account balance
(define-public (deduct-from-retainer 
    (client-id uint) 
    (attorney-id uint) 
    (deduction-amount uint))
    (let ((retainer-details (unwrap! (get-retainer-agreement client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (current-balance (get remaining-balance retainer-details)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (>= current-balance deduction-amount) ERR-INSUFFICIENT-ACCOUNT-BALANCE)
        (asserts! (get agreement-active-status retainer-details) ERR-CLIENT-ACCOUNT-INACTIVE)
        
        (try! (as-contract (stx-transfer? deduction-amount tx-sender 
                                         (get wallet-address (unwrap! (get-attorney-profile attorney-id) 
                                                                      ERR-ATTORNEY-NOT-FOUND)))))
        
        (map-set client-retainer-agreements 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-details { 
                remaining-balance: (- current-balance deduction-amount)
            }))
        (ok true)
    )
)

;; Update case status to reflect current state
(define-public (update-case-current-status (case-id uint) (new-status (string-ascii 20)))
    (let ((case-details (unwrap! (get-legal-case case-id) ERR-CASE-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-case-identifier case-id) ERR-CASE-NOT-FOUND)
        (asserts! (is-valid-case-status new-status) ERR-INVALID-STATUS-VALUE)
        
        (map-set legal-cases case-id 
                 (merge case-details { 
                     current-status: new-status,
                     last-update-block-height: block-height 
                 }))
        (ok true)
    )
)

;; Update attorney billing rate per hour
(define-public (update-attorney-billing-rate (attorney-id uint) (new-hourly-rate uint))
    (let ((attorney-details (unwrap! (get-attorney-profile attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (or (is-contract-administrator) 
                      (is-eq tx-sender (get wallet-address attorney-details))) 
                  ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-hourly-rate new-hourly-rate) ERR-INVALID-HOURLY-RATE)
        
        (map-set attorney-profiles attorney-id 
                 (merge attorney-details { billing-rate-per-hour: new-hourly-rate }))
        (ok true)
    )
)

;; Mark invoice as overdue when past due date
(define-public (mark-invoice-as-overdue (invoice-id uint))
    (let ((invoice-details (unwrap! (get-service-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get payment-status invoice-details) "pending") ERR-INVALID-STATUS-VALUE)
        (asserts! (< (get due-date-block-height invoice-details) block-height) ERR-INVALID-DUE-DATE)
        
        (map-set service-invoices invoice-id 
                 (merge invoice-details { payment-status: "overdue" }))
        (ok true)
    )
)

;; Update platform fee percentage for all future transactions
(define-public (update-platform-fee-rate (new-fee-percentage uint))
    (begin
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (<= new-fee-percentage maximum-platform-fee-percentage) ERR-INVALID-PLATFORM-FEE)
        (asserts! (>= new-fee-percentage u0) ERR-INVALID-PLATFORM-FEE)
        
        (var-set current-platform-fee-rate new-fee-percentage)
        (ok true)
    )
)

;; Withdraw accumulated earnings from attorney account
(define-public (withdraw-attorney-earnings (attorney-id uint) (withdrawal-amount uint))
    (let ((attorney-details (unwrap! (get-attorney-profile attorney-id) ERR-ATTORNEY-NOT-FOUND))
          (available-earnings (get cumulative-earnings attorney-details)))
        (asserts! (is-eq tx-sender (get wallet-address attorney-details)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (>= available-earnings withdrawal-amount) ERR-INSUFFICIENT-ACCOUNT-BALANCE)
        (asserts! (> withdrawal-amount u0) ERR-INVALID-PAYMENT-AMOUNT)
        
        (try! (as-contract (stx-transfer? withdrawal-amount tx-sender (get wallet-address attorney-details))))
        
        (map-set attorney-profiles attorney-id 
                 (merge attorney-details { 
                     cumulative-earnings: (- available-earnings withdrawal-amount)
                 }))
        (ok true)
    )
)

;; Deactivate client account to prevent new transactions
(define-public (deactivate-client-account (client-id uint))
    (let ((client-details (unwrap! (get-client-account client-id) ERR-CLIENT-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-client-identifier client-id) ERR-CLIENT-NOT-FOUND)
        
        (map-set client-accounts client-id 
                 (merge client-details { account-active-status: false }))
        (ok true)
    )
)

;; Deactivate attorney profile to prevent new transactions
(define-public (deactivate-attorney-profile (attorney-id uint))
    (let ((attorney-details (unwrap! (get-attorney-profile attorney-id) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-attorney-identifier attorney-id) ERR-ATTORNEY-NOT-FOUND)
        
        (map-set attorney-profiles attorney-id 
                 (merge attorney-details { profile-active-status: false }))
        (ok true)
    )
)

;; Mark multiple time entries as invoiced in batch operation
(define-public (mark-time-entries-as-invoiced (time-entry-ids (list 50 uint)) (invoice-id uint))
    (let ((invoice-details (unwrap! (get-service-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get payment-status invoice-details) "pending") ERR-INVOICE-ALREADY-PAID)
        
        (fold process-single-time-entry-invoice time-entry-ids (ok true))
    )
)

;; Helper function to mark individual time entry as invoiced
(define-private (process-single-time-entry-invoice (time-entry-id uint) (previous-result (response bool uint)))
    (match previous-result
        success (match (get-time-entry time-entry-id)
                    time-data (if (get has-been-invoiced time-data)
                                        ERR-TIME-ALREADY-INVOICED
                                        (begin
                                            (map-set billable-time-entries time-entry-id 
                                                     (merge time-data { has-been-invoiced: true }))
                                            (ok true)
                                        ))
                    ERR-TIME-ENTRY-NOT-FOUND
                )
        error-code previous-result
    )
)

;; Add additional funds to existing retainer agreement
(define-public (add-funds-to-retainer 
    (client-id uint) 
    (attorney-id uint) 
    (additional-amount uint))
    (let ((client-details (unwrap! (get-client-account client-id) ERR-CLIENT-NOT-FOUND))
          (retainer-details (unwrap! (get-retainer-agreement client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (current-balance (get remaining-balance retainer-details)))
        (asserts! (is-eq tx-sender (get wallet-address client-details)) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> additional-amount u0) ERR-INVALID-PAYMENT-AMOUNT)
        (asserts! (get agreement-active-status retainer-details) ERR-CLIENT-ACCOUNT-INACTIVE)
        
        (try! (stx-transfer? additional-amount tx-sender (as-contract tx-sender)))
        
        (map-set client-retainer-agreements 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-details { 
                remaining-balance: (+ current-balance additional-amount)
            }))
        (ok true)
    )
)

;; Increment total billed amount for case tracking
(define-public (increment-case-billing-total (case-id uint) (additional-amount uint))
    (let ((case-details (unwrap! (get-legal-case case-id) ERR-CASE-NOT-FOUND))
          (current-billing-total (get total-amount-billed case-details)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-case-identifier case-id) ERR-CASE-NOT-FOUND)
        (asserts! (> additional-amount u0) ERR-INVALID-PAYMENT-AMOUNT)
        
        (map-set legal-cases case-id 
                 (merge case-details { 
                     total-amount-billed: (+ current-billing-total additional-amount),
                     last-update-block-height: block-height
                 }))
        (ok true)
    )
)

;; Cancel pending invoice to prevent payment processing
(define-public (cancel-pending-invoice (invoice-id uint))
    (let ((invoice-details (unwrap! (get-service-invoice invoice-id) ERR-INVOICE-NOT-FOUND)))
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-eq (get payment-status invoice-details) "pending") ERR-INVOICE-ALREADY-PAID)
        
        (map-set service-invoices invoice-id 
                 (merge invoice-details { payment-status: "cancelled" }))
        (ok true)
    )
)

;; Terminate retainer agreement and refund remaining balance
(define-public (terminate-retainer-agreement 
    (client-id uint) 
    (attorney-id uint))
    (let ((retainer-details (unwrap! (get-retainer-agreement client-id attorney-id) 
                                      ERR-CLIENT-NOT-FOUND))
          (remaining-balance (get remaining-balance retainer-details))
          (client-details (unwrap! (get-client-account client-id) ERR-CLIENT-NOT-FOUND)))
        (asserts! (or (is-contract-administrator)
                      (is-eq tx-sender (get wallet-address client-details))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (get agreement-active-status retainer-details) ERR-CLIENT-ACCOUNT-INACTIVE)
        
        (if (> remaining-balance u0)
            (try! (as-contract (stx-transfer? remaining-balance tx-sender (get wallet-address client-details))))
            true
        )
        
        (map-set client-retainer-agreements 
            { client-id: client-id, attorney-id: attorney-id }
            (merge retainer-details { 
                agreement-active-status: false,
                remaining-balance: u0
            }))
        (ok true)
    )
)

;; Update work description for unbilled time entry
(define-public (update-time-entry-description (time-entry-id uint) (updated-description (string-ascii 500)))
    (let ((time-entry-details (unwrap! (get-time-entry time-entry-id) ERR-TIME-ENTRY-NOT-FOUND))
          (attorney-details (unwrap! (get-attorney-profile (get performing-attorney-id time-entry-details)) ERR-ATTORNEY-NOT-FOUND)))
        (asserts! (or (is-contract-administrator)
                      (is-eq tx-sender (get wallet-address attorney-details))) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (not (get has-been-invoiced time-entry-details)) ERR-TIME-ALREADY-INVOICED)
        (asserts! (is-valid-description-format updated-description) ERR-INVALID-DESCRIPTION-LENGTH)
        
        (map-set billable-time-entries time-entry-id 
                 (merge time-entry-details { work-description: updated-description }))
        (ok true)
    )
)

;; Emergency withdrawal of all contract-held funds
(define-public (emergency-fund-withdrawal (recipient-address principal))
    (begin
        (asserts! (is-contract-administrator) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (is-valid-principal-address recipient-address) ERR-INVALID-PRINCIPAL-ADDRESS)
        (try! (as-contract (stx-transfer? (stx-get-balance tx-sender) tx-sender recipient-address)))
        (ok true)
    )
)
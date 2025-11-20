# Legal Services Management Platform Smart Contract

## Overview

A comprehensive blockchain-based smart contract system for managing legal service operations on the Stacks blockchain. This platform provides transparent, immutable record-keeping for legal practice management, including client portfolios, attorney credentials, case workflows, time tracking, billing, and payment processing.

## Core Features

### Client Management
- Client registration with wallet address binding
- Account activation and deactivation controls
- Balance tracking for retainer agreements
- Comprehensive client profile management

### Attorney Management
- Attorney profile registration with specialization tracking
- Customizable hourly billing rates (minimum $50, maximum $10,000)
- Cumulative earnings tracking
- Profile activation controls
- Earnings withdrawal functionality

### Case Management
- Case creation linking clients and attorneys
- Status tracking (active, closed, pending)
- Total billing amount tracking per case
- Case description and title management
- Automatic timestamp recording for creation and updates

### Time Tracking
- Billable and non-billable time entry recording
- Automatic calculation of billable amounts based on duration and hourly rates
- Work description documentation
- Invoice status tracking for time entries
- Batch processing capabilities for multiple time entries

### Invoice Generation and Management
- Automated invoice creation with due date management
- Payment status tracking (pending, paid, overdue, cancelled)
- Invoice cancellation functionality
- Overdue invoice marking
- Comprehensive payment history

### Payment Processing
- Automated payment distribution with platform fee deduction
- Direct STX token transfers to attorney wallets
- Platform fee collection (default 5%, maximum 20%)
- Payment transaction history
- Retainer account payment processing

### Retainer Agreements
- Initial deposit establishment between clients and attorneys
- Balance tracking and management
- Automatic deduction functionality
- Additional fund deposits
- Agreement termination with refund processing

## Technical Specifications

### Constants

**Billing Rate Boundaries**
- Minimum hourly rate: $50 USD
- Maximum hourly rate: $10,000 USD
- Minimum billable minutes: 1 minute
- Maximum daily minutes: 1,440 minutes (24 hours)

**Platform Configuration**
- Default platform fee: 5%
- Maximum platform fee: 20%
- Decimal precision multiplier: 100
- Time billing calculation divisor: 6,000

### Error Codes

**Access Control (100-199)**
- ERR-UNAUTHORIZED-ACCESS (100): Unauthorized access attempt
- ERR-NOT-CONTRACT-ADMINISTRATOR (101): Non-administrator attempting restricted action

**Entity Management (200-299)**
- ERR-CLIENT-NOT-FOUND (200): Client account does not exist
- ERR-CLIENT-ALREADY-EXISTS (201): Client ID already registered
- ERR-CLIENT-ACCOUNT-INACTIVE (202): Client account is deactivated
- ERR-ATTORNEY-NOT-FOUND (203): Attorney profile does not exist
- ERR-ATTORNEY-ALREADY-EXISTS (204): Attorney ID already registered
- ERR-ATTORNEY-ACCOUNT-INACTIVE (205): Attorney profile is deactivated
- ERR-CASE-NOT-FOUND (206): Case does not exist
- ERR-CASE-ALREADY-EXISTS (207): Case ID already registered
- ERR-CASE-ALREADY-CLOSED (208): Cannot modify closed case

**Financial Operations (300-399)**
- ERR-INVALID-PAYMENT-AMOUNT (300): Payment amount is invalid
- ERR-INVALID-HOURLY-RATE (301): Hourly rate outside acceptable range
- ERR-PAYMENT-AMOUNT-INSUFFICIENT (302): Payment does not cover invoice total
- ERR-INVOICE-NOT-FOUND (303): Invoice does not exist
- ERR-INVOICE-ALREADY-PAID (304): Invoice has already been paid
- ERR-INVOICE-ALREADY-CANCELLED (305): Invoice has been cancelled
- ERR-PAYMENT-PAST-DUE (306): Payment is past due date
- ERR-INVALID-PLATFORM-FEE (307): Platform fee outside acceptable range
- ERR-INVALID-RETAINER-AMOUNT (308): Retainer amount is invalid
- ERR-INSUFFICIENT-ACCOUNT-BALANCE (309): Insufficient balance for transaction

**Time Tracking (400-499)**
- ERR-TIME-ENTRY-NOT-FOUND (400): Time entry does not exist
- ERR-INVALID-TIME-DURATION (401): Time duration outside acceptable range
- ERR-TIME-ALREADY-INVOICED (402): Time entry has been invoiced
- ERR-INVALID-BILLABLE-STATUS (403): Invalid billable status value

**Input Validation (500-599)**
- ERR-INVALID-EMAIL-FORMAT (500): Email format is invalid
- ERR-INVALID-NAME-LENGTH (501): Name length outside acceptable range
- ERR-INVALID-SPECIALIZATION-FORMAT (502): Specialization format is invalid
- ERR-INVALID-CASE-TITLE (503): Case title is invalid
- ERR-INVALID-DESCRIPTION-LENGTH (504): Description length outside acceptable range
- ERR-INVALID-STATUS-VALUE (505): Status value is not recognized
- ERR-INVALID-DUE-DATE (506): Due date is invalid
- ERR-INVALID-PRINCIPAL-ADDRESS (507): Principal address is invalid
- ERR-REQUIRED-FIELD-MISSING (508): Required field is missing

## Public Functions

### Registration Functions

**register-new-client**
```clarity
(register-new-client (client-full-name (string-ascii 100)) (client-wallet-address principal))
```
Registers a new client account. Restricted to contract administrator.

**register-new-attorney**
```clarity
(register-new-attorney (attorney-full-name (string-ascii 100)) (attorney-wallet-address principal) (hourly-billing-rate uint) (legal-specialization (string-ascii 50)))
```
Registers a new attorney profile with billing rate and specialization. Restricted to contract administrator.

### Case Management Functions

**create-new-case**
```clarity
(create-new-case (client-id uint) (attorney-id uint) (case-title (string-ascii 200)) (case-description (string-ascii 500)))
```
Creates a new legal case linking a client and attorney. Restricted to contract administrator.

**update-case-current-status**
```clarity
(update-case-current-status (case-id uint) (new-status (string-ascii 20)))
```
Updates the status of an existing case. Restricted to contract administrator.

**increment-case-billing-total**
```clarity
(increment-case-billing-total (case-id uint) (additional-amount uint))
```
Increments the total billed amount for a case. Restricted to contract administrator.

### Time Tracking Functions

**record-billable-time**
```clarity
(record-billable-time (case-id uint) (attorney-id uint) (work-description (string-ascii 500)) (work-duration-minutes uint) (is-billable bool))
```
Records a time entry for attorney work on a case. Can be called by contract administrator or the assigned attorney.

**update-time-entry-description**
```clarity
(update-time-entry-description (time-entry-id uint) (updated-description (string-ascii 500)))
```
Updates the description of an unbilled time entry. Can be called by contract administrator or the attorney who created the entry.

**mark-time-entries-as-invoiced**
```clarity
(mark-time-entries-as-invoiced (time-entry-ids (list 50 uint)) (invoice-id uint))
```
Marks multiple time entries as invoiced in a batch operation. Restricted to contract administrator.

### Invoice Management Functions

**create-service-invoice**
```clarity
(create-service-invoice (client-id uint) (attorney-id uint) (case-id uint) (invoice-total uint) (due-in-blocks uint))
```
Creates a new service invoice with specified due date. Restricted to contract administrator.

**mark-invoice-as-overdue**
```clarity
(mark-invoice-as-overdue (invoice-id uint))
```
Marks an invoice as overdue when past due date. Restricted to contract administrator.

**cancel-pending-invoice**
```clarity
(cancel-pending-invoice (invoice-id uint))
```
Cancels a pending invoice to prevent payment processing. Restricted to contract administrator.

### Payment Functions

**process-invoice-payment**
```clarity
(process-invoice-payment (invoice-id uint) (payment-amount uint))
```
Processes payment for an invoice with automatic platform fee distribution. Must be called by the billed client.

**withdraw-attorney-earnings**
```clarity
(withdraw-attorney-earnings (attorney-id uint) (withdrawal-amount uint))
```
Allows attorney to withdraw accumulated earnings. Must be called by the attorney.

### Retainer Management Functions

**establish-retainer-agreement**
```clarity
(establish-retainer-agreement (client-id uint) (attorney-id uint) (initial-deposit-amount uint))
```
Establishes a retainer agreement with initial deposit. Must be called by the client.

**add-funds-to-retainer**
```clarity
(add-funds-to-retainer (client-id uint) (attorney-id uint) (additional-amount uint))
```
Adds additional funds to an existing retainer agreement. Must be called by the client.

**deduct-from-retainer**
```clarity
(deduct-from-retainer (client-id uint) (attorney-id uint) (deduction-amount uint))
```
Deducts payment from retainer account balance. Restricted to contract administrator.

**terminate-retainer-agreement**
```clarity
(terminate-retainer-agreement (client-id uint) (attorney-id uint))
```
Terminates retainer agreement and refunds remaining balance. Can be called by contract administrator or the client.

### Account Management Functions

**update-attorney-billing-rate**
```clarity
(update-attorney-billing-rate (attorney-id uint) (new-hourly-rate uint))
```
Updates an attorney's hourly billing rate. Can be called by contract administrator or the attorney.

**deactivate-client-account**
```clarity
(deactivate-client-account (client-id uint))
```
Deactivates a client account to prevent new transactions. Restricted to contract administrator.

**deactivate-attorney-profile**
```clarity
(deactivate-attorney-profile (attorney-id uint))
```
Deactivates an attorney profile to prevent new transactions. Restricted to contract administrator.

### Platform Administration Functions

**update-platform-fee-rate**
```clarity
(update-platform-fee-rate (new-fee-percentage uint))
```
Updates the platform fee percentage for future transactions. Restricted to contract administrator.

**emergency-fund-withdrawal**
```clarity
(emergency-fund-withdrawal (recipient-address principal))
```
Emergency withdrawal of all contract-held funds. Restricted to contract administrator.

## Read-Only Functions

**get-client-account**
```clarity
(get-client-account (client-id uint))
```
Returns client account information.

**get-attorney-profile**
```clarity
(get-attorney-profile (attorney-id uint))
```
Returns attorney profile information.

**get-legal-case**
```clarity
(get-legal-case (case-id uint))
```
Returns legal case details.

**get-time-entry**
```clarity
(get-time-entry (entry-id uint))
```
Returns billable time entry details.

**get-service-invoice**
```clarity
(get-service-invoice (invoice-id uint))
```
Returns service invoice details.

**get-payment-transaction**
```clarity
(get-payment-transaction (payment-id uint))
```
Returns payment transaction details.

**get-retainer-agreement**
```clarity
(get-retainer-agreement (client-id uint) (attorney-id uint))
```
Returns retainer agreement details.

**get-current-platform-fee**
```clarity
(get-current-platform-fee)
```
Returns current platform fee percentage.

**calculate-billable-amount**
```clarity
(calculate-billable-amount (work-minutes uint) (hourly-rate uint))
```
Calculates billable amount from work duration and hourly rate.

**is-client-account-active**
```clarity
(is-client-account-active (client-id uint))
```
Checks if client account is currently active.

**is-attorney-profile-active**
```clarity
(is-attorney-profile-active (attorney-id uint))
```
Checks if attorney profile is currently active.

**is-invoice-past-due**
```clarity
(is-invoice-past-due (invoice-id uint))
```
Checks if invoice has exceeded its due date.

**get-available-retainer-balance**
```clarity
(get-available-retainer-balance (client-id uint) (attorney-id uint))
```
Returns remaining balance in retainer agreement.

**get-attorney-lifetime-earnings**
```clarity
(get-attorney-lifetime-earnings (attorney-id uint))
```
Returns cumulative earnings for specific attorney.

**get-time-entry-billing-details**
```clarity
(get-time-entry-billing-details (time-id uint))
```
Returns billing status and calculated amount for time entry.

**get-platform-statistics**
```clarity
(get-platform-statistics)
```
Returns comprehensive platform statistics including total clients, attorneys, cases, invoices, time entries, payments, and current platform fee.

## Data Structures

### Client Account
- full-name: Attorney name (up to 100 characters)
- wallet-address: Blockchain address
- account-active-status: Active/inactive flag
- registration-block-height: Registration timestamp
- account-balance: Current balance

### Attorney Profile
- full-name: Attorney name (up to 100 characters)
- wallet-address: Blockchain address
- billing-rate-per-hour: Hourly rate in USD
- legal-specialization: Practice area (up to 50 characters)
- profile-active-status: Active/inactive flag
- registration-block-height: Registration timestamp
- cumulative-earnings: Total earnings to date

### Legal Case
- assigned-client-id: Client identifier
- assigned-attorney-id: Attorney identifier
- case-title: Case title (up to 200 characters)
- case-description: Case description (up to 500 characters)
- current-status: Case status (active, closed, pending)
- creation-block-height: Creation timestamp
- last-update-block-height: Last update timestamp
- total-amount-billed: Cumulative billing amount

### Time Entry
- related-case-id: Associated case identifier
- performing-attorney-id: Attorney who performed work
- billing-client-id: Client being billed
- work-description: Description of work (up to 500 characters)
- duration-in-minutes: Time duration
- applied-hourly-rate: Rate applied at time of entry
- calculated-amount: Computed billable amount
- entry-block-height: Entry timestamp
- is-billable-work: Billable flag
- has-been-invoiced: Invoice status flag

### Service Invoice
- billed-client-id: Client identifier
- billing-attorney-id: Attorney identifier
- associated-case-id: Case identifier
- invoice-total-amount: Total amount due
- amount-paid-to-date: Amount paid
- payment-status: Status (pending, paid, overdue, cancelled)
- due-date-block-height: Payment due date
- invoice-creation-block-height: Creation timestamp
- payment-completion-block-height: Payment timestamp (optional)

### Payment Transaction
- paid-invoice-id: Invoice identifier
- paying-client-id: Client identifier
- receiving-attorney-id: Attorney identifier
- gross-payment-amount: Total payment amount
- platform-service-fee: Platform fee amount
- attorney-net-amount: Amount received by attorney
- transaction-block-height: Transaction timestamp

### Retainer Agreement
- initial-deposit-amount: Initial deposit
- remaining-balance: Current balance
- agreement-active-status: Active/inactive flag
- agreement-creation-block-height: Creation timestamp

## Security Features

- Contract administrator role for privileged operations
- Wallet address verification for all transactions
- Account status checks before operations
- Amount validation for all financial transactions
- Rate limiting through business rules
- Immutable transaction history
- Principal address validation
- Zero address protection

## Usage Examples

### Registering a Client
```clarity
(contract-call? .legal-services register-new-client "John Doe" 'SP123...)
```

### Creating a Case
```clarity
(contract-call? .legal-services create-new-case u1 u1 "Contract Dispute" "Client disputes contract terms...")
```

### Recording Billable Time
```clarity
(contract-call? .legal-services record-billable-time u1 u1 "Legal research on contract law" u120 true)
```

### Processing Payment
```clarity
(contract-call? .legal-services process-invoice-payment u1 u5000)
```
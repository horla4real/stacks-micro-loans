# Stacks Micro-Loans Protocol

A decentralized peer-to-peer micro-lending platform built on Stacks blockchain. This protocol enables individuals to request small loans with collateral backing and automated repayment tracking.

## Features

- **Collateralized Loans**: All loans require collateral for security
- **Flexible Terms**: Borrowers set interest rates and duration
- **Automated Liquidation**: Overdue loans can be liquidated automatically
- **Transparent**: All loan data is publicly verifiable
- **P2P**: Direct lending between individuals without intermediaries

## Smart Contract Functions

### Public Functions
- `request-loan(amount, collateral, interest-rate, duration-blocks)` - Request a new loan
- `fund-loan(loan-id)` - Fund an existing loan request
- `repay-loan(loan-id)` - Repay an active loan with interest
- `liquidate-loan(loan-id)` - Liquidate overdue loan (lender only)

### Read-Only Functions
- `get-loan(loan-id)` - Get loan details
- `get-total-loans()` - Get total number of loans
- `get-total-volume()` - Get total lending volume

## Installation & Testing
```bash
git clone <repository>
cd stacks-micro-loans
clarinet check
clarinet test
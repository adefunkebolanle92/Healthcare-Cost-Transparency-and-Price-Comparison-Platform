# Healthcare Cost Transparency and Price Comparison Platform

A blockchain-based platform built on Stacks that provides transparent healthcare pricing, insurance verification, and cost protection for patients.

## Overview

This platform consists of five interconnected smart contracts that work together to create a comprehensive healthcare cost transparency system:

1. **Pricing Disclosure Contract** - Requires healthcare providers to publish transparent pricing for medical procedures
2. **Insurance Verification Contract** - Helps patients understand their insurance benefits and coverage
3. **Price Comparison Contract** - Compares healthcare costs while accounting for quality metrics
4. **Network Protection Contract** - Prevents surprise medical bills from out-of-network providers
5. **Affordability Assistance Contract** - Connects patients with financial assistance programs

## Key Features

### Transparent Pricing
- Healthcare providers must register and publish procedure prices
- Real-time price updates with audit trails
- Geographic and facility-based pricing variations
- Bulk pricing discounts and package deals

### Insurance Integration
- Verify coverage for specific procedures
- Calculate patient responsibility (deductibles, copays, coinsurance)
- Track benefit utilization throughout the year
- Pre-authorization status tracking

### Quality-Adjusted Comparisons
- Provider quality ratings and outcome metrics
- Risk-adjusted pricing comparisons
- Patient satisfaction scores integration
- Complication rates and success metrics

### Network Protection
- Automatic out-of-network detection
- Cost estimation and surprise bill prevention
- Emergency care protections
- Provider network verification

### Financial Assistance
- Income-based assistance program matching
- Charity care eligibility verification
- Payment plan options and terms
- Government program integration

## Contract Architecture

### Data Structures

Each contract uses optimized data structures for efficient storage and retrieval:

- **Provider Registry** - Healthcare facility and practitioner information
- **Procedure Catalog** - Standardized medical procedure codes and descriptions
- **Insurance Plans** - Coverage details, networks, and benefit structures
- **Quality Metrics** - Outcome data, ratings, and performance indicators
- **Assistance Programs** - Financial aid options and eligibility criteria

### Access Control

The platform implements role-based access control:

- **Administrators** - Platform governance and contract upgrades
- **Providers** - Healthcare facilities and practitioners
- **Insurers** - Insurance companies and plan administrators
- **Patients** - End users seeking healthcare cost information
- **Auditors** - Third-party verification and compliance monitoring

## Getting Started

### Prerequisites

- Node.js 18+ and npm
- Clarinet CLI tool
- Stacks wallet for testing

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd healthcare-transparency-platform

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage Examples

#### Register as Healthcare Provider

\`\`\`clarity
;; Register a new healthcare provider
(contract-call? .pricing-disclosure register-provider
"General Hospital"
"123 Main St, City, State"
"hospital")
\`\`\`

#### Publish Procedure Pricing

\`\`\`clarity
;; Publish pricing for a medical procedure
(contract-call? .pricing-disclosure set-procedure-price
"CPT-99213"
u25000 ;; $250.00 in micro-units
"Office visit, established patient")
\`\`\`

#### Verify Insurance Coverage

\`\`\`clarity
;; Check coverage for a specific procedure
(contract-call? .insurance-verification verify-coverage
'SP1234567890 ;; patient principal
"PLAN-ABC123"
"CPT-99213")
\`\`\`

## Testing

The platform includes comprehensive test suites using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run specific contract tests
npm test pricing-disclosure
npm test insurance-verification
npm test price-comparison
npm test network-protection
npm test affordability-assistance

# Generate coverage report
npm run test:coverage
\`\`\`

## Security Considerations

- All price data is immutable once published (with versioning)
- Insurance verification requires cryptographic proofs
- Patient data privacy through zero-knowledge proofs
- Multi-signature requirements for critical operations
- Rate limiting and spam protection mechanisms

## Compliance

The platform is designed to comply with:

- HIPAA privacy and security requirements
- Price transparency regulations (CMS rules)
- State insurance regulations
- Consumer protection laws
- Accessibility standards (WCAG 2.1)

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For technical support or questions, please open an issue in the repository or contact our development team.

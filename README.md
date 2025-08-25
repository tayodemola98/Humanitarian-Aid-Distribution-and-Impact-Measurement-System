# Humanitarian Aid Distribution and Impact Measurement System

A comprehensive blockchain-based system for managing humanitarian aid distribution, tracking impact, and ensuring transparency in relief operations.

## Overview

This system provides a decentralized platform for humanitarian organizations to:
- Procure and verify supply quality
- Manage distribution logistics with recipient verification
- Measure and assess impact outcomes
- Provide transparent reporting to donors
- Coordinate effectively among multiple relief organizations

## Smart Contracts

### 1. Supply Management Contract (`supply-management.clar`)
- Handles supply procurement and inventory tracking
- Manages quality verification processes
- Tracks supply chain from procurement to distribution

### 2. Distribution Contract (`distribution.clar`)
- Manages distribution logistics and scheduling
- Handles recipient registration and verification
- Tracks distribution events and outcomes

### 3. Impact Assessment Contract (`impact-assessment.clar`)
- Records impact metrics and measurements
- Manages assessment criteria and scoring
- Tracks long-term outcomes and effectiveness

### 4. Donor Transparency Contract (`donor-transparency.clar`)
- Provides transparent fund utilization reporting
- Tracks donations and their allocation
- Generates accountability reports for stakeholders

### 5. Organization Coordination Contract (`organization-coordination.clar`)
- Manages multi-organization collaboration
- Handles resource sharing and coordination
- Tracks organizational roles and responsibilities

## Key Features

- **Transparency**: All transactions and distributions are recorded on-chain
- **Verification**: Multi-step verification processes for recipients and supplies
- **Impact Tracking**: Comprehensive metrics for measuring aid effectiveness
- **Donor Accountability**: Real-time reporting on fund utilization
- **Multi-Organization Support**: Coordination tools for collaborative relief efforts

## Data Types

- **Supply Items**: Tracked with unique IDs, quantities, and quality scores
- **Recipients**: Verified individuals/families with need assessments
- **Distributions**: Events linking supplies to recipients with timestamps
- **Impact Metrics**: Quantifiable measures of aid effectiveness
- **Organizations**: Registered relief organizations with roles and permissions

## Security Features

- Role-based access control for different organization types
- Multi-signature requirements for large distributions
- Immutable audit trails for all transactions
- Quality verification checkpoints throughout the supply chain

## Getting Started

1. Deploy the contracts in the following order:
    - supply-management.clar
    - distribution.clar
    - impact-assessment.clar
    - donor-transparency.clar
    - organization-coordination.clar

2. Initialize the system with your organization details
3. Register recipients and verify their eligibility
4. Procure supplies and track through the system
5. Execute distributions and record impact metrics

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios.


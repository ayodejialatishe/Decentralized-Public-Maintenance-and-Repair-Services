# Decentralized Public Maintenance and Repair Services

A comprehensive blockchain-based system for managing public infrastructure maintenance and repairs using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system consists of five interconnected smart contracts that manage the entire lifecycle of public maintenance and repair services:

### 1. Work Order Management Contract (`work-order-management.clar`)
- Creates and tracks repair requests across all government departments
- Manages work order status and priority levels
- Handles department-specific maintenance requests
- Tracks completion status and timestamps

### 2. Contractor Bidding and Selection Contract (`contractor-bidding.clar`)
- Manages competitive bidding process for maintenance projects
- Handles contractor registration and qualification verification
- Processes bid submissions and evaluations
- Automates contractor selection based on predefined criteria

### 3. Quality Control Inspection Contract (`quality-control.clar`)
- Ensures completed work meets specifications and standards
- Manages inspection scheduling and results
- Tracks quality metrics and compliance scores
- Handles approval/rejection of completed work

### 4. Preventive Maintenance Scheduling Contract (`preventive-maintenance.clar`)
- Plans and schedules routine maintenance activities
- Prevents equipment failures through proactive scheduling
- Manages maintenance calendars and resource allocation
- Tracks maintenance history and patterns

### 5. Maintenance Cost Tracking Contract (`cost-tracking.clar`)
- Monitors spending on repairs and maintenance projects
- Identifies cost-saving opportunities and budget optimization
- Tracks expenses by department, contractor, and project type
- Generates financial reports and analytics

## Key Features

- **Transparency**: All maintenance activities are recorded on the blockchain
- **Accountability**: Immutable records of work orders, bids, and inspections
- **Efficiency**: Automated processes reduce administrative overhead
- **Cost Control**: Real-time tracking of maintenance expenses
- **Quality Assurance**: Built-in inspection and approval workflows

## Data Structures

### Work Orders
- Unique ID, department, description, priority, status
- Creation and completion timestamps
- Assigned contractor and cost information

### Contractor Bids
- Bid amount, timeline, contractor qualifications
- Bid status and selection criteria
- Performance history and ratings

### Quality Inspections
- Inspection results, compliance scores
- Inspector credentials and timestamps
- Approval/rejection status with comments

### Maintenance Schedules
- Equipment/facility identifiers
- Scheduled maintenance dates and types
- Resource requirements and assignments

### Cost Records
- Detailed expense tracking by category
- Budget allocations and spending limits
- Cost analysis and reporting metrics

## Getting Started

1. Deploy all five contracts to the Stacks blockchain
2. Initialize system parameters and admin roles
3. Register government departments and contractors
4. Begin creating work orders and processing bids

## Testing

Run the comprehensive test suite:

\`\`\`bash
npm test
\`\`\`

Tests cover all contract functions, edge cases, and integration scenarios using Vitest framework.

## Security Considerations

- Admin-only functions for system configuration
- Input validation and error handling
- Access control for sensitive operations
- Immutable audit trails for all transactions

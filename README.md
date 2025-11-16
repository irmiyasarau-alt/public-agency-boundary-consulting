# Public Agency Boundary Consulting

This project implements a blockchain-based jurisdictional platform for managing public agency boundaries and service areas. The smart contract handles boundary registration, negotiation tracking, and service area planning for multiple jurisdictions.

## Features

- **Boundary Registration**: Register and track boundaries between jurisdictions with detailed metadata
- **Status Management**: Update boundary status through negotiation and approval workflows
- **Service Area Planning**: Define and manage service areas associated with specific boundaries
- **Jurisdiction Coordination**: Store jurisdiction details, negotiation notes, and compliance information
- **Access Control**: Owner-based authorization for critical operations
- **Contract Management**: Pause/resume functionality for administrative control

## Core Functionality

The contract maintains two primary data structures:
- Boundaries map for storing jurisdiction edge data, lengths, and negotiation status
- Service areas map for tracking coverage, population served, and service operators

Read-only functions allow querying boundary details and service area information, while public functions handle registration, updates, and service planning operations.

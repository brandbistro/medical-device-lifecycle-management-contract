Add Medical Device Lifecycle Management Smart Contracts

## Overview

This pull request introduces core smart contracts for medical device lifecycle management, providing comprehensive development tracking and post-market surveillance capabilities.

## What's Changed

### New Smart Contracts

1. **Device Development and Regulatory Approval Contract** (`device-development-and-regulatory-approval.clar`)
   - Medical device registration and tracking (337 lines)
   - Manufacturer authorization and management
   - Development phase progression tracking
   - Regulatory approval submission system
   - Clinical trial and quality assessment management

2. **Post-Market Surveillance and Safety Monitoring Contract** (`post-market-surveillance-and-safety-monitoring.clar`)
   - Safety incident reporting and investigation (374 lines)
   - Surveillance program creation and management
   - Performance metrics tracking
   - Authorized reporter management
   - Risk assessment and corrective action tracking

## Key Features

- Comprehensive device lifecycle tracking from concept to market
- Multi-phase development progression management
- Regulatory approval workflow automation
- Safety incident reporting and investigation
- Post-market surveillance program coordination
- Performance metrics and risk assessment

## Technical Implementation

- Pure Clarity implementation without external dependencies
- Comprehensive input validation for medical device data
- Role-based authorization for manufacturers and reporters
- Multi-category device classification system
- Risk-based incident severity assessment

## Testing & Validation

✔ 2 contracts checked with expected warnings
All contracts pass Clarinet syntax validation.

## Checklist

- [x] Smart contracts implemented with 150+ lines each
- [x] Clarinet syntax validation passed
- [x] No external dependencies used
- [x] Medical device lifecycle focus maintained
- [x] Input validation implemented
- [x] Read-only functions for data access

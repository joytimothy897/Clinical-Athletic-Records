# Athletic Health And Injury Management System Contract

A decentralized blockchain platform built on Stacks for managing athlete health records, tracking injuries, coordinating medical clearances, and analyzing performance data. This smart contract provides tamper-proof health documentation while enabling secure collaboration between athletes, medical staff, and teams.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
- [Core Functions](#core-functions)
- [Data Structures](#data-structures)
- [Access Control](#access-control)
- [Analytics & Reporting](#analytics--reporting)
- [Error Codes](#error-codes)
- [Usage Examples](#usage-examples)
- [Security Considerations](#security-considerations)

## Overview

This smart contract implements a comprehensive health management system for athletic organizations. It enables secure, immutable record-keeping of athlete health data, injury incidents, and medical clearances while providing powerful analytics capabilities for risk assessment and team performance monitoring.

### Key Benefits

- Immutable health record storage on the blockchain
- Role-based access control for medical professionals
- Real-time injury tracking and clearance management
- Advanced analytics for risk assessment and trend analysis
- Team-level health metrics and performance benchmarking
- Transparent audit trail for all medical decisions

## Features

### Athlete Management
- Profile creation and management
- Wallet-based authentication
- Health status tracking
- Injury history maintenance
- Medical clearance status

### Injury Documentation
- Comprehensive injury recording
- Severity classification (1-10 scale)
- Body part and injury type tracking
- Treatment requirement flagging
- Occurrence timestamp recording

### Medical Clearances
- Authorized medical professional system
- Clearance issuance with recovery time estimates
- Medical notes documentation
- Clearance tracking and statistics

### Analytics & Reporting
- Team health metrics
- Sport-specific injury patterns
- Monthly injury reports
- Risk score calculations
- System-wide statistics

## Architecture

### Data Storage

The contract uses Stacks maps for efficient data storage:

- `athlete-registry`: Core athlete profile data
- `wallet-athlete-mapping`: Links wallet addresses to athlete IDs
- `injury-database`: Complete injury records
- `medical-staff-registry`: Authorized medical professionals
- `team-health-metrics`: Aggregated team statistics
- `sport-injury-analytics`: Sport and body part injury patterns
- `injury-type-analytics`: Global injury type tracking
- `monthly-injury-reports`: Time-based injury aggregations

### Constants

- **Severity Levels**: Minor (1), Moderate (5), Severe (8), Critical (10)
- **Risk Weights**: Total injuries (10), Active injuries (25)
- **Time Conversions**: Blocks per day (144), month (4,380), year (52,560)

## Getting Started

### System Initialization

The contract must be initialized by the administrator before use:

```clarity
(contract-call? .athletic-health initialize-system)
```

### Registering Medical Staff

Only the administrator can register authorized medical professionals:

```clarity
(contract-call? .athletic-health register-medical-staff
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "Dr. Jane Smith"
  "MD, Sports Medicine Board Certified"
  "Orthopedic Sports Medicine")
```

### Creating Athlete Profiles

Athletes can register themselves:

```clarity
(contract-call? .athletic-health create-athlete-profile
  "John Athlete"
  "Basketball"
  "State University"
  "Point Guard"
  u1000000)
```

## Core Functions

### Read-Only Functions

**fetch-athlete-profile**
```clarity
(fetch-athlete-profile athlete-id)
```
Retrieves complete athlete profile by ID.

**fetch-athlete-by-wallet**
```clarity
(fetch-athlete-by-wallet wallet-principal)
```
Retrieves athlete profile using wallet address.

**fetch-injury-record**
```clarity
(fetch-injury-record injury-id)
```
Retrieves detailed injury record.

**verify-medical-staff**
```clarity
(verify-medical-staff staff-principal)
```
Checks if a principal has active medical staff authorization.

**calculate-athlete-risk-score**
```clarity
(calculate-athlete-risk-score athlete-id)
```
Calculates risk score based on injury history. Formula: (total-injuries × 10) + (active-injuries × 25)

**check-athlete-clearance**
```clarity
(check-athlete-clearance athlete-id)
```
Returns whether an athlete is medically cleared for participation.

**fetch-system-statistics**
```clarity
(fetch-system-statistics)
```
Returns system-wide operational metrics.

### Public Functions

**document-injury**
```clarity
(document-injury athlete-id injury-type body-part severity occurred-at description needs-treatment)
```
Documents a new injury incident. Updates athlete status and analytics.

**issue-medical-clearance**
```clarity
(issue-medical-clearance injury-id recovery-time medical-notes)
```
Issues medical clearance for an injury (medical staff only).

**modify-athlete-profile**
```clarity
(modify-athlete-profile full-name sport team position)
```
Updates athlete profile information.

**generate-team-report**
```clarity
(generate-team-report team-name)
```
Generates comprehensive team performance report with injury rates and benchmarks.

**conduct-team-risk-assessment**
```clarity
(conduct-team-risk-assessment team-name)
```
Performs risk assessment for a team (medical staff only).

**emergency-override-clearance**
```clarity
(emergency-override-clearance injury-id justification)
```
Emergency clearance override for critical situations (administrator only).

## Data Structures

### Athlete Profile
```clarity
{
  full-name: (string-ascii 50),
  sport: (string-ascii 30),
  team: (string-ascii 50),
  birth-date: uint,
  position: (string-ascii 30),
  is-cleared: bool,
  registered-by: principal,
  created-at: uint,
  total-injuries: uint,
  active-injuries: uint,
  last-injury-date: (optional uint)
}
```

### Injury Record
```clarity
{
  athlete-id: uint,
  injury-type: (string-ascii 50),
  body-part: (string-ascii 30),
  severity: uint,
  occurred-at: uint,
  description: (string-ascii 200),
  reported-by: principal,
  created-at: uint,
  is-cleared: bool,
  cleared-at: (optional uint),
  cleared-by: (optional principal),
  recovery-time: (optional uint),
  needs-treatment: bool,
  medical-notes: (optional (string-ascii 300))
}
```

### Medical Staff Profile
```clarity
{
  name: (string-ascii 50),
  credentials: (string-ascii 100),
  specialty: (string-ascii 50),
  authorized-by: principal,
  authorized-at: uint,
  clearances-issued: uint,
  is-active: bool
}
```

## Access Control

### Administrator Only
- System initialization
- Medical staff registration and deactivation
- Emergency clearance overrides
- Team metrics batch refresh

### Medical Staff Only
- Issue medical clearances
- Conduct team risk assessments
- Generate system health reports (shared with administrator)

### Athlete/User
- Create and modify own profile
- Document injuries (any authenticated user)
- View public data

## Analytics & Reporting

### Team Health Metrics
- Total athletes on team
- Total and active injuries
- Clearance rates
- High-risk athlete count
- Last update timestamp

### Sport Injury Analytics
- Incident count by body part
- Average severity
- Average recovery time
- Common injury types

### Monthly Reports
- Total incidents
- Severe incident count
- Affected teams
- Top sport
- Average recovery time
- Clearance rate

### Risk Scoring
Risk score formula:
```
Risk Score = (Total Injuries × 10) + (Active Injuries × 25)
```

Higher scores indicate greater risk. Teams can set thresholds for intervention.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-OWNER-ONLY | Operation requires administrator privileges |
| u101 | ERR-NOT-FOUND | Requested record does not exist |
| u102 | ERR-ALREADY-EXISTS | Record already exists |
| u103 | ERR-UNAUTHORIZED-ACCESS | Insufficient permissions |
| u104 | ERR-INVALID-INPUT-DATA | Invalid input parameters |
| u105 | ERR-CLEARANCE-REQUIRED | Medical clearance required |
| u106 | ERR-INVALID-SEVERITY-LEVEL | Severity must be 1-10 |
| u107 | ERR-FUTURE-DATE-NOT-ALLOWED | Date cannot be in the future |
| u108 | ERR-NOT-MEDICALLY-CLEARED | Athlete not cleared for participation |

## Usage Examples

### Complete Workflow Example

1. Initialize the system
2. Register medical staff
3. Athlete creates profile
4. Document an injury
5. Medical staff issues clearance

```clarity
;; 1. Initialize (admin only)
(contract-call? .athletic-health initialize-system)

;; 2. Register medical staff (admin only)
(contract-call? .athletic-health register-medical-staff
  'ST1MEDICAL123...
  "Dr. Sarah Johnson"
  "MD, PhD, Sports Medicine"
  "Orthopedics")

;; 3. Create athlete profile
(contract-call? .athletic-health create-athlete-profile
  "Michael Jordan"
  "Basketball"
  "Chicago Bulls"
  "Shooting Guard"
  u800000)

;; 4. Document injury
(contract-call? .athletic-health document-injury
  u1
  "Ankle Sprain"
  "Ankle"
  u6
  u1500000
  "Twisted ankle during practice"
  true)

;; 5. Issue clearance (medical staff)
(contract-call? .athletic-health issue-medical-clearance
  u1
  u14
  "Complete rest for 2 weeks, then gradual return to activity")

;; 6. Generate team report
(contract-call? .athletic-health generate-team-report "Chicago Bulls")
```

### Querying Analytics

```clarity
;; Check athlete clearance status
(contract-call? .athletic-health check-athlete-clearance u1)

;; Calculate risk score
(contract-call? .athletic-health calculate-athlete-risk-score u1)

;; Get team metrics
(contract-call? .athletic-health fetch-team-health-metrics "Chicago Bulls")

;; Get sport injury stats
(contract-call? .athletic-health fetch-sport-injury-stats "Basketball" "Ankle")

;; Get system statistics
(contract-call? .athletic-health fetch-system-statistics)
```

## Security Considerations

### Input Validation
All inputs are validated and sanitized:
- String length requirements enforced
- Numeric ranges validated
- Principal addresses verified
- Date constraints checked

### Access Control
- Role-based permissions strictly enforced
- Medical staff credentials verified before sensitive operations
- Administrator privileges required for system configuration

### Data Integrity
- Immutable blockchain storage prevents tampering
- All state changes tracked with timestamps
- Audit trail maintained for clearances

### Privacy Considerations
- Medical notes only accessible to authorized personnel
- Athlete data linked to wallet addresses
- Team aggregations prevent individual identification

## Best Practices

1. Always initialize the system before any operations
2. Register medical staff immediately after initialization
3. Validate athlete clearance before allowing participation
4. Regularly generate team reports for risk monitoring
5. Document injuries promptly with accurate severity ratings
6. Include detailed medical notes in clearances
7. Monitor high-risk athlete counts proactively
8. Use emergency overrides sparingly and with proper justification
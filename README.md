# 2ndOpinion iOS Repository

This repository contains a SwiftUI iOS application that integrates with AWS Amplify. 
This README file will guide you through the steps required to set up and run the project using CocoaPods, as well as provide an overview of the project's branching strategy.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Branching Strategy](#branching-strategy)

## Prerequisites

Before you begin, ensure you have met the following requirements:

- You have installed Xcode (version 12.0 or later).
- You have installed CocoaPods.
- You have an AWS account with the necessary permissions to use AWS Amplify.

## Installation

1. **Clone the repository**

   ```bash
   git clone git@github.com:2opinion-ai/ios.git
   cd ios
2. **Install CocoaPods dependencies
   ```bash
   pod install
3. **Open the project in Xcode
   Open the .xcworkspace file created by CocoaPods.

## Branching Strategy
The project follows a branching strategy to manage different environments:

1. **dev:** This is the default branch and the main working copy. All feature branches are merged here after code review and testing.
2. **qa:** This branch is used for testing and is deployed to TestFlight. After features are merged into dev, they are tested and then merged into qa for broader testing.
3. **main:** This is the production branch and is protected. Only tested and approved code from the qa branch is merged here. This branch is deployed to production.

### Workflow
#### Feature Development

Create a new branch from dev for each feature or bug fix.
Once the feature is complete and tested locally, create a pull request to merge it into dev.
Testing

After merging features into dev, create a pull request to merge dev into qa.
Deploy the qa branch to TestFlight for broader testing.
Production Release

Once the qa branch has been tested and approved, create a pull request to merge qa into main.
Deploy the main branch to production.

## 📱 Mobile App Versioning

We follow **Semantic Versioning (SemVer)** in the format:


Example: **v1.0.0**

| Segment | Meaning | When to Bump |
|---------|--------|--------------|
| **MAJOR** | Breaking changes that are **not backward-compatible** | e.g., database schema changes, major UI/UX overhaul |
| **MINOR** | Backward-compatible **new features** | e.g., new screens, additional API endpoints |
| **PATCH** | Backward-compatible **bug fixes or security updates** | e.g., crash fixes, performance optimizations |

### Mobile-Store Requirements
- **iOS**:  
  - `CFBundleShortVersionString` → **MAJOR.MINOR.PATCH**  
  - `CFBundleVersion` → **Build number** (must always increase)

### Rules for Our Team
1. **Starting point:** First public release is `v1.0.0`.
2. **Increment guidelines:**
   - **MAJOR**: Any breaking change or significant redesign.
   - **MINOR**: Backward-compatible feature additions.
   - **PATCH**: Backward-compatible fixes only.
3. **Build number** (`CFBundleVersion` / `versionCode`) **must be incremented with every store submission**, even if the visible version stays the same.
4. **Git tags:** Tag each release with the full version string, e.g. `v1.2.3`.
5. **No skipped numbers:** Keep version numbers sequential.
6. **Pre-releases:** Use suffixes like `-beta.1` or `-rc.1` for test builds.

### Quick Examples
- Add new payment method → **v1.1.0**
- Fix login crash → **v1.1.1**
- Full redesign / breaking changes → **v2.0.0**


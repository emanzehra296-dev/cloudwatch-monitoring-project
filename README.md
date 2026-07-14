# AWS CloudWatch Monitoring & Alerting System

A centralized monitoring and alerting solution built on AWS, demonstrating real-time infrastructure observability using **CloudWatch Agent**, **custom metrics**, **SNS notifications**, and **CloudWatch Dashboards**.

![AWS](https://img.shields.io/badge/AWS-CloudWatch-orange)
![Status](https://img.shields.io/badge/Status-Working-brightgreen)

---

## 📋 Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Setup & Implementation](#setup--implementation)
- [Testing](#testing)
- [Results](#results)
- [Challenges Faced](#challenges-faced)
- [What I Learned](#what-i-learned)
- [Future Improvements](#future-improvements)

---

## Overview

This project sets up a full monitoring pipeline on an AWS EC2 instance — collecting custom system metrics (CPU, memory, disk), forwarding logs to CloudWatch, triggering automated alarms on high resource usage, and sending real-time email notifications via SNS. All resource usage is visualized on a centralized CloudWatch Dashboard.

**Goal:** Simulate a production-style observability setup that a DevOps/Cloud engineer would build to monitor infrastructure health and get notified of issues before they escalate.

---

## Architecture

```
                    ┌─────────────────────┐
                    │   EC2 Instance       │
                    │   (Amazon Linux 2023)│
                    │                      │
                    │  CloudWatch Agent    │
                    │  - CPU metrics       │
                    │  - Memory metrics    │
                    │  - Disk metrics      │
                    │  - System logs       │
                    └──────────┬───────────┘
                               │
                               ▼
                    ┌─────────────────────┐
                    │   CloudWatch          │
                    │  - Custom Metrics     │
                    │    (Namespace:        │
                    │    MonitoringDemo)    │
                    │  - Log Groups         │
                    └──────────┬───────────┘
                               │
                    ┌──────────┴───────────┐
                    ▼                      ▼
          ┌──────────────────┐   ┌──────────────────┐
          │ CloudWatch Alarm  │   │ CloudWatch        │
          │ (cpu_usage_idle   │   │ Dashboard          │
          │  < 30%)           │   │ (CPU/Mem/Disk      │
          └─────────┬─────────┘   │  widgets)          │
                    │             └────────────────────┘
                    ▼
          ┌──────────────────┐
          │   SNS Topic        │
          │ (monitoring-demo-  │
          │  alerts)           │
          └─────────┬─────────┘
                    │
                    ▼
          ┌──────────────────┐
          │  Email Notification│
          └──────────────────┘
```

---

## Tech Stack

| Service | Purpose |
|---|---|
| **Amazon EC2** | Host instance (t3.micro, Amazon Linux 2023) |
| **CloudWatch Agent** | Collects custom OS-level metrics & logs |
| **CloudWatch Metrics** | Stores and visualizes CPU/memory/disk data |
| **CloudWatch Logs** | Centralized log storage |
| **CloudWatch Alarms** | Threshold-based alerting |
| **CloudWatch Dashboards** | Visual overview of all metrics |
| **Amazon SNS** | Email notification delivery |
| **IAM Roles** | Least-privilege permissions for the agent |

---

## Project Structure

```
cloudwatch-monitoring-project/
│
├── README.md                    # Project documentation (this file)
├── cloudwatch-agent/
│   └── config.json              # CloudWatch Agent configuration
├── scripts/
│   └── stress-test.sh           # CPU load simulation script for testing alarms
└── screenshots/
    ├── cloudwatch-dashboard.png # Final 3-widget dashboard
    └── sns-alert-email.png      # Email notification proof
```

---

## Setup & Implementation

### 1. EC2 Instance
- Launched a **t3.micro** instance (Amazon Linux 2023) within the AWS Free Tier
- Configured a security group allowing SSH (port 22) access restricted to a single trusted IP

### 2. IAM Role
- Created an IAM Role with the **`CloudWatchAgentServerPolicy`** managed policy
- Attached the role to the EC2 instance, following least-privilege principles — the instance only has permissions needed to publish metrics and logs

### 3. CloudWatch Agent
- Installed the CloudWatch Agent via `yum`
- Deployed a custom [`config.json`](./cloudwatch-agent/config.json) to collect:
  - CPU usage (idle, user, system)
  - Memory used percentage
  - Disk used percentage
  - System logs (`/var/log/messages`)
- Metrics published under a custom namespace: **`MonitoringDemo`**

### 4. SNS Topic & Subscription
- Created an SNS topic (`monitoring-demo-alerts`)
- Subscribed an email endpoint and confirmed the subscription

### 5. CloudWatch Alarm
- Created an alarm on the `cpu_usage_idle` metric
- Condition: triggers when idle CPU drops **below 30%** (i.e., CPU usage exceeds ~70%) for 1 evaluation period
- Alarm action wired to the SNS topic for automated email alerts

### 6. CloudWatch Dashboard
- Built a 3-widget dashboard visualizing CPU, memory, and disk usage in a single view

---

## Testing

To validate the alerting pipeline end-to-end, a controlled load test was performed using [`stress-test.sh`](./scripts/stress-test.sh), which uses the Linux `stress` utility to spike CPU usage for a configurable duration.

```bash
chmod +x stress-test.sh
./stress-test.sh 300   # generates CPU load for 300 seconds
```

**Test flow:**
1. Script generates load on 2 CPU cores
2. CloudWatch Agent reports the drop in `cpu_usage_idle` within ~1-2 minutes
3. CloudWatch Alarm transitions from `OK` → `In alarm`
4. SNS publishes a notification to the subscribed email
5. Email received confirming the alert — validating the full pipeline

---

## Results

✅ Custom metrics (CPU, memory, disk) successfully published to CloudWatch under a custom namespace
✅ System logs correctly forwarded to CloudWatch Logs
✅ Alarm correctly transitioned states based on real-time load
✅ End-to-end notification delivered via SNS during a live stress test
✅ Centralized dashboard providing single-pane-of-glass visibility

**Dashboard:**
![CloudWatch Dashboard](./screenshots/Dashboard.png)

**Alert Email:**
![SNS Alert Email](./screenshots/sns-alert-email.jpeg)

---

## Challenges Faced

- **Metric selection for the alarm:** Initially configured the alarm on `cpu_usage_system`, which stayed flat during the stress test since the `stress` tool loads user-space CPU, not system/kernel CPU. Resolved by switching the alarm to `cpu_usage_idle` with an inverted threshold logic (`< 30%` instead of `> 70%`).
- **Missing log file on Amazon Linux 2023:** `/var/log/messages` doesn't exist by default on AL2023 since it uses `systemd journal`. Installed and enabled `rsyslog` to generate the expected log file, then restarted the CloudWatch Agent to pick it up.
- **Windows SSH key permissions:** The downloaded `.pem` file had overly open permissions on Windows, triggering an "UNPROTECTED PRIVATE KEY FILE" error. Fixed using `icacls` to restrict access to the current user only.

---

## What I Learned

- How to configure and deploy the CloudWatch Agent for custom OS-level metrics beyond AWS's default EC2 metrics
- Designing IAM roles with least-privilege access for EC2 workloads
- Building and tuning CloudWatch Alarms, including troubleshooting metric selection and threshold logic
- Setting up SNS for automated, event-driven notifications
- End-to-end testing of an observability pipeline using controlled load generation
- Practical AWS Free Tier cost-management habits (stopping instances when idle, monitoring resource usage)

---

## Future Improvements

- [ ] Automate the entire setup using **Terraform** for full Infrastructure as Code reproducibility
- [ ] Add a Lambda function triggered by the alarm to perform automated remediation (e.g., restart service, scale out)
- [ ] Extend monitoring to multiple EC2 instances / an Auto Scaling Group
- [ ] Add log-based metric filters (e.g., alert on `ERROR` keyword frequency in logs)
- [ ] Integrate with Slack via SNS → Lambda for richer notification formatting

---

## Author

Built as a hands-on AWS learning project to gain practical experience with CloudWatch, SNS, and observability best practices.
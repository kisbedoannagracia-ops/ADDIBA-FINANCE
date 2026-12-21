# Incident response and recovery — GROUPE ADDIBA

Operational baseline aligned to NIST Cybersecurity Framework 2.0. This runbook is a process control, not a claim of certification or completed operational testing.

## Scope
Applies independently to ADDIBA and ADDIBA FINANCE, their GitHub repositories, application services, Supabase projects, APIs, identity systems, data stores, and approved providers.

## Roles
- Incident coordinator: founder or explicitly delegated person.
- Technical responder: authorized maintainer for the affected component.
- Data/privacy and legal contact: designated adviser when personal, financial, or regulated data may be involved.
- Communications: founder-approved spokesperson. Do not publish unverified claims.

## Severity
- Critical: suspected account takeover, unauthorized financial operation, exposed production secret, broad data disclosure, or integrity failure.
- High: confirmed privilege escalation, cross-tenant data access, exploitable API flaw, or service-wide outage.
- Medium: limited security weakness with no evidence of exploitation.
- Low: non-exploitable defect or hardening opportunity.

## Response sequence
1. **Govern / Identify:** record reporter, UTC time, affected platform, systems, data categories, severity, evidence location, and incident owner. Preserve logs and relevant commit/workflow identifiers.
2. **Protect / Contain:** restrict access to the affected component using the least disruptive approved measure. Revoke exposed credentials through the provider console; never paste secrets into issues, logs, or this repository. Do not delete evidence.
3. **Detect / Analyze:** establish scope, timeline, affected accounts/tenants, entry vector, and whether confidentiality, integrity, or availability was affected. Use read-only investigation first.
4. **Respond:** assign an owner, document decisions, notify the founder and appropriate advisers, and follow applicable provider/regulatory notification obligations after qualified review.
5. **Recover:** restore from a verified clean backup or known-good release; rotate affected credentials; validate authorization boundaries, data integrity, monitoring, and service health before reopening access.
6. **Learn:** document root cause, impact, evidence, corrective actions, owners, deadlines, and regression tests. Track each action in the central compliance register.

## Evidence record
For every incident retain: incident ID, timestamps (UTC), reporter, affected assets, severity, observed facts versus hypotheses, evidence references and hashes where practical, containment decisions, approvals, notifications, recovery validation, root cause, corrective PRs, and closure approval.

## Financial safety constraints
ADDIBA FINANCE must not initiate or resume real-money activity solely because an incident is closed. Provider authorization, regulatory/legal review, reconciliation, fraud controls, and explicit operational approval remain prerequisites. Never use production customer funds or data for test scenarios.

## Exercise and review
Run tabletop exercises before relying on this process operationally and after material architecture changes. Test backup restoration in an isolated environment. Record exercise date, participants, scenario, outcomes, gaps, and remediation owners. Review this runbook at least quarterly.

## NIST CSF 2.0 mapping
- Govern: roles, severity, approvals, obligations, and review cadence.
- Identify: asset, data, tenant, and impact inventory.
- Protect: access restriction, credential rotation, and least-disruptive containment.
- Detect: log preservation, scope analysis, and monitoring.
- Respond: ownership, communications, evidence, and corrective actions.
- Recover: verified restoration, integrity checks, service validation, and lessons learned.

## Limitations
This runbook does not itself provide 24/7 monitoring, automated incident detection, legal advice, tested backups, or proof of regulatory compliance. Those capabilities require configuration, accountable operators, and recorded exercises.

# GCP Pub/Sub backlog investigation and remediation

This lab investigates message accumulation and processing delays in a controlled Google Cloud Pub/Sub workflow. It separates evidence collection, LLM decision selection, approved remediation, and verification.

All committed resource values are placeholders. Supply the real project, region, subscription, Cloud Run service, expected endpoint, and service-account identity at runtime. Supply `gcp_access_token` as a protected, short-lived secret; never commit or print it.

## Files

| File | Purpose |
|---|---|
| `investigation.yml` | Read-only collection of Pub/Sub configuration, Cloud Run configuration, and Cloud Monitoring time series |
| `remediation-restore-push.yml` | Restores the approved push endpoint and OIDC identity |
| `remediation-scale-subscriber.yml` | Raises the approved Cloud Run maximum from 1 to 5 only |
| `llm/remediation-selection-prompt.md` | Selects exactly one guarded action from collected evidence |
| `llm/response-schema.json` | Enumerates the three permitted decisions |

## Controlled lab scope

- Create a dedicated test topic and subscription.
- Publish messages carrying unique IDs and record subscriber processing and acknowledgement logs.
- Demonstrate normal delivery.
- Stop or slow the subscriber and publish a bounded batch.
- Capture unacknowledged-message count and oldest-unacknowledged-message age.
- Resume successful processing and confirm backlog recovery.
- Optionally test dead-letter forwarding after verifying Pub/Sub service-agent IAM.
- Record evidence and delete lab resources after the exercise.

## Common causes and guarded responses

| Cause | Investigation evidence | Approved response |
|---|---|---|
| Wrong delivery configuration | Expected mode is push and actual endpoint/OIDC settings are missing or different | Restore the approved push configuration |
| Missing invocation permission | Push responses show 401/403; inspect identity, audience, and Cloud Run Invoker binding | Use a separate authorized IAM workflow |
| Subscriber overloaded | Backlog grows, successful requests are slow, and instances repeatedly reach max 1 | Raise max instances from 1 to 5 |
| Faulty deployment | New 5xx responses correlate with a revision | Route back only through a separately reviewed rollback |
| Downstream failure | Logs show database/API timeouts or rate limits | Recover the dependency or escalate |
| Processing exceeds ACK deadline | Processing duration and redelivery evidence exceed the deadline | Review deadline or application performance |
| Poison message | Specific IDs repeatedly fail while others succeed | Verify DLQ forwarding and isolate for controlled reprocessing |
| Endpoint unreachable | Delivery evidence shows reachability or ingress failure | Restore a known-good endpoint/network configuration |

## Decision flow

1. Run `investigation.yml`.
2. Pass only its final structured report to the LLM selector.
3. Accept only `RESTORE_PUSH`, `INCREASE_CAPACITY`, or `NO_ACTION`.
4. Require operator review before running the matching remediation.
5. Rerun the investigation and verify backlog direction, oldest-message age, request outcomes, and subscriber logs.

## Safety behavior

- Investigation is read-only.
- Empty or unavailable metrics are evidence gaps, not zeroes.
- Push restoration requires explicit expected push mode and positive fresh backlog.
- Scaling requires correct push configuration plus sustained pressure evidence.
- Scaling is blocked while Cloud Run is reconciling and never exceeds 5.
- The remediation playbooks do not alter IAM, concurrency, topics, subscriptions, or messages.
- `no_log: true` protects access tokens and API response details from routine output.
- A successful API response is not proof of message recovery; verification remains mandatory.

## Acceptance criteria

- Normal processing and acknowledgements are demonstrated.
- A controlled interruption produces an observable backlog.
- Backlog count and oldest-message age are captured.
- Resumed processing clears the bounded backlog.
- Subscriber logs contain the expected message IDs.
- If enabled, the DLQ extension demonstrates forwarding and controlled recovery.
- Lab resources are removed and findings are documented.

## Validation

Run syntax checks before execution:

```bash
ansible-playbook investigation.yml --syntax-check
ansible-playbook remediation-restore-push.yml --syntax-check
ansible-playbook remediation-scale-subscriber.yml --syntax-check
```

The selector input reference `{{ tasks.node_8.output }}` is automation-platform specific. Change it only if the investigation node has a different identifier.

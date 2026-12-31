---
title: "microCD: a GitOps delivery pattern you can read in one sitting"
authors: ["Francisco Javier Jiménez Gómez"]
affiliation: "Brisecom / LAIA Project"
date: 2026-12-31
version: "1.0"
status: "Draft"
order: 30
topic: "GitOps, CI/CD, delivery pipelines, git hooks, REST, Kubernetes, self-hosting"
tags: ["GitOps", "CI/CD", "git hooks", "Kubernetes", "k0s", "REST", "self-hosting", "microCD"]
keywords: ["microCD", "post-receive hook", "REST listener", "kubectl apply", "GitOps without platform", "delivery pipeline", "vendored-free CI/CD"]
doi: "10.5281/zenodo.25842865"
license: "CC BY-NC-SA 4.0"
---

# microCD: a GitOps delivery pattern you can read in one sitting

<!-- doi:start -->
> **DOI:** [10.5281/zenodo.25842865](https://doi.org/10.5281/zenodo.25842865) · Zenodo · cite this version
<!-- doi:end -->

**Whitepaper · Francisco Javier Jiménez Gómez · BRISECOM S.L. · 2026-12-31**
ORCID: [0009-0007-1082-431X](https://orcid.org/0009-0007-1082-431X)

> Companion article: <https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/>

## Abstract

Most CI/CD systems solve "git push → deploy" by onboarding a platform:
controllers, CRDs, agents, a database, a UI. On small clusters and
self-hosted infrastructure these platforms often cost more attention than the
applications they deploy. **microCD** is a delivery pattern that keeps the
contract to what a git server and HTTP already provide: a standard
`post-receive` hook calls a REST endpoint, and that endpoint runs the action
— here `make k0s-deploy` (`kubectl apply`). The entire implementation is three
files in the repository and a container built from the project itself.

This paper describes the pattern, its reference implementation on a k0s
Raspberry Pi cluster, its properties, its limits, and how to reproduce it with
any git server and any Kubernetes distribution.

## 1. Problem

A `git push` should be able to end in `kubectl apply`. The mainstream answers:

| Approach | What you adopt | What you pay |
|---|---|---|
| Argo CD / Flux | A reconciliation platform (CRDs, controllers, RBAC, UI) | Operational surface; a platform to learn and upgrade |
| Drone / Jenkins / GitLab CI | A CI server (agents, plugins, database) | A service to keep alive; CI does not deploy by itself |
| Hand-rolled webhook | A web endpoint of your own | You must design the contract and keep it generic |

The first two add a *platform* — a thing with its own lifecycle — to run what
is ultimately one command. The third is only as good as its contract: a
proprietary webhook payload ties the hook to the forge; an inline shell in
the hook ties the deployment to the server that hosts the repository.

## 2. The microCD pattern

Three roles, two standard contracts:

1. **Event** — a git hook. `hooks/post-receive` is part of git itself; it
   receives `<old> <new> <ref>` on stdin on every push, on any git server
   (bare repo, Gitea, GitHub Enterprise, GitLab, ...).
2. **Reaction** — a REST listener. A small HTTP service that accepts
   `POST /hook` (optionally authenticated with a shared secret) and triggers
   the action. It is the only piece that knows *what* to do; it can be replaced
   by anything that speaks HTTP.
3. **Action** — what the project already knows how to do: `make`.

The hook does not parse the payload and does not run the deploy: it calls the
listener. The listener does not know about git beyond "a push happened on the
main branch": it runs the project's deploy script. The deploy script is the
same code a human invokes; if the pipeline misbehaves, it is reproducible by
hand with one command.

```mermaid
sequenceDiagram
    autonumber
    actor Dev as Developer
    participant Git as Git server (bare repo)
    participant Hook as hooks/post-receive
    participant API as REST listener (:8085)
    participant Act as make k0s-deploy

    Dev->>Git: git push
    Git->>Hook: stdin: old new ref
    Hook->>API: POST /hook (JSON, optional secret)
    API-->>Hook: 200 accepted
    API->>Act: run scripts/gitops-deploy.sh
    Act-->>API: exit code + log
```

```mermaid
flowchart LR
    A[git push] --> B[hooks/post-receive]
    B -->|"curl POST $GITOPS_HOOK_URL"| C["REST listener<br/>POST /hook"]
    C --> D{manifests changed?}
    D -->|yes| E[make k0s-deploy → kubectl apply]
    D -->|no| F[record commit, done]
    E --> G[(cluster)]
```

## 3. Reference implementation

The implementation lives in the cluster repository (`k0s/gitops/`,
`scripts/gitops-*.sh|py`, `k0s/manifests/65-gitops.yaml`). It is made of:

| Piece | Size | Role |
|---|---|---|
| `k0s/gitops/post-receive` | ~25 lines of shell | the standard hook: reads the pushed refs, calls the listener |
| `scripts/gitops-webhook.py` | ~80 lines of Python (stdlib only) | the REST listener: `POST /hook`, optional `X-Gitea-Signature-token` check, runs the deploy script |
| `scripts/gitops-deploy.sh` | ~60 lines of shell | the decision: `git fetch`; if `k0s/manifests/` changed → `make k0s-deploy` |
| `scripts/webhook/Dockerfile` | ~20 lines | builds the listener container from the project itself |
| `k0s/manifests/65-gitops.yaml` | 1 Deployment + 1 Service | runs the listener in the `ci` namespace on the cluster |

**The hook** (`hooks/post-receive`, copied into the bare repository; on Gitea
the repository's generated hook is moved to `post-receive.d/gitea` so its own
notifications keep firing) only does:

```bash
curl -fsS -m 10 -X POST -H "X-Gitea-Signature-token: ${SECRET}" \
  -H "Content-Type: application/json" -d '{"ref":"refs/heads/master"}' "$URL"
```

**The listener** is a `http.server.HTTPServer` from the Python standard
library. It answers `GET /hook` (health) and `POST /hook` (event), rejects
unknown refs, runs `scripts/gitops-deploy.sh` with a 300 s timeout, and returns
the last 2000 bytes of the deploy log in the HTTP response — so the caller
sees why a deploy failed. It is packaged as `gitops-webhook:latest` and runs
as a Deployment/Service in the `ci` namespace. The Service URL,
`http://gitops-webhook.ci.svc:8085/hook`, is what the hook calls.

**The deploy** (`scripts/gitops-deploy.sh`) is deliberately dumb: it fetches,
compares `k0s/manifests/` between the last applied commit and the new one, and
runs `make k0s-deploy` only when there is something to apply. It is
idempotent: applying the same manifests twice changes nothing.

There is no daemon, no controller, no CRD, no database, no systemd unit. The
only persistent state is one line in `/var/lib/gitops-deploy/last-commit`.

## 4. Properties

- **Tiny.** The whole pipeline is ~250 lines across five files; every line can
  be read in an afternoon.
- **Contract-based.** The event is git's own hook; the call is plain HTTP. Any
  git server can emit it; any HTTP endpoint can receive it.
- **No platform.** Nothing runs on the side. If the listener is down, a push
  still succeeds; the next push catches up.
- **Reproducible by hand.** `make gitops` runs the same deploy path a human
  would run.
- **Container-native.** The listener is a container built from the project's
  own `Dockerfile`, deployable locally (`make webhook-run`) or in Kubernetes
  (`65-gitops.yaml`).

## 5. Limits and non-goals

- **No continuous reconciliation.** If someone edits a manifest on the cluster
  without pushing, microCD does not notice. Drift detection is a separate
  concern (this cluster runs an explicit drift check).
- **Delivery after acceptance.** The deploy runs after the push is accepted;
  a broken manifest is only caught by the apply itself. Gate it in CI if you
  need prevention.
- **Scale.** One repository, one branch, one listener: fine for small
  infrastructure. For multi-tenant promotion pipelines with approvals, use a
  platform.

## 6. Reproducing it

1. Copy `k0s/gitops/post-receive` to `<repo>.git/hooks/post-receive` on the
   git server (and, on Gitea, move the generated script to
   `post-receive.d/gitea`).
2. Build and run the listener: `make webhook-build && make webhook-run`
   locally, or apply `k0s/manifests/65-gitops.yaml` in Kubernetes.
3. Point `GITOPS_HOOK_URL` (in the hook) at the listener URL.
4. `git push` and read the deploy log in the listener output.

## License and citation

Text licensed **CC BY-NC-SA 4.0**. Cite as: Jiménez Gómez, Francisco Javier.
**microCD: a GitOps delivery pattern you can read in one sitting**. BRISECOM
S.L., 2026-12-31. Companion article:
<https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/>.

## Appendix — illustrations

- Whitepaper with illustrated flow (SVG/PNG) in the cluster repository:
  `docs/english/img/microcd-infographic.png` and `docs/english/img/microcd-flow.png`.

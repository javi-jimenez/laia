---
title: "microCD: a GitOps pipeline small enough to read in one sitting"
date: 2026-12-31
status: Published
topic: GitOps, CI/CD, k0s, Kubernetes, git hooks, REST, microCD, self-hosting
blog: https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/
doi: 10.5281/zenodo.25828856
zenodo: https://zenodo.org/records/25828856
authors: [Francisco Javier Jiménez Gómez]
affiliation: Brisecom SL / LAIA Project
license: CC BY-NC-SA 4.0
version: 1.0
---
> **Published:** <https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/> · **DOI:** [10.5281/zenodo.25828856](https://doi.org/10.5281/zenodo.25828856) · **Archived at:** <https://zenodo.org/records/25828856>

When I say "the cluster deploys itself when I push", people usually picture a
large dashboard. A control plane with CRDs, controllers, reconcilers and a
web UI. On my Raspberry Pi cluster, the whole pipeline is smaller than the
YAML that describes a single web application.

The name I have given this pattern is **microCD**: a delivery pipeline with no
platform behind it — only a standard git hook, one small REST service and the
build tool that is already in the repository.

## What microCD is

A `git push` has to end in `kubectl apply`. The question is how many moving
parts we add between those two points. Argo CD and Flux answer "many": they
synchronise a whole cluster state from a git repository, continuously, with
their own CRDs, controllers and RBAC model. Drone and Jenkins answer "some":
they are CI servers with agents, plugins and a database. Both are fine
answers — they are simply *platforms*: mostly generic, often heavy, and hard
to adapt when the workflow is unusual.

microCD answers "three":

1. **A standard git hook**, `hooks/post-receive`. No platform API, no
   webhook-in-JSON-with-20-fields. The hook receives `<old> <new> <ref>` on
   stdin, and that is the whole event.
2. **A REST listener** — an HTTP endpoint of your own. `POST /hook` receives
   the event, decides whether anything needs doing and runs the action.
3. **The action** — here, `make k0s-deploy` (a `kubectl apply` over the
   manifests). A one-line execution, on the same machine.

There is no daemon, no controller, no operator. The hook can call *any* URL
that speaks HTTP; the listener can do *anything* with the event: deploy,
validate, rebuild, notify. The contract is the REST call, and the contract is
the standard hook. Everything else is replaceable.

## The flow

```text
git push
  → hooks/post-receive (standard git hook)
  → curl -X POST http://gitops-webhook.ci.svc:8085/hook
  → REST listener: POST /hook
  → scripts/gitops-deploy.sh  (git fetch → make k0s-deploy)
  → kubectl apply
```

Five lines, four of them are identifiers you can `cat`.

The hook is the same file on any git server: `hooks/post-receive` inside the
bare repository. On a plain `git init --bare` server you drop it in; on Gitea
you put it in the same place (the code Gitea had generated there moves to
`hooks/post-receive.d/gitea`, so its own notifications keep working). Nothing
in the hook is specific to a forge or a platform.

The listener is a single Python file using only the standard library — no
framework, no dependency. It listens on one port, accepts `POST /hook`, checks
the optional shared secret, and runs the deploy script. It runs as a container
of the project itself: locally with `make webhook-run`, in the cluster as a
plain Deployment and Service (its URL is what the hook calls).

The action is the same `make` target a human would run. No new abstraction:
if the pipeline misfires, you reproduce it by hand with one command.

## Why "micro"

Because of what you can verify in an afternoon:

- **size** — the hook is ~25 lines of shell, the listener ~90 lines of Python,
  the deploy ~60 lines of shell.
- **no state** — the only state is the last commit deployed
  (`/var/lib/gitops-deploy/last-commit`). No database, no leader election, no
  reconciliation loop.
- **no control plane** — nothing keeps running on the side. If the listener is
  down, the push still succeeds; the next push (or the timer) catches up.
- **semantics** — the event is a git hook, not a proprietary payload. Works
  the same with any bare repository, self-hosted forge or a plain `git push`.

The promise is not "easier than Argo CD". It is: *a pipeline you can read in
one sitting, and explain to someone in five minutes*. That is what "micro"
means here: not fewer features, but fewer parts that can fail silently.

## What it is not

microCD is not a continuous reconciliation system. It does not loop waiting
for drift; if someone edits a manifest on the cluster and nobody pushes, it
will not notice (a separate drift check can — and in this cluster, it does).
It does not protect you from a broken push: the deploy runs *after* the push
has been accepted. It is delivery by trigger, not convergence by controller.

If your org needs permission pipelines, multi-environment promotion with
approvals, or 50 teams pushing in parallel, use a platform. microCD is for
small clusters, personal infrastructure and teams where the whole
configuration already lives in one repository and a restart is a `kubectl
apply`.

## Why it fits the Raspberry Pi cluster

The k0s cluster on four Raspberry Pis runs the same pipeline on the same
machines it deploys to: the Gitea server holds the repository, the listener is
a pod next to the control plane, the kubeconfig is a file in the repository
mount. One `git push` is all it takes. The entire "CI/CD platform" is three
files in the repository and one container that is built from the project
itself — no SaaS, no external service, no vendor.

Simplicity is not a lack of ambition. It is a design choice: the parts you
can read are the parts you can fix at midnight.

## Whitepaper

The full technical whitepaper of this pattern — architecture, properties,
limits and how to reproduce it — is archived with its own DOI:

- Jiménez Gómez, Francisco Javier. *microCD: a GitOps delivery pattern you can
  read in one sitting*. BRISECOM S.L., 2026-12-31.
  DOI: [10.5281/zenodo.25842865](https://doi.org/10.5281/zenodo.25842865)
- Illustrated flow and English project documentation (cluster repository):
  `docs/english/` — whitepaper, project docs, infographic.

## Cite this article

> Jiménez Gómez, Francisco Javier. *microCD: a GitOps pipeline small enough to
> read in one sitting*. BRISECOM S.L., 2026-12-31.
> Blog article: <https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/>
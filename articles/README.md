# LAIA Articles & Notes

Readable versions, notes and short pieces produced by the **LAIA Ethical
Artificial Intelligence** project and its collaborators at Brisecom.

A whitepaper in [`../whitepapers/`](../whitepapers/README.md) is the formal
argument: abstract, methodology, boundary conditions, references. An article is
the same idea written to be read without the apparatus — usually published first
on the blog, then archived here verbatim so the repository holds the whole
output and not only the formal half.

Both carry a DOI, but they do not share the machinery:

| | Whitepaper | Article |
|:--|:--|:--|
| Lives in | `whitepapers/` | `articles/` |
| Numbered (`WP N`) | yes, pinned by citations | no |
| PDF in the GitHub release | yes | no — the DOI record holds it |
| DOI minted by | `make zenodo-publish` | the publication step, at first release |

## Index

> The canonical, always-current version of each piece is the one on the blog.
> The copy here is the archived snapshot of what was published, with its DOI.

<!-- articles-index:start -->
| Date | Article | Topic | Where | DOI |
|------|---------|-------|-------|-----|
| 2026-12-31 | [microCD: a GitOps pipeline small enough to read in one sitting](2026-12-31-microcd-gitops-you-can-read.md) | GitOps, CI/CD, k0s, Kubernetes, git hooks, REST, microCD, self-hosting | [Blog](https://jimenezgomez.org/blog/2026-12-31-microcd-gitops-you-can-read/) | [10.5281/zenodo.25828856](https://doi.org/10.5281/zenodo.25828856) |
| 2026-12-15 | [The /128 That Wasn't: An IPv6 Island Inside a Single /64](2026-12-15-ipv6-island-inside-a-single-64.md) | IPv6, NDP proxy, NAT66, SLAAC, CPE, WireGuard, self-hosting | [Blog](https://jimenezgomez.org/blog/2026-12-15-ipv6-island-inside-a-single-64/) | [10.5281/zenodo.25236804](https://doi.org/10.5281/zenodo.25236804) |
| 2026-12-03 | [From Echoes to Assimilation: The Physics of Shockwaves and the Concept of Meteoectasis](2026-12-03-echoes-to-assimilation-shockwaves.md) | planetary science, impact physics, meteoectasis, shockwaves, acoustics, terminology | [Blog](https://jimenezgomez.org/blog/2026-12-03-echoes-to-assimilation-shockwaves/) | [10.5281/zenodo.24785208](https://doi.org/10.5281/zenodo.24785208) |
<!-- articles-index:end -->

## Document conventions

- **Language:** English (primary), same as the whitepapers.
- **Format:** Markdown with YAML front matter.
- **License:** CC BY-NC-SA 4.0 unless the front matter says otherwise.

### Front matter

The tables in this file and in the project [README](../README.md) are
**generated** from the front matter — do not edit them by hand.

| Field | Required | Purpose |
|:--|:--|:--|
| `title` | yes | Link text in both tables |
| `date` | yes | `YYYY-MM-DD`, the publication date |
| `blog` | yes | Canonical URL of the published piece |
| `status` | no | *Status* column (defaults to `Published`) |
| `topic` | no | Text of the *Topic* column |
| `doi` | no | DOI of the archived record |
| `zenodo` | no | Landing page of that record |
| `related` | no | Slug of the whitepaper this article explains |

Regenerate the index after adding or editing an article:

```bash
make articles         # rewrite both tables
make articles-check   # exit 1 if they are out of date (used by CI)
```

## Adding an article

Articles are normally added by the blog's own publishing step
(`make publish-article ART=<post>` in the *jimenezgomez.org* repository), which
publishes the post, mints the DOI and mirrors the result here. Doing it by hand
is the same three steps:

1. Copy the published Markdown into `articles/<slug>.md`.
2. Add the front matter above; `blog` and `doi` are mandatory for the table.
3. Run `make articles` and commit.

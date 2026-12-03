#!/usr/bin/env python3
"""Regenerate the article index tables of the repository.

``whitepapers/`` holds the formal papers, each with its own DOI minted by the
Zenodo publisher. ``articles/`` holds the *published* pieces — the readable
versions and notes that live on the blog and are archived here so the
repository stays the single place where the project's output can be found.

An article is not a whitepaper: it has no ``order`` (nobody cites "WP 25"), it
has no PDF in the GitHub release, and its DOI comes from the blog publication
rather than from ``make zenodo-publish``. It therefore gets its own table, its
own generator and its own markers, and the whitepaper tooling never sees it.

The front matter of ``articles/*.md`` is the single source of truth. This script
rewrites the table blocks delimited by the markers below in:

  * ``README.md``             (project home, short table)
  * ``articles/README.md``    (full index, with topic)

Usage:
    python3 scripts/article_index.py            # rewrite the tables
    python3 scripts/article_index.py --check    # exit 1 if out of date

Front matter fields used: ``title``, ``date``, ``status``, ``topic``, ``blog``,
``doi``, ``zenodo``.
"""

from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
ARTICLES_DIR = REPO_ROOT / "articles"

START = "<!-- articles-index:start -->"
END = "<!-- articles-index:end -->"

KEY_RE = re.compile(r"^([A-Za-z_][\w-]*):\s*(.*)$")


@dataclass(frozen=True)
class Article:
    slug: str
    title: str
    date: str
    status: str
    topic: str
    blog: str
    doi: str

    @property
    def source(self) -> str:
        return f"articles/{self.slug}.md"


def parse_front_matter(text: str) -> dict[str, str]:
    """Parse the flat ``key: value`` front matter used by these documents."""
    if not text.startswith("---"):
        return {}
    fields: dict[str, str] = {}
    for line in text.splitlines()[1:]:
        if line.strip() == "---":
            return fields
        match = KEY_RE.match(line)
        if not match:
            continue
        fields[match.group(1)] = match.group(2).strip().strip("\"'")
    raise ValueError("unterminated front matter")


def load_articles() -> list[Article]:
    articles: list[Article] = []
    for path in sorted(ARTICLES_DIR.glob("*.md")):
        if path.name == "README.md":
            continue
        fields = parse_front_matter(path.read_text(encoding="utf-8"))
        title = fields.get("title", "").strip()
        date = fields.get("date", "").strip()
        blog = fields.get("blog", "").strip()
        if not title or not date or not blog:
            raise SystemExit(
                f"error: {path.name} needs 'title', 'date' and 'blog' "
                "in its front matter"
            )
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", date):
            raise SystemExit(
                f"error: {path.name} has date '{date}'; expected YYYY-MM-DD"
            )
        articles.append(
            Article(
                slug=path.stem,
                title=title,
                date=date,
                status=fields.get("status", "Published").strip() or "Published",
                topic=fields.get("topic", "").strip(),
                blog=blog,
                doi=fields.get("doi", "").strip(),
            )
        )
    # Newest first: an article index is read in reverse chronological order.
    articles.sort(key=lambda a: (a.date, a.slug), reverse=True)
    return articles


def escape_cell(text: str) -> str:
    return text.replace("|", "\\|")


def doi_cell(article: Article) -> str:
    return f"[{article.doi}](https://doi.org/{article.doi})" if article.doi else "—"


def render_home_index(articles: list[Article]) -> str:
    rows = [
        "| Date | Article | Where | DOI |",
        "|------|---------|-------|-----|",
    ]
    for article in articles:
        rows.append(
            f"| {article.date} | [{escape_cell(article.title)}]({article.source}) "
            f"| [Blog]({article.blog}) | {doi_cell(article)} |"
        )
    return "\n".join(rows)


def render_full_index(articles: list[Article]) -> str:
    rows = [
        "| Date | Article | Topic | Where | DOI |",
        "|------|---------|-------|-------|-----|",
    ]
    for article in articles:
        rows.append(
            f"| {article.date} | [{escape_cell(article.title)}]({article.slug}.md) "
            f"| {escape_cell(article.topic) or '—'} "
            f"| [Blog]({article.blog}) | {doi_cell(article)} |"
        )
    return "\n".join(rows)


TARGETS = {
    "README.md": render_home_index,
    "articles/README.md": render_full_index,
}


def update(path: Path, table: str, write: bool) -> bool:
    """Return True if the file was out of date; write it unless ``write`` is False."""
    text = path.read_text(encoding="utf-8")
    if START not in text or END not in text:
        raise SystemExit(f"error: {path.name} is missing the markers {START} / {END}")
    head, rest = text.split(START, 1)
    _, tail = rest.split(END, 1)
    new_text = f"{head}{START}\n{table}\n{END}{tail}"
    if new_text == text:
        return False
    if write:
        path.write_text(new_text, encoding="utf-8")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Regenerate the article index tables from front matter."
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="do not write; exit 1 if any index is out of date",
    )
    args = parser.parse_args()

    articles = load_articles()
    changed = [
        name
        for name, render in TARGETS.items()
        if update(REPO_ROOT / name, render(articles), write=not args.check)
    ]

    if args.check:
        if changed:
            print("Article index is out of date in: " + ", ".join(changed))
            print("Run: make articles")
            return 1
        print(f"Article index is up to date ({len(articles)} articles).")
        return 0

    if changed:
        print(f"Updated {len(articles)} article entries in: " + ", ".join(changed))
    else:
        print(f"Article index already up to date ({len(articles)} articles).")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Builds roadmap/README.md from the "Ideas" discussions of this repository.

Votes are GitHub upvotes on each discussion (one per GitHub account).
Status comes from labels: "in progress", "planned", "done". Closed
discussions without "done" are left out (declined or duplicates).

Needs GITHUB_TOKEN and GITHUB_REPOSITORY (set by GitHub Actions).
Standard library only.
"""
import json
import os
import sys
import urllib.request
from datetime import datetime, timezone

REPO = os.environ.get("GITHUB_REPOSITORY", "iamtulioleite/scalefy-workspaces-releases")
TOKEN = os.environ["GITHUB_TOKEN"]
OWNER, NAME = REPO.split("/")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "README.md")

QUERY = """
query($owner: String!, $name: String!, $cursor: String) {
  repository(owner: $owner, name: $name) {
    discussionCategory(slug: "ideas") { id }
    discussions(first: 100, after: $cursor, orderBy: {field: CREATED_AT, direction: DESC}) {
      pageInfo { hasNextPage endCursor }
      nodes {
        number title url upvoteCount closed createdAt
        category { slug }
        comments { totalCount }
        labels(first: 10) { nodes { name } }
      }
    }
  }
}
"""


def graphql(variables):
    req = urllib.request.Request(
        "https://api.github.com/graphql",
        data=json.dumps({"query": QUERY, "variables": variables}).encode(),
        headers={"Authorization": f"bearer {TOKEN}", "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = json.load(resp)
    if data.get("errors"):
        sys.exit(f"GraphQL error: {data['errors']}")
    return data["data"]["repository"]


def fetch_ideas():
    ideas, cursor = [], None
    while True:
        repo = graphql({"owner": OWNER, "name": NAME, "cursor": cursor})
        page = repo["discussions"]
        ideas += [d for d in page["nodes"] if d["category"]["slug"] == "ideas"]
        if not page["pageInfo"]["hasNextPage"]:
            return ideas
        cursor = page["pageInfo"]["endCursor"]


def status(d):
    labels = {l["name"].lower() for l in d["labels"]["nodes"]}
    if "done" in labels:
        return "done"
    if d["closed"]:
        return None
    if "in progress" in labels:
        return "in progress"
    if "planned" in labels:
        return "planned"
    return "suggested"


def clean(title):
    return title.replace("|", "\\|").replace("\n", " ").strip()


def table(items):
    if not items:
        return "_Nothing here yet._\n"
    rows = ["| Votes | Suggestion | Comments |", "|---:|---|---:|"]
    for d in items:
        rows.append(f"| **{d['upvoteCount']}** | [{clean(d['title'])}]({d['url']}) | {d['comments']['totalCount']} |")
    return "\n".join(rows) + "\n"


def main():
    groups = {"in progress": [], "planned": [], "suggested": [], "done": []}
    for d in fetch_ideas():
        s = status(d)
        if s:
            groups[s].append(d)
    for key, items in groups.items():
        items.sort(key=lambda d: (-d["upvoteCount"], d["createdAt"]))
    base = f"https://github.com/{REPO}"
    body = f"""# Scalefy Workspaces — Roadmap

What's being built, what's next and what people ask for most.
Suggestions come from the app (**Suggest an Improvement…** in the menu) and from
[Ideas]({base}/discussions/categories/ideas).

**Vote:** open a suggestion and click ▲ (sign in to GitHub; one vote per account).
**Suggest:** [new idea]({base}/discussions/new?category=ideas).

## 🚧 In progress
{table(groups["in progress"])}
## 🗓️ Planned
{table(groups["planned"])}
## 💡 Most voted suggestions
{table(groups["suggested"])}
## ✅ Done
{table(groups["done"][:30])}
<sub>Updated automatically from the discussions, sorted by votes. Last update: {datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")}.</sub>
"""
    old = open(OUT, encoding="utf-8").read() if os.path.exists(OUT) else ""
    # Don't commit when only the timestamp changed.
    strip = lambda s: s.rsplit("Last update:", 1)[0]
    if strip(old) == strip(body):
        print("Roadmap unchanged")
        return
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(body)
    print("Roadmap updated")


if __name__ == "__main__":
    main()

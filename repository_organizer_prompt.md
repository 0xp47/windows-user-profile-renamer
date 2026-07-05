# GitHub Repository Organizer Prompt & Toolkit 📁

This guide contains a reusable AI prompt and python scripts that you can run in the future to automatically analyze and update your GitHub repositories with high-quality descriptions and tags (topics).

---

## 🤖 Reusable AI Prompt
Copy and paste this prompt to any coding agent (like Google Antigravity) to repeat this task:

```text
Please analyze all my GitHub repositories, generate clean, short descriptions (under 150 characters) and professional topics (tags), and apply them via the GitHub API.

Specifically:
1. Query my cached Git credentials using `git credential fill` to get a valid GitHub personal access token.
2. Fetch a list of all repositories owned by me, along with their README content and primary languages.
3. Formulate highly descriptive, concise descriptions and select relevant topics (e.g. frameworks, tools, domain tags).
4. Run API calls to update the repository properties (PATCH /repos/{owner}/{repo}) and topics (PUT /repos/{owner}/{repo}/topics) for all of them.
```

---

## 🛠️ Automated Python Toolkit

If you prefer to run it manually via Python, you can use these two scripts.

### 1. Step 1: Scan Repositories (`fetch_all_repos.py`)
This script retrieves your repository information and README files, and saves them to `repos_info.json`.

```python
import json
import urllib.request
import base64
import subprocess

# 1. Automatically fetch the cached github token using Git Credential Manager
try:
    proc = subprocess.run(
        ["git", "credential", "fill"],
        input=b"url=https://github.com\n",
        capture_output=True,
        check=True
    )
    lines = proc.stdout.decode("utf-8").splitlines()
    token = None
    for line in lines:
        if line.startswith("password="):
            token = line.split("=")[1]
            break
except Exception as e:
    print("Could not fetch token from Git Credential Manager. Please configure it manually.")
    token = input("Enter your GitHub Personal Access Token: ")

if not token:
    print("Token is required.")
    exit(1)

headers = {
    "Authorization": f"token {token}",
    "Accept": "application/vnd.github.v3+json",
    "User-Agent": "repo-organizer"
}

def get_repos():
    url = "https://api.github.com/user/repos?type=owner&per_page=100"
    req = urllib.request.Request(url, headers=headers)
    try:
        with urllib.request.urlopen(req) as response:
            return json.loads(response.read().decode("utf-8"))
    except Exception as e:
        print("Error fetching repos:", e)
        return []

def get_readme(owner, repo):
    url = f"https://api.github.com/repos/{owner}/{repo}/readme"
    req = urllib.request.Request(url, headers=headers)
    try:
        with urllib.request.urlopen(req) as response:
            data = json.loads(response.read().decode("utf-8"))
            content_b64 = data.get("content", "")
            content = base64.b64decode(content_b64).decode("utf-8", errors="ignore")
            return content[:1000] # Return first 1000 characters
    except Exception:
        return ""

def main():
    repos = get_repos()
    print(f"Found {len(repos)} repositories.")
    results = []
    for r in repos:
        name = r["name"]
        owner = r["owner"]["login"]
        desc = r.get("description") or ""
        topics = r.get("topics") or []
        lang = r.get("language") or ""
        
        readme_snippet = get_readme(owner, name)
        results.append({
            "name": name,
            "owner": owner,
            "description": desc,
            "topics": topics,
            "language": lang,
            "readme": readme_snippet
        })
        print(f"Fetched info for {name}")

    with open("repos_info.json", "w", encoding="utf-8") as f:
        json.dump(results, f, indent=2, ensure_ascii=False)
    print("\nSaved info to repos_info.json. Feed this file to an AI to generate the mapping, or fill it out manually.")

if __name__ == "__main__":
    main()
```

---

### 2. Step 2: Apply Updates (`update_all_repos_meta.py`)
Feed the generated JSON to the AI, ask it to output a updated mapping, and run this script to update them on GitHub:

```python
import json
import urllib.request
import subprocess

# Fetch GitHub Token
proc = subprocess.run(
    ["git", "credential", "fill"],
    input=b"url=https://github.com\n",
    capture_output=True,
    check=True
)
token = next(line.split("=")[1] for line in proc.stdout.decode("utf-8").splitlines() if line.startswith("password="))

headers = {
    "Authorization": f"token {token}",
    "Accept": "application/vnd.github.v3+json",
    "User-Agent": "repo-organizer"
}

# Add your repository names, new descriptions, and tags here
repo_updates = {
    "example-repo": {
        "description": "Short description goes here.",
        "topics": ["topic1", "topic2", "topic3"]
    }
}

def update_repo(repo_name, data):
    owner = "0xp47" # Replace with your GitHub username
    
    # 1. Update Description
    url_repo = f"https://api.github.com/repos/{owner}/{repo_name}"
    payload_repo = {"description": data["description"]}
    req_repo = urllib.request.Request(
        url_repo,
        data=json.dumps(payload_repo).encode("utf-8"),
        headers=headers,
        method="PATCH"
    )
    try:
        with urllib.request.urlopen(req_repo) as resp:
            print(f"[{repo_name}] Description updated successfully. Status: {resp.status}")
    except Exception as e:
        print(f"[{repo_name}] Failed to update description: {e}")
        
    # 2. Update Topics
    url_topics = f"https://api.github.com/repos/{owner}/{repo_name}/topics"
    headers_topics = headers.copy()
    headers_topics["Accept"] = "application/vnd.github.mercy-preview+json"
    payload_topics = {"names": data["topics"]}
    req_topics = urllib.request.Request(
        url_topics,
        data=json.dumps(payload_topics).encode("utf-8"),
        headers=headers_topics,
        method="PUT"
    )
    try:
        with urllib.request.urlopen(req_topics) as resp:
            print(f"[{repo_name}] Topics updated successfully. Status: {resp.status}")
    except Exception as e:
        print(f"[{repo_name}] Failed to update topics: {e}")

def main():
    for repo, data in repo_updates.items():
        print(f"Starting update for {repo}...")
        update_repo(repo, data)

if __name__ == "__main__":
    main()
```

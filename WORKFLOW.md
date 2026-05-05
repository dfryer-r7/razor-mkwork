# Global Steering: Repository & Tooling Guide

### 🗺️ Workspace Architecture
This workspace follows a **Feature-Centric Worktree** layout to maintain clean boundaries while allowing unified context.

* **`/master/`**: Contains the primary clones of all repositories. These are the "Source of Truth" for the `main` branches. **Do not perform feature work here.**
* **`/worktrees/`**: Contains active feature workspaces. Each subdirectory is named after a Git branch (e.g., `worktrees/JIRA-123/`).

### 🛠️ Tooling: `mkwork`
We use a custom utility called `mkwork` to manage this environment.
* **Usage**: `mkwork <branch-name> [repo1 repo2 ...]`
* **Function**: 
    1.  Checks if repos exist in `master/` (clones them via `gh` if missing).
    2.  Creates/links Git worktrees in `worktrees/<branch-name>/<repo>`.
    3.  Generates a **Root Aggregator POM** at `worktrees/<branch-name>/pom.xml`.

### 🤖 Kiro Behavior & Context
When Kiro is active within a feature directory (`worktrees/<branch-name>/`):

1.  **Project Root**: The `pom.xml` at the root of the feature folder is a **Maven Aggregator**. Use this to understand the relationship between the included repositories.
2.  **Cross-Repo Awareness**: Treat all subdirectories within the feature folder as part of a single unified project. If a change in a "common" library repo affects an "app" repo, propose changes for both simultaneously.
3.  **Dependency Resolution**: Prioritize local workspace resolution. If `repo-b` depends on `repo-a`, Kiro should assume the version in the sibling directory is the target for development, rather than the version in the remote Maven repository.
4.  **Worktree Integrity**: When suggesting git commands, assume the user is in a worktree. Do not suggest switching branches via `git checkout` within a worktree; instead, assume the directory *is* the branch.
5.  **New Repositories**: If Kiro identifies that a task requires a repository not currently in the worktree, it should instruct the user to run: `mkwork <current-branch> <missing-repo>`.

# Razor MkWork

Managing multi-repository Git worktrees for feature-centric development.

## Table of Contents
- [Overview](#overview)
  - [Why this layout?](#why-this-layout)
- [Installation](#installation)
- [Workspace Structure](#workspace-structure)
- [Usage](#usage)
  - [mkwork](#mkwork)
  - [rmwork](#rmwork)
- [Key Features](#key-features)
- [Environment Variables](#environment-variables)

## Overview
`razor-mkwork` is a set of shell utilities designed to streamline development across multiple repositories. It leverages Git worktrees to create isolated, feature-centric workspaces where multiple repositories can be co-located and managed as a single project.

### Why this layout?
This structure is specifically optimized for modern AI-assisted development and LLM-based agentic tools:

- **Unified Context Root**: By co-locating related repositories under a single directory with a root aggregator (like the generated `pom.xml`), LLMs can treat a polyrepo feature as a single project. This drastically reduces the context required to understand cross-repo dependencies.
- **Explicit Task Scoping**: Each workspace is a "sandbox" dedicated to a specific branch. This provides a clear boundary for LLM agents, ensuring they only operate on the code relevant to the current task without noise from unrelated projects.
- **Improved Cross-Repo Navigation**: Modern LLMs excel when they can see the "full picture." This layout allows agents to perform atomic, cross-repository refactors and analysis by simply navigating sibling directories.
- **Environment Stability**: Using worktrees prevents agents from accidentally modifying the primary "source of truth" clones in the `master/` directory, providing a safe and reproducible environment for automated code generation.
- **IDE & Tooling Synergy**: The layout mirrors how developers naturally group related work, ensuring that both human engineers and AI agents benefit from the same high-signal, low-noise workspace.

## Installation
The toolchain can be installed using the `install.sh` script.

```bash
./install.sh [options]
```

### Options
- `-s <dir>`: Kiro steering directory (default: `~/.kiro/steering`)
- `-b <dir>`: Binary directory for scripts (default: `~/.bin`)
- `-r <dir>`: Directory for sourced shell configs (default: `~/.rc.d`)
- `-f`: Force overwrite of existing files
- `-h`: Show help message

The installer automatically detects your shell (Bash or Zsh) and sets up tab completion.

## Workspace Structure
The tools organize your code into a specialized structure designed for multi-repo feature development. The base directory is defined by the `WORKSPACE_ROOT` environment variable.

### Directory Layout
```text
$WORKSPACE_ROOT/
├── master/             # Source of Truth: Primary clones of all repositories
│   ├── repo-a/         # (Usually on 'master' or 'main' branch)
│   └── repo-b/
└── worktrees/          # Active Feature Workspaces
    └── <branch-name>/  # Isolated workspace for a specific feature/task
        ├── pom.xml     # Generated Root Aggregator POM
        ├── repo-a/     # Git worktree for repo-a linked to <branch-name>
        └── repo-b/     # Git worktree for repo-b linked to <branch-name>
```

### Key Components
- **`master/`**: Contains the primary clones. These should be kept clean and used as the reference point for creating new worktrees. **Do not perform feature work here.**
- **`worktrees/`**: Contains subdirectories named after Git branches. Each subdirectory is a self-contained workspace containing only the repositories needed for that specific feature.
- **Aggregator POM**: `mkwork` automatically generates a `pom.xml` at the root of each feature workspace. This enables cross-repo IDE awareness and Maven project management across all included repositories.

## Usage

### mkwork
Creates or updates a feature workspace by linking worktrees for the specified repositories.

```bash
mkwork <branch-name> [repo1 repo2 ...]
```

- If a repository is missing from `master/`, it will be cloned automatically using the GitHub CLI (`gh`). By default, it looks in the `rapid7` organization.
- It links existing branches or creates new ones off `origin/master`.
- It generates a Maven aggregator `pom.xml` at the workspace root for cross-repo project awareness.

### rmwork
Cleans up a feature workspace and its associated worktrees.

```bash
rmwork [-f] <branch-name>
```

- `-f`: Force removal even if there are uncommitted changes.
- It removes the worktrees from their respective `master` repos and deletes the workspace directory.

## Key Features
- **Maven Integration**: Automatically generates a `pom.xml` that includes all repositories in the workspace as modules.
- **GitHub CLI Integration**: Seamlessly clones missing repositories.
- **Feature-Centric**: Keeps all repositories related to a specific task in one place.

## Environment Variables
| Variable | Description | Default |
|----------|-------------|---------|
| `WORKSPACE_ROOT` | Root directory for `master/` and `worktrees/` | `~/src` |

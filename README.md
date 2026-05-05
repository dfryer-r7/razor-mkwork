# Razor MkWork

Managing multi-repository Git worktrees for feature-centric development.

## Table of Contents
- [Overview](#overview)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)
  - [mkwork](#mkwork)
  - [rmwork](#rmwork)
- [Key Features](#key-features)
- [Environment Variables](#environment-variables)

## Overview
`razor-mkwork` is a set of shell utilities designed to streamline development across multiple repositories. It leverages Git worktrees to create isolated, feature-centric workspaces where multiple repositories can be co-located and managed as a single project.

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

## Configuration
The tools organize your code into two main subdirectories under a common root:

- `master/`: Contains the primary clones of all repositories (Source of Truth).
- `worktrees/`: Contains active feature workspaces, organized by branch name.

### Workspace Root
The base directory for all managed code is determined by the `WORKSPACE_ROOT` environment variable.

- **Default**: `~/src`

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

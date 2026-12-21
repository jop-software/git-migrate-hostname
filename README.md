<div align="center">
    <h1>git-migrate-hostname</h1>
</div>

`git-migrate-hostname` is a command-line tool that changes the hostname of a Git remote, e.g. to migrate from `bitbucket.org` to `ssh.bitbucket.org`, without editing the remote URLs by hand.

The current hostname is read from the remote's URL, so you only pass the new one. Only the hostname is replaced: user, port, path and protocol stay as they are. All fetch URLs and explicitly configured push URLs of the remote that use the current hostname are updated.

## Installation

### Homebrew (macOS/Linux)

You can install `git-migrate-hostname` using Homebrew:

```bash
brew install jop-software/tap/git-migrate-hostname
```

### Manual

1. clone this repository
    ```bash
    git clone git@github.com:jop-software/git-migrate-hostname.git
    ```
2. navigate to the project directory
    ```bash
    cd git-migrate-hostname
    ```
3. Add the `bin/` directory to your PATH or move the `git-migrate-hostname` script to a directory that is already in your PATH, e.g., `/usr/local/bin/`

## Usage

```bash
git migrate-hostname <new-hostname> [remote]
```

`remote` defaults to `origin`.

### Example

```bash
$ git migrate-hostname ssh.bitbucket.org
fetch: git@bitbucket.org:team/repo.git -> git@ssh.bitbucket.org:team/repo.git
Successfully migrated remote 'origin' from 'bitbucket.org' to 'ssh.bitbucket.org'.
```

Supported URL forms:

- `git@bitbucket.org:team/repo.git` (scp-like SSH)
- `ssh://git@bitbucket.org:22/team/repo.git`
- `https://user@bitbucket.org/team/repo.git`

## Development

Tests are written with [bats](https://github.com/bats-core/bats-core):

```bash
bats test/
shellcheck bin/git-migrate-hostname
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

<div align="center">
    <p>&copy; 2026 &middot; <a href="https://jop-software.de">jop-software Inh. Johannes Przymusinski</a></p>
</div>

#!/usr/bin/env bats

setup() {
  SCRIPT="$BATS_TEST_DIRNAME/../bin/git-migrate-hostname"
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$REPO"
  cd "$REPO"
  git init -q .
}

urls() {
  git config --get-all "remote.$1.url"
}

pushurls() {
  git config --get-all "remote.$1.pushurl"
}

@test "shows help with --help" {
  run "$SCRIPT" --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage: git migrate-hostname <new-hostname> [remote]"* ]]
}

@test "fails without arguments" {
  run "$SCRIPT"
  [ "$status" -eq 1 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "fails with too many arguments" {
  run "$SCRIPT" a b c
  [ "$status" -eq 1 ]
}

@test "fails outside a git repository" {
  cd "$BATS_TEST_TMPDIR"
  mkdir norepo && cd norepo
  GIT_CEILING_DIRECTORIES="$BATS_TEST_TMPDIR" run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 1 ]
  [[ "$output" == *"not inside a git repository"* ]]
}

@test "fails for an unknown remote" {
  run "$SCRIPT" ssh.bitbucket.org nope
  [ "$status" -eq 1 ]
  [[ "$output" == *"remote 'nope' does not exist"* ]]
}

@test "fails for a remote without hostname" {
  git remote add origin /some/local/path
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 1 ]
  [[ "$output" == *"has no hostname"* ]]
}

@test "migrates scp-like ssh URL" {
  git remote add origin git@bitbucket.org:team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = "git@ssh.bitbucket.org:team/repo.git" ]
}

@test "migrates ssh:// URL and keeps the port" {
  git remote add origin ssh://git@bitbucket.org:22/team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = "ssh://git@ssh.bitbucket.org:22/team/repo.git" ]
}

@test "migrates https URL and keeps the user" {
  git remote add origin https://user@bitbucket.org/team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = "https://user@ssh.bitbucket.org/team/repo.git" ]
}

@test "migrates https URL without user" {
  git remote add origin https://bitbucket.org/team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = "https://ssh.bitbucket.org/team/repo.git" ]
}

@test "uses the given remote and leaves origin alone" {
  git remote add origin git@bitbucket.org:team/repo.git
  git remote add upstream git@bitbucket.org:other/repo.git
  run "$SCRIPT" ssh.bitbucket.org upstream
  [ "$status" -eq 0 ]
  [ "$(urls upstream)" = "git@ssh.bitbucket.org:other/repo.git" ]
  [ "$(urls origin)" = "git@bitbucket.org:team/repo.git" ]
}

@test "migrates all fetch URLs with the same hostname" {
  git remote add origin git@bitbucket.org:team/repo.git
  git remote set-url --add origin https://bitbucket.org/team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = $'git@ssh.bitbucket.org:team/repo.git\nhttps://ssh.bitbucket.org/team/repo.git' ]
}

@test "leaves URLs with another hostname alone" {
  git remote add origin git@bitbucket.org:team/repo.git
  git remote set-url --add origin git@github.com:team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = $'git@ssh.bitbucket.org:team/repo.git\ngit@github.com:team/repo.git' ]
}

@test "does not match hostnames that only end with the old hostname" {
  git remote add origin git@bitbucket.org:team/repo.git
  git remote set-url --add origin git@mybitbucket.org:team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(urls origin)" = $'git@ssh.bitbucket.org:team/repo.git\ngit@mybitbucket.org:team/repo.git' ]
}

@test "migrates explicit push URLs" {
  git remote add origin git@bitbucket.org:team/repo.git
  git remote set-url --push origin ssh://git@bitbucket.org/team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [ "$(pushurls origin)" = "ssh://git@ssh.bitbucket.org/team/repo.git" ]
}

@test "does nothing when the remote already uses the new hostname" {
  git remote add origin git@ssh.bitbucket.org:team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [[ "$output" == *"Nothing to do"* ]]
  [ "$(urls origin)" = "git@ssh.bitbucket.org:team/repo.git" ]
}

@test "prints each changed URL" {
  git remote add origin git@bitbucket.org:team/repo.git
  run "$SCRIPT" ssh.bitbucket.org
  [ "$status" -eq 0 ]
  [[ "$output" == *"fetch: git@bitbucket.org:team/repo.git -> git@ssh.bitbucket.org:team/repo.git"* ]]
}

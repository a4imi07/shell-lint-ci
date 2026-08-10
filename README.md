# shell-lint-ci

A small local CI helper for shell scripts. It runs `bash -n` on every script it finds and uses `shellcheck -S error` when shellcheck is installed. The point is to catch syntax mistakes before a commit, especially in dotfiles and small utility repos.

## Quick start

```sh
bin/lint-shell
```

Check one directory or a single file:

```sh
bin/lint-shell bin lib
bin/lint-shell tests/run-tests.sh
```

Run the test suite:

```sh
tests/run-tests.sh
```

## Flags

| Flag | Meaning |
| --- | --- |
| `-r, --root DIR` | Repository root. Defaults to the parent of `bin/`. |
| `-c, --config FILE` | JSON config. Defaults to `config/lint-shell.json`. |
| `-q, --quiet` | Print failures only. |
| `--no-shellcheck` | Skip shellcheck even when it is installed. |
| `-h, --help` | Show usage text. |
| `--` | Treat remaining arguments as paths. |

Exit codes:
- `0`: all checks passed, or shellcheck was skipped.
- `1`: at least one file failed `bash -n` or shellcheck.
- `2`: bad arguments or no shell files found.

## Config

`config/lint-shell.json` lists the directories to scan when no paths are passed:

```json
{
  "version": 1,
  "include": ["bin", "lib", "tests"]
}
```

## Sample run

```text
$ bin/lint-shell
checking bin/lint-shell
checking lib/checks.sh
checking tests/run-tests.sh
shell lint passed
```

A syntax error looks like this:

```text
$ bin/lint-shell broken.sh
bash -n failed: broken.sh
broken.sh: line 3: syntax error near unexpected token `fi'
shell lint failed
```

## Development notes

- Keep files POSIX-friendly unless a bash feature is needed.
- Quote variables and use `local` inside functions.
- The test runner uses temporary directories and does not touch the repo.
- shellcheck is optional; the script never installs it.

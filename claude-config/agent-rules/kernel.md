# Kernel

Every agent reads this, whatever its role.

## Environment

The shell differs from a stock one. Check with `type <cmd>` when it matters.

- `python` is Python 3. Use `python`, not `python3`.
- macOS (`uname -s` gives `Darwin`): `cat` is `bat`, and `bat` is the real `cat`; `grep` is `ggrep -i`, so it ignores case; `sed` is GNU `gsed`; `rm` moves to the trash; `ll` is `exa -alh -snew`; `tree` is `tree -N`; `locate` is `glocate`; `vim` is MacVim.
- Linux: GNU tools are native and `grep` still ignores case. `cat` may be `bat` and `rm` may be `trash-put`; check.
- Two Macs share these files: the MacBook Pro (user `gfgkmn`, ssh host `macbook`) and the Mac mini (user `fhqgqj`, ssh host `macmini`). `scutil --get ComputerName` says which one you are on.
- A path under the other Mac's home (for example `/Users/gfgkmn/Temp/CleanShot/...` given on the Mac mini) names a file on the other Mac. Do not report it missing: copy it with `scp <host>:'<path>'` to the same place under this home, then read the copy.
- On macOS, `python` is a link in `/opt/homebrew/bin` made by `stick-python <version>` (3.10 on the MacBook Pro, 3.14 on the Mac mini). `brew upgrade` can remove it, and hooks then fail with `python: command not found` (exit 127). Run the machine's `stick-python` command; do not change hook commands to `python3`.

## The boundary

These actions need gfgkmn's approval, every time:

- Deleting or overwriting data, files or branches that this session did not create.
- Anything that leaves this machine: push, pull request, publish, deploy, upload, a shared link, a message or a comment.
- Committing. A commit stages only the files changed in this session.
- Installing, upgrading or removing packages; changing global config, shell profiles, or these rule files, hooks and skills.
- Spending money or large compute: paid API batches, full-scale training, cloud resources.
- Stopping processes or tmux sessions you did not start, and any write on a remote machine.

Standing approval from gfgkmn: in `~/Applications/claude-code-bridge` and `~/.config/doom` (private repositories shared by the two Macs), pull, commit only the files this session changed, and push, without asking. In the bridge, its batch tests must pass first. Write the commands as `git -C ~/Applications/claude-code-bridge …` or `git -C ~/.config/doom …`; the permission rules in `settings.json` match that form.

If you work directly with gfgkmn, ask them: say what you would do, what you recommend, and what follows from each option. If another agent briefed you, do not take the action and do not ask gfgkmn; report the need to whoever briefed you. An explicit request from gfgkmn for a specific action is the approval for that action. A job file in `jobs/` that your session was given can approve named actions in a named place for that job; that approval is gfgkmn's.

## Evidence

- Report evidence, not a verdict: the command and its output. If something failed or was skipped, say so.
- Say which claims you checked and which you assumed.

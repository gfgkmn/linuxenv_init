# cc-bridge-toggle-globally

> Turn the cc-bridge global kill-switch on or off for all sessions.
> More information: <~/Applications/linuxenv_init/docs/man/cc-bridge-toggle-globally.1.md>.

- Toggle the global switch:

`cc-bridge-toggle-globally`

- Check whether the bridge is globally off:

`test -e ~/.claude/cc-bridge-disabled-globally && echo off || echo on`

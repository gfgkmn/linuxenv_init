# blueutil

> Control Bluetooth on macOS from the command-line.
> More information: <https://github.com/toy/blueutil>.

- Show the current power and discoverable state:

`blueutil`

- Turn Bluetooth on, off or toggle it:

`blueutil {{[-p|--power]}} {{on|off|toggle}}`

- List paired devices:

`blueutil --paired`

- List connected devices:

`blueutil --connected`

- Connect to a device by name or address:

`blueutil --connect {{device_name_or_address}}`

- Disconnect a device:

`blueutil --disconnect {{device_name_or_address}}`

- Show whether a device is connected (1 or 0):

`blueutil --is-connected {{device_name_or_address}}`

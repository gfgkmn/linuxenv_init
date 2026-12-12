# getdamodelport

> Print the ssh Port of host damodel from ~/.ssh/config.
> More information: <~/Applications/linuxenv_init/docs/man/getdamodelport.1.md>.

- Print the port:

`getdamodelport`

- Use it in an ssh command:

`ssh -p $(getdamodelport) {{user}}@{{host}}`

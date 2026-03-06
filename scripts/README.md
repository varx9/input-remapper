# Dev Scripts

These helpers are for running the repo build of `input-remapper` without replacing
the installed package on the system.

## Config and data

By default the scripts use:

- config: `/tmp/input-remapper-dev-config-$USER`
- logs: `/tmp/input-remapper-dev-logs-$USER`
- data: `<repo>/data`

This keeps dev usage isolated from the packaged install.

## Start the GUI against the dev config

```bash
scripts/dev-run.sh start
```

Stop the dev processes and restore the packaged service:

```bash
scripts/dev-run.sh stop
```

## Run the repo service in the background

Start the repo service and stop the packaged systemd service:

```bash
scripts/dev-service.sh start
```

Stop the repo service only:

```bash
scripts/dev-service.sh stop
```

Switch back to the packaged service:

```bash
scripts/dev-service.sh packaged
```

Show repo-service status and packaged-service status:

```bash
scripts/dev-service.sh status
```

Show repo service logs:

```bash
scripts/dev-service.sh logs
```

## Control the repo service from the command line

Start a preset on a device:

```bash
scripts/dev-control.sh --command start --device "Your Device" --preset "PresetName"
```

Stop a preset on a device:

```bash
scripts/dev-control.sh --command stop --device "Your Device"
```

Stop all injections:

```bash
scripts/dev-control.sh --command stop-all
```

Query an exposed toggle state:

```bash
scripts/dev-control.sh --command get-toggle-state --name my_state
```

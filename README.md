# Beacon
A Roblox Luau Signal implementation, using deferred signaling behaviour with type support.

## API

```luau
-- Import the package.
const Beacon = require("path/to/Beacon")

-- Extract types.
type Connection<T...> = Beacon.Connection<T...>
type Signal<T...> = Beacon.Signal<T...>

-- Extract classes.
const Connection = Beacon.Connection
const Signal = Beacon.Signal

-- Create a new Signal.
const signal = Signal.new()

-- Fire a signal in deferred mode.
signal:fire(param1, param2)

-- Connect to the Signal to receive a connection.
const connection = signal:connect(function(arg1, arg2)
	print(arg1, arg2)
end)

-- Check if a connection is currently connected.
connection:isConnected()

-- Disconnect a connection.
connection:disconnect()

-- Check types at runtime.
Signal.is(signal)
Connection.is(connection)

-- Also supports once off connection behaviour.
const oncer = signal:once(function(arg1, arg2)
	print(arg1, arg2)
end)

-- Also supports yielding until signal is fired.
const param1, param2 = signal:wait()
```

## Build
Builds are made standardised via bash scripts, found in the scripts directory.

Builds will be exported to the build directory, which will be created by the script if it does not already exist.

To build the package for distribution in .rbxmx format, use:

```bash
sh scripts/build-package.sh
```

To build the dev place for testing in .rbxlx format, use:

```bash
sh scripts/build-dev.sh
```

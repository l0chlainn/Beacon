# Beacon
A Roblox Luau Signal implementation, using deferred signaling behaviour with type support.

## API
Below is a small example of how to use the package.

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

## Setup
Set up the repo with the following steps.

Start by cloning the git repo.

```bash
git clone https://github.com/l0chlainn/Beacon.git
```

Using Rokit as a toolchain manager, install the required repo tools.

```bash
rokit install
```

## Build
Build the repo with the following steps.

It's recommended to use a dedicated build directory.
```bash
mkdir build/
```

Build for distribution directly to Roblox Studio.
```bash
rojo build package.project.json -o build/Beacon.rbxmx
```

Build for testing inside Roblox Studio.
```bash
rojo build dev.project.json -o build/Beacon.rbxmlx
```

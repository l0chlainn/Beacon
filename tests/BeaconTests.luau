--!strict
--!optimize 2

const Beacon = require("@game/ReplicatedStorage/Packages/Beacon")

type Connection<T...> = Beacon.Connection<T...>
type Signal<T...> = Beacon.Signal<T...>

const Connection = Beacon.Connection
const Signal = Beacon.Signal

type Test = {
	name: string,
	func: () -> (),
}

-- Ensure standard Connection behaviour.
const testStandardConnection: Test = {
	name = "Standard Connection",
	func = function(): ()
		const signal: Signal<> = Signal.new()

		-- Check if Signal constructed correctly.
		if not Signal.is(signal) then
			error("signal is not a Signal.")
		end

		local calls = 0
		const connection = signal:connect(function(): ()
			calls += 1
		end)

		-- Check if Connection was constructed correctly.
		if not Connection.is(connection) then
			error("connection is not a Connection.")
		end
		if not connection:isConnected() then
			error("connection was immediately disconnected.")
		end

		task.wait()

		-- Check if yielding caused unintended behaviour.
		if not connection:isConnected() then
			error("connection was disconnected after yielding.")
		end
		if calls ~= 0 then
			error("connection was called before firing.")
		end

		signal:fire()

		-- Check if firing caused unintended behaviour.
		if not connection:isConnected() then
			error("connection was disconnected after firing.")
		end
		if calls ~= 0 then
			error("connection was called after firing, but before yielding.")
		end

		task.wait()

		-- Check if yielding after firing caused unintended behaviour.
		if not connection:isConnected() then
			error("connection was disconnected after both firing and yielding.")
		end
		if calls == 0 then
			error("connection was not called after both firing and yielding.")
		end
		if calls > 1 then
			error("connection was called more than once after both firing and yielding.")
		end

		connection:disconnect()
		signal:fire()

		-- Check if disconnecting caused unintended behaviour.
		if connection:isConnected() then
			error("connection was not disconnected after disconnect.")
		end
		if calls > 1 then
			error("connection was called after disconnecting.")
		end
	end,
}

-- Ensure valid once Connection behaviour.
const testOnceConnection: Test = {
	name = "Once Connection",
	func = function(): ()
		const signal: Signal<> = Signal.new()

		-- Check if Signal constructed correctly.
		if not Signal.is(signal) then
			error("signal is not a Signal.")
		end

		local calls = 0
		const connection = signal:once(function(): ()
			calls += 1
		end)

		-- Check if Connection was constructed correctly.
		if not Connection.is(connection) then
			error("connection is not a Connection.")
		end
		if not connection:isConnected() then
			error("connection was immediately disconnected.")
		end

		task.wait()

		-- Check if yielding caused unintended behaviour.
		if not connection:isConnected() then
			error("connection was disconnected before firing.")
		end
		if calls ~= 0 then
			error("connection was called before firing.")
		end

		signal:fire()

		-- Check if firing caused unintended behaviour.
		if not connection:isConnected() then
			error("connection was disconnected after firing, but before yielding.")
		end
		if calls ~= 0 then
			error("connection was called after firing, but before yielding.")
		end

		task.wait()

		-- Check if yielding after firing caused unintended behaviour.
		if connection:isConnected() then
			error("connection was not disconnected, after both firing and yielding.")
		end
		if calls == 0 then
			error("connection was not called, after both firing and yielding.")
		end
		if calls > 1 then
			error("connection was called more than once, after both firing and yielding.")
		end

		signal:fire()

		-- Check if disconnecting caused unintended behaviour.
		if calls > 1 then
			error("connection was called after disconnecting.")
		end
	end,
}

-- Ensure valid yield behaviour.
const testWaitYielding: Test = {
	name = "Wait Yield",
	func = function(): ()
		const signal: Signal<> = Signal.new()

		-- Check if Signal constructed correctly.
		if not Signal.is(signal) then
			error("signal is not a Signal.")
		end

		local resumed = false
		task.spawn(function(): ()
			signal:wait()
			resumed = true
		end)

		-- Check if thread yielded.
		if resumed then
			error("thread did not yield.")
		end

		task.wait()

		-- Check if thread maintains yield.
		if resumed then
			error("thread resumed before firing.")
		end

		signal:fire()

		-- Check if thread resumed early.
		if resumed then
			error("thread resumed after firing, but before yielding.")
		end

		task.wait()

		-- Check if thread resumed.
		if not resumed then
			error("thread did not resume. after both firing and yielding.")
		end
	end,
}

-- Ensure valid argument passing behaviour.
const testArgumentFeeding: Test = {
	name = "Argument Feeding",
	func = function(): ()
		const signal: Signal<boolean, number, string> = Signal.new()

		-- Check if Signal constructed correctly.
		if not Signal.is(signal) then
			error("signal is not a Signal.")
		end

		const a0 = true
		const b0 = 1970
		const c0 = "Hello, World!"

		local callbackPassed = false
		signal:connect(function(a1: boolean, b1: number, c1: string): ()
			if a1 == a0 and b1 == b0 and c1 == c0 then
				callbackPassed = true
			end
		end)

		local yieldPassed = false
		task.spawn(function(): ()
			local a1, b1, c1 = signal:wait()
			if a1 == a0 and b1 == b0 and c1 == c0 then
				yieldPassed = true
			end
		end)

		signal:fire(a0, b0, c0)
		task.wait()

		-- Check if arguments passed.
		if not callbackPassed then
			error("callback did not receive the correct arguments.")
		end
		if not yieldPassed then
			error("yield did not return the correct arguments.")
		end
	end,
}

const tests: { Test } = table.freeze({
	testStandardConnection,
	testOnceConnection,
	testWaitYielding,
	testArgumentFeeding,
})

return tests

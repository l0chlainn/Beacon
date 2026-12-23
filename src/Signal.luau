--!strict
--!optimize 2

const Connection = require("./Connection")

type Connection<T...> = Connection.Connection<T...>

type Listener<T...> = (T...) -> ()

type Mod = {
	read is: (value: unknown) -> boolean,
	read new: <T...>() -> Signal<T...>,
}
type Impl<T...> = {
	read __index: Impl<T...>,
	read __metatable: Impl<T...>,

	read connect: (self: Signal<T...>, listener: Listener<T...>) -> Connection<T...>,
	read once: (self: Signal<T...>, listener: Listener<T...>) -> Connection<T...>,
	read wait: (self: Signal<T...>) -> T...,
	read fire: (self: Signal<T...>, T...) -> (),
}
type Struct<T...> = {
	_head: Connection<T...>?,
}
export type Signal<T...> = setmetatable<Struct<T...>, Impl<T...>>

local idleCaller = nil

const function call(listener: Listener<...unknown>, ...: unknown): ()
	const busyCaller = idleCaller
	idleCaller = nil
	listener(...)
	idleCaller = busyCaller
end

const function caller(): never
	while true do
		call(coroutine.yield())
	end
end

const function dispatch(head: Connection<...unknown>, ...: unknown): ()
	local connection = head
	while connection ~= nil do
		if connection._isConnected then
			if idleCaller == nil then
				idleCaller = task.spawn(caller)
			end
			task.spawn(idleCaller :: any, connection._listener, ...)
		end
		connection = connection._right
	end
end

local Signal: Mod
local Metatable: Impl<...any>
do
	Signal = {}

	function Signal.is(value: unknown): boolean
		return typeof(value) == "table" and getmetatable(value) == Metatable
	end

	function Signal.new<T...>(): Signal<T...>
		const self: Struct<T...> = {
			_head = nil,
		}
		setmetatable(self, Metatable)

		return self
	end

	table.freeze(Signal)
end
do
	Metatable = {}
	Metatable.__index = Metatable
	Metatable.__metatable = Metatable

	function Metatable.connect(self: Signal<...any>, listener: Listener<...any>): Connection<...any>
		if not Signal.is(self) then
			error(`invalid argument #1 to 'connect' (Signal expected, got {typeof(self)})`, 2)
		end
		if typeof(listener) ~= "function" then
			error(`invalid argument #2 to 'connect' (function expected, got {typeof(listener)})`, 2)
		end

		const connection = Connection.new(self, listener)
		const head = self._head
		if head then
			head._left = connection
			connection._right = head
		end
		self._head = connection

		return connection
	end

	function Metatable.once(self: Signal<...any>, listener: Listener<...any>): Connection<...any>
		if not Signal.is(self) then
			error(`invalid argument #1 to 'once' (Signal expected, got {typeof(self)})`, 2)
		end
		if typeof(listener) ~= "function" then
			error(`invalid argument #2 to 'once' (function expected, got {typeof(listener)})`, 2)
		end

		local connection: Connection<...any>
		connection = self:connect(function(...: unknown): ()
			connection:disconnect()
			listener(...)
		end)

		return connection
	end

	function Metatable.wait(self: Signal<...any>): ...any
		if not Signal.is(self) then
			error(`invalid argument #1 to 'wait' (Signal expected, got {typeof(self)})`, 2)
		end

		const thread = coroutine.running()
		local connection: Connection<...any>
		connection = self:connect(function(...: any): ()
			connection:disconnect()
			if coroutine.status(thread) == "suspended" then
				task.spawn(thread, ...)
			end
		end)

		return coroutine.yield()
	end

	function Metatable.fire(self: Signal<...any>, ...: any): ()
		if not Signal.is(self) then
			error(`invalid argument #1 to 'fire' (Signal expected, got {typeof(self)})`, 2)
		end

		const head = self._head
		if head then
			task.defer(dispatch, head, ...)
		end
	end

	table.freeze(Metatable)
end

return Signal

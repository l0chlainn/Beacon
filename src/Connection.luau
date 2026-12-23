--!strict
--!optimize 2

type List<T...> = {
	_head: Connection<T...>?,
}
type Listener<T...> = (T...) -> ()

type Mod = {
	read is: (value: unknown) -> boolean,
	read new: <T...>(list: List<T...>, listener: Listener<T...>) -> Connection<T...>,
}
type Impl<T...> = {
	read __index: Impl<T...>,
	read __metatable: Impl<T...>,

	read isConnected: (self: Connection<T...>) -> boolean,
	read disconnect: (self: Connection<T...>) -> (),
}
type Struct<T...> = {
	_isConnected: boolean,

	_list: List<T...>,
	_listener: Listener<T...>,

	_left: Connection<T...>?,
	_right: Connection<T...>?,
}
export type Connection<T...> = setmetatable<Struct<T...>, Impl<T...>>

local Connection: Mod
local Metatable: Impl<...any>
do
	Connection = {}

	function Connection.is(value: unknown): boolean
		return typeof(value) == "table" and getmetatable(value) == Metatable
	end

	function Connection.new<T...>(list: List<T...>, listener: Listener<T...>): Connection<T...>
		if typeof(list) ~= "table" then
			error(`invalid argument #1 to 'new' (table expected, got {typeof(list)})`, 2)
		end
		if typeof(listener) ~= "function" then
			error(`invalid argument #2 to 'new' (function expected, got {typeof(listener)})`, 2)
		end

		const self: Struct<T...> = {
			_isConnected = true,

			_list = list,
			_listener = listener,

			_left = nil,
			_right = nil,
		}
		setmetatable(self, Metatable)

		return self
	end

	table.freeze(Connection)
end
do
	Metatable = {}
	Metatable.__index = Metatable
	Metatable.__metatable = Metatable

	function Metatable.isConnected(self: Connection<...any>): boolean
		if not Connection.is(self) then
			error(`invalid argument #1 to 'isConnected' (Connection expected, got {typeof(self)})`, 2)
		end

		return self._isConnected
	end

	function Metatable.disconnect(self: Connection<...any>): ()
		if not Connection.is(self) then
			error(`invalid argument #1 to 'disconnect' (Connection expected, got {typeof(self)})`, 2)
		end

		if not self._isConnected then
			return
		end
		self._isConnected = false

		const left = self._left
		const right = self._right
		if left ~= nil then
			left._right = right
			self._left = nil
		else
			self._list._head = right
		end
		if right ~= nil then
			right._left = left
		end
	end

	table.freeze(Metatable)
end

return Connection

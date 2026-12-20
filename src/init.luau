--!strict
--!optimize 2

const Connection = require("@self/Connection")
const Signal = require("@self/Signal")

export type Connection<T...> = Connection.Connection<T...>
export type Signal<T...> = Signal.Signal<T...>

return table.freeze({
	Connection = Connection,
	Signal = Signal,
})

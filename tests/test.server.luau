--!strict
--!optimize 2

const BeaconTests = require("./BeaconTests")

local passed = 0
local failed = 0
for _, test in BeaconTests do
	const success, err = pcall(test.func)
	if success then
		passed += 1
		print(`passed {test.name}`)
	else
		failed += 1
		print(`failed {test.name}: {err}`)
	end
end
print(`{passed} passed, {failed} failed`)

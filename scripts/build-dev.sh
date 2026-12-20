# Build the dev place file.

if [[ ! -e build/ ]] then
	mkdir build/
fi

rojo build dev.project.json -o build/beacon-dev.rbxlx

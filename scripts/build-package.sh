# Build the package model file.

if [[ ! -e build/ ]] then
	mkdir build/
fi

rojo build package.project.json -o build/beacon-package.rbxmx

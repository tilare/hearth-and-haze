class_name ForestPlan
extends Resource
## Which trees stand where in the valley. Written by dev/forest.sh, planted by room/forest.gd.

## One mesh for every kind of tree, with simpler versions of itself for far away.
@export var trees: Array[ArrayMesh] = []
## Every group stands together, so that it can be left out or drawn plainly as one: its kind of tree ...
@export var kinds: PackedInt32Array = []
## ... which eighth of the valley it is in, and which ring around the tower ...
@export var slices: PackedInt32Array = []
@export var rings: PackedInt32Array = []
## ... and its places, as a MultiMesh wants them: transform, then what makes each one different.
@export var places: Array[PackedFloat32Array] = []

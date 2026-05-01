extends Node


const D6_SIZE: int = 6

const CAMP_COLUMN_DEFAULT_COUNT = 3
const CAMP_PHALANX_DEFAULT_COUNT = 3

const UNIT_LAYER: int = 1
const SOLDIER_LAYER: int = 2
const DRAG_AND_DROP_LAYER: int = 3


const phalanx_to_offset = {
	State.Phalanx.TIGHT: Vector2(128, 0),
	State.Phalanx.GAP: Vector2(128, 0),
}

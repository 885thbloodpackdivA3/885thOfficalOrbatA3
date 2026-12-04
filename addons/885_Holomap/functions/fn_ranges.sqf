#include "\885_Holomap\script_macros.hpp"
/*
 * Zoom steps (full map width in metres) for this object.
 * Class config BPD_HM_ranges[] overrides the default HM_RANGES.
 * Index HM_DEFAULT_RANGE should be 1 km in every list.
 */
params ["_object"];
private _ranges = getArray (configOf _object >> "BPD_HM_ranges");
if (_ranges isEqualTo []) then {_ranges = HM_RANGES};
_ranges

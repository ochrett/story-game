extends Node3D

## Story-driven time of day and weather.
##
## Nothing here runs on a clock. Each beat of a chapter asks for a named moment
## ("ch1_morning", "ch2_church_storm", ...) and this node blends every value --
## sun and moon arc, sky ramp, fog, ambient light, clouds, rain, lightning and
## the morning sun flare -- over a few seconds, then holds that moment until
## the next story cue.
##
## The sun and moon share one arc. Looking down Jalan Melati from the street
## (the default camera view) has world +X on the left and world -Z straight
## ahead, so the arc rises at yaw -90 (screen-left), crosses the view at yaw 0
## (dead ahead) and sets at yaw +90 (screen-right). They therefore rise and set
## on the same side of the camera every time.

## --- Arc geometry -------------------------------------------------------
## The arc is a tall, narrow sweep across the northern sky. Azimuth 0 is due
## north, which is the direction both the menu backdrop and the default chase
## camera look at, so the sun and moon climb almost straight up in front of the
## view and come back down a hair to the right. They rise and set in the same
## direction, and because the sweep is only 32 degrees they stay inside the
## default camera's field of view whenever they are above the hills. The brief
## accepts that this is not how a real sky works.
const ARC_AZ_START := -16.0
const ARC_AZ_SWEEP := 32.0
## Peak elevation is deliberately low: the chase camera sits at -12 degrees
## and the road views at -5, so a 30 degree apex keeps the sun and moon inside
## the frame for the whole of the story instead of hiding them overhead.
const ARC_ELEVATION_PEAK := 30.0
const SKY_RADIUS := 900.0

## --- Moment presets -----------------------------------------------------
## noon:       0 = sunrise, 0.5 = overhead, 1 = sunset (sun only)
## moon:       0 = moonrise, 0.5 = overhead, 1 = moonset
## sun_on / moon_on: visibility weights
## z / h / lh / g: zenith, horizon, lower-horizon and ground colours
## cl / cd:     cloud light and cloud dark colours
## cover:       cloud cover 0..1
## amb / amb_e: ambient light colour and energy
## fog / fog_d: fog colour and density
## sun_l / sun_e: directional sun light colour and energy
## moon_e:      directional moon light energy
## stars:       star visibility 0..1
## rain:        rain intensity 0..1 (0 = dry)
## storm:       storm weight 0..1 (lightning + purple sky)
## wet:         ground wetness 0..1
## flare:       morning sun flare strength 0..1
## exp:         exposure multiplier
## wind:        breeze weight 0..1
const MOMENTS := {
	"menu": {"noon": 0.34, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#2E6FD6", "h": "#CFE8FA", "lh": "#EAF4FB", "g": "#8FB3C4",
		"cl": "#FFFFFF", "cd": "#DCE6F2", "cover": 0.38,
		"amb": "#E8EADC", "amb_e": 0.72, "fog": "#DDEFFA", "fog_d": 0.30,
		"sun_l": "#FFF4DA", "sun_e": 1.02, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.35, "exp": 0.92, "wind": 0.35},

	"ch1_morning": {"noon": 0.10, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#3B7BD8", "h": "#F6E2C2", "lh": "#FDF1DC", "g": "#8FB3C4",
		"cl": "#FFF6E6", "cd": "#CFD9EA", "cover": 0.30,
		"amb": "#F2E6D2", "amb_e": 0.66, "fog": "#F3E6D4", "fog_d": 0.26,
		"sun_l": "#FFD9A8", "sun_e": 0.92, "moon_e": 0.0, "stars": 0.06,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 1.0, "exp": 0.95, "wind": 0.30},
	"ch1_late_morning": {"noon": 0.30, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#2F72D8", "h": "#CFE8FA", "lh": "#E8F3FB", "g": "#8FB3C4",
		"cl": "#FFFFFF", "cd": "#D5E2F0", "cover": 0.34,
		"amb": "#E6EEDD", "amb_e": 0.74, "fog": "#D9EFFB", "fog_d": 0.28,
		"sun_l": "#FFF2CF", "sun_e": 1.00, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 0.93, "wind": 0.35},
	"ch1_afternoon": {"noon": 0.46, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#2E7BE0", "h": "#D8ECF8", "lh": "#EEF5F9", "g": "#8FB3C4",
		"cl": "#FFFFFF", "cd": "#DCE6F2", "cover": 0.34,
		"amb": "#E9EFDF", "amb_e": 0.76, "fog": "#DCEFFA", "fog_d": 0.30,
		"sun_l": "#FFF6E2", "sun_e": 1.02, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 0.92, "wind": 0.35},
	"ch1_golden": {"noon": 0.74, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#3E63B4", "h": "#FFC27A", "lh": "#FFD9A4", "g": "#9C8F86",
		"cl": "#FFD2A0", "cd": "#B7A3B4", "cover": 0.30,
		"amb": "#F0C9A2", "amb_e": 0.70, "fog": "#F6C69C", "fog_d": 0.34,
		"sun_l": "#FFBB72", "sun_e": 1.05, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 0.97, "wind": 0.55},
	"ch1_sunset": {"noon": 0.87, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#6B3A34", "h": "#FF9A4E", "lh": "#FFC070", "g": "#7A5F63",
		"cl": "#FFB271", "cd": "#8E6E8E", "cover": 0.30,
		# A warm, strong bounce: the grass and the plaster both take the amber
		# instead of staying a bright noon green under an orange sky.
		"amb": "#FFAE72", "amb_e": 0.84, "fog": "#F6AA78", "fog_d": 0.40,
		"sun_l": "#FF9046", "sun_e": 1.08, "moon_e": 0.0, "stars": 0.05,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.02, "wind": 0.60},
	"ch1_dusk": {"noon": 0.98, "moon": 0.06, "moon_on": 0.55, "sun_on": 0.45,
		"z": "#1C2452", "h": "#E4735F", "lh": "#F2A27C", "g": "#4B4A62",
		"cl": "#F09A80", "cd": "#5C5474", "cover": 0.30,
		"amb": "#9A87A0", "amb_e": 0.52, "fog": "#B8829A", "fog_d": 0.52,
		"sun_l": "#F0734A", "sun_e": 0.55, "moon_e": 0.22, "stars": 0.35,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.06, "wind": 0.45},
	"ch1_night": {"moon": 0.34, "moon_on": 1.0, "sun_on": 0.0,
		"z": "#070E2A", "h": "#1B2A55", "lh": "#26355F", "g": "#111A33",
		"cl": "#59688F", "cd": "#1D2745", "cover": 0.26,
		"amb": "#3D4A78", "amb_e": 0.20, "fog": "#1A2545", "fog_d": 0.58,
		"sun_l": "#9FB4E8", "sun_e": 0.0, "moon_e": 0.24, "stars": 1.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.18, "wind": 0.25},
	"ch1_dawn": {"noon": 0.04, "moon": 0.94, "moon_on": 0.35, "sun_on": 0.75,
		"z": "#4A6FC4", "h": "#FFD2B0", "lh": "#FFE7CE", "g": "#8E9BB0",
		"cl": "#FFE7CE", "cd": "#B9B2CC", "cover": 0.32,
		"amb": "#D9D6DA", "amb_e": 0.60, "fog": "#F2DCCC", "fog_d": 0.36,
		"sun_l": "#FFC79A", "sun_e": 0.78, "moon_e": 0.12, "stars": 0.30,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.8, "exp": 1.0, "wind": 0.30},

	"ch2_morning": {"noon": 0.22, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#3967B2", "h": "#D4E0EA", "lh": "#E6ECF1", "g": "#8DA3B4",
		"cl": "#F2F4F6", "cd": "#9FB0C2", "cover": 0.78,
		"amb": "#DCE4EC", "amb_e": 0.78, "fog": "#C9D6E2", "fog_d": 0.40,
		"sun_l": "#FFF2DA", "sun_e": 0.70, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 0.96, "wind": 0.45},
	"ch2_overcast": {"noon": 0.30, "moon_on": 0.0, "sun_on": 0.85,
		"z": "#46646F", "h": "#AEBEC4", "lh": "#C3CFD2", "g": "#7D8E96",
		"cl": "#DDE5E8", "cd": "#728390", "cover": 0.92,
		"amb": "#C6D2D6", "amb_e": 0.80, "fog": "#BAC7CC", "fog_d": 0.52,
		"sun_l": "#EEF2F2", "sun_e": 0.52, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.10, "storm": 0.0, "wet": 0.25, "flare": 0.0, "exp": 0.98, "wind": 0.60},
	"ch2_rain": {"noon": 0.34, "moon_on": 0.0, "sun_on": 0.70,
		"z": "#3B4E5E", "h": "#8B9CA6", "lh": "#9FAEB6", "g": "#5E6E77",
		"cl": "#B9C6CC", "cd": "#5A6974", "cover": 0.96,
		"amb": "#AEBEC6", "amb_e": 0.78, "fog": "#9CACB4", "fog_d": 0.66,
		"sun_l": "#DFE8EC", "sun_e": 0.40, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.42, "storm": 0.10, "wet": 0.75, "flare": 0.0, "exp": 1.0, "wind": 0.75},
	"ch2_storm": {"noon": 0.42, "moon_on": 0.0, "sun_on": 0.25,
		"z": "#201C38", "h": "#5B5075", "lh": "#6E6288", "g": "#3A3350",
		"cl": "#7A6E9A", "cd": "#2E2745", "cover": 1.0,
		"amb": "#7E74A6", "amb_e": 0.62, "fog": "#6A5F8C", "fog_d": 0.82,
		"sun_l": "#BBA8E0", "sun_e": 0.16, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.85, "storm": 1.0, "wet": 1.0, "flare": 0.0, "exp": 1.10, "wind": 1.0},
	"ch2_breaking": {"noon": 0.62, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#3F5D96", "h": "#FFB86B", "lh": "#FFD2A0", "g": "#8A7C80",
		"cl": "#FFD1A4", "cd": "#6F6B92", "cover": 0.62,
		"amb": "#E5C3A8", "amb_e": 0.68, "fog": "#E7BC96", "fog_d": 0.44,
		"sun_l": "#FFB173", "sun_e": 0.95, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.12, "storm": 0.12, "wet": 0.9, "flare": 0.0, "exp": 1.0, "wind": 0.55},
	"ch2_sunset": {"noon": 0.84, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#6E3A32", "h": "#FF9442", "lh": "#FFB868", "g": "#7A5C60",
		"cl": "#FFAE6A", "cd": "#8B6A8C", "cover": 0.34,
		"amb": "#FFAC74", "amb_e": 0.82, "fog": "#F4A274", "fog_d": 0.42,
		"sun_l": "#FF8A3C", "sun_e": 1.12, "moon_e": 0.0, "stars": 0.04,
		"rain": 0.0, "storm": 0.0, "wet": 0.55, "flare": 0.0, "exp": 1.02, "wind": 0.55},
	"ch2_dusk": {"noon": 0.96, "moon": 0.08, "moon_on": 0.6, "sun_on": 0.5,
		"z": "#1D2554", "h": "#E06C5E", "lh": "#EE9A7A", "g": "#4A4862",
		"cl": "#E89080", "cd": "#574F70", "cover": 0.30,
		"amb": "#95839E", "amb_e": 0.52, "fog": "#B47E9C", "fog_d": 0.52,
		"sun_l": "#EE6B44", "sun_e": 0.55, "moon_e": 0.22, "stars": 0.35,
		"rain": 0.0, "storm": 0.0, "wet": 0.18, "flare": 0.0, "exp": 1.06, "wind": 0.40},
	"ch2_night": {"moon": 0.36, "moon_on": 1.0, "sun_on": 0.0,
		"z": "#070E2A", "h": "#1B2A55", "lh": "#26355F", "g": "#111A33",
		"cl": "#59688F", "cd": "#1D2745", "cover": 0.24,
		"amb": "#3D4A78", "amb_e": 0.20, "fog": "#1A2545", "fog_d": 0.58,
		"sun_l": "#9FB4E8", "sun_e": 0.0, "moon_e": 0.24, "stars": 1.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.18, "wind": 0.25},
	"ch2_fresh_morning": {"noon": 0.14, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#2F7BD8", "h": "#DCF0FA", "lh": "#F1F8FC", "g": "#8FB6C4",
		"cl": "#FFFFFF", "cd": "#D3E2EE", "cover": 0.28,
		"amb": "#E9F0DE", "amb_e": 0.74, "fog": "#E1F1FA", "fog_d": 0.24,
		"sun_l": "#FFE6BE", "sun_e": 0.96, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.85, "exp": 0.94, "wind": 0.30},

	"ch3_heat_haze": {"noon": 0.60, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#4A78BC", "h": "#E7D2B0", "lh": "#EDDCC0", "g": "#9A9682",
		"cl": "#F3EADC", "cd": "#BDAE9C", "cover": 0.36,
		"amb": "#E8DCC0", "amb_e": 0.76, "fog": "#DCC79E", "fog_d": 0.52,
		"sun_l": "#FFDCA8", "sun_e": 1.02, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 0.98, "wind": 0.40},
	"ch3_smoke_afternoon": {"noon": 0.68, "moon_on": 0.0, "sun_on": 0.95,
		"z": "#4C6FA8", "h": "#E0B27A", "lh": "#E6C08C", "g": "#93826B",
		"cl": "#EBD3AE", "cd": "#A8886E", "cover": 0.48,
		"amb": "#DFC09A", "amb_e": 0.74, "fog": "#D0AE80", "fog_d": 0.66,
		"sun_l": "#FFC078", "sun_e": 0.96, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.0, "wind": 0.45},
	"ch3_smoke_evening": {"noon": 0.80, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#3D4F8C", "h": "#E8834A", "lh": "#F0A468", "g": "#7A6358",
		"cl": "#F0A870", "cd": "#7D6472", "cover": 0.46,
		"amb": "#D9A47E", "amb_e": 0.68, "fog": "#DE9E70", "fog_d": 0.60,
		"sun_l": "#FF8340", "sun_e": 1.06, "moon_e": 0.0, "stars": 0.06,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.02, "wind": 0.50},
	"ch3_smoke_sunset": {"noon": 0.90, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#6A392F", "h": "#EE6B32", "lh": "#F79252", "g": "#6A4C50",
		"cl": "#F08750", "cd": "#6B4A64", "cover": 0.40,
		"amb": "#F0A075", "amb_e": 0.74, "fog": "#D8825F", "fog_d": 0.60,
		"sun_l": "#FF6A2C", "sun_e": 1.10, "moon_e": 0.0, "stars": 0.10,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.04, "wind": 0.55},
	"ch3_dusk": {"noon": 0.99, "moon": 0.10, "moon_on": 0.7, "sun_on": 0.35,
		"z": "#1A2046", "h": "#C2604F", "lh": "#D8826A", "g": "#453B52",
		"cl": "#C97C70", "cd": "#4B4160", "cover": 0.34,
		"amb": "#7F6E8A", "amb_e": 0.50, "fog": "#9A6A80", "fog_d": 0.58,
		"sun_l": "#D9623C", "sun_e": 0.42, "moon_e": 0.26, "stars": 0.42,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.08, "wind": 0.38},
	"ch3_night": {"moon": 0.36, "moon_on": 1.0, "sun_on": 0.0,
		"z": "#060C26", "h": "#19254E", "lh": "#243058", "g": "#101830",
		"cl": "#556388", "cd": "#1C2542", "cover": 0.22,
		"amb": "#3B4876", "amb_e": 0.20, "fog": "#192444", "fog_d": 0.56,
		"sun_l": "#9FB4E8", "sun_e": 0.0, "moon_e": 0.24, "stars": 1.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.0, "exp": 1.18, "wind": 0.22},
	"ch3_clean_morning": {"noon": 0.12, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#2270D8", "h": "#D4EEFB", "lh": "#ECF7FD", "g": "#7FB4C8",
		"cl": "#FFFFFF", "cd": "#CFE1EF", "cover": 0.22,
		"amb": "#E6F0DA", "amb_e": 0.76, "fog": "#DCF0FA", "fog_d": 0.22,
		"sun_l": "#FFEBC8", "sun_e": 1.00, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.95, "exp": 0.93, "wind": 0.32},
	"ch3_clear_morning": {"noon": 0.24, "moon_on": 0.0, "sun_on": 1.0,
		"z": "#256FD4", "h": "#CFE8FA", "lh": "#E7F3FB", "g": "#8FB3C4",
		"cl": "#FFFFFF", "cd": "#D2E1EF", "cover": 0.26,
		"amb": "#E8F0DE", "amb_e": 0.76, "fog": "#DBEEF9", "fog_d": 0.24,
		"sun_l": "#FFF2D4", "sun_e": 1.02, "moon_e": 0.0, "stars": 0.0,
		"rain": 0.0, "storm": 0.0, "wet": 0.0, "flare": 0.25, "exp": 0.92, "wind": 0.34},
}

## Short names still used by older calls (SceneFlow.set_sky).
const ALIASES := {
	"day": "ch1_late_morning",
	"dusk": "ch2_dusk",
	"night": "ch1_night",
	"rain": "ch2_rain",
}

const TRANSITION_SLOW := 6.0
const TRANSITION_FAST := 2.0

enum Phase { HOLD, ARC, MIX }

signal flash_emitted(strength: float)

var moment := "ch1_morning"
var _target: Dictionary = {}
var _from: Dictionary = {}
var _phase := Phase.HOLD
var _elapsed := 0.0
var _duration := 1.0
## Tight hold on the arc while a moment changes, so the story reads first.
var _arc_hold := 0.0

var _blend_sun_on := 1.0
var _blend_moon_on := 0.0
var _blend_rain := 0.0
var _blend_storm := 0.0
var _blend_wet := 0.0
var _blend_flare := 0.0
## Line of sight to the sun, refreshed a few times a second: a building, a
## roof or an interior wall between the camera and the sun kills the flare.
var _flare_los := true
var _flare_los_ms := 0
var _blend_stars := 0.0
var _blend_cover := 0.35
var _blend_wind := 0.3

var _day := 0.0
var _night := 0.0

var _env: Environment
var _sky_material: ShaderMaterial
var _sun: DirectionalLight3D
var _moon: DirectionalLight3D
var _rain: GPUParticles3D
var _rain_fill: GPUParticles3D
var _wet_ground: MeshInstance3D
var _wet_material: ShaderMaterial
var _flash_light: OmniLight3D
var _flash_spots: Array[SpotLight3D] = []
var _bolts: Array[Node3D] = []
var _bolt_active := 0
var _bolts_rng := RandomNumberGenerator.new()
var _rain_audio: AudioStreamPlayer
var _breeze_root: Node3D
var _breeze: Node3D
var _breeze_pivot: Node3D
var _flare: Control
var _flare_material: ShaderMaterial
var _flare_layer: CanvasLayer
var _camera: Camera3D

var _flash_value := 0.0
var _flash_wait := 0.0
var _flash_queue: Array[float] = []
var _bolt_timer := 0.0
var _rng := RandomNumberGenerator.new()
var _low_quality := false
var _exterior_visible := true

# ---------------------------------------------------------------------------
# Set-up
# ---------------------------------------------------------------------------

## Builds every atmosphere node under [param parent] (the village world node).
func setup(parent: Node3D, env: Environment, sun: DirectionalLight3D) -> void:
	_rng.seed = 20261208
	_bolts_rng.seed = 20261209
	_env = env
	_sun = sun
	_sky_material = _build_sky()
	_build_environment()
	_moon = _build_moon()
	_build_wet_ground(parent)
	_build_rain(parent)
	_build_flash(parent)
	_build_weather_audio()
	_build_breeze(parent)
	_build_flare()
	var start: Dictionary = _resolve("ch1_morning")
	_apply(start)
	_target = start
	_from = start
	_phase = Phase.HOLD

func _build_sky() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/sky.gdshader")
	return m

func _build_environment() -> void:
	var sky := Sky.new()
	sky.sky_material = _sky_material
	sky.radiance_size = Sky.RADIANCE_SIZE_512
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	_env.sky = sky
	_env.background_mode = Environment.BG_SKY
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 0.92
	_env.tonemap_white = 6.0
	_env.adjustment_enabled = true
	_env.adjustment_brightness = 1.0
	_env.adjustment_contrast = 1.05
	_env.adjustment_saturation = 1.0
	# The morning flare needs a tight bloom to read as light, not paint.
	_env.glow_enabled = true
	_env.glow_intensity = 0.32
	_env.glow_strength = 0.85
	_env.glow_bloom = 0.06
	# Above the brightest sky colour: only the sun and moon discs bloom, so a
	# low sun does not flood the whole dome with white.
	_env.glow_hdr_threshold = 1.10
	_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	_env.ssao_enabled = false
	_env.ssil_enabled = false
	_env.ssr_enabled = false
	_env.sdfgi_enabled = false
	_env.volumetric_fog_enabled = false
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_light_energy = 0.95
	_env.fog_depth_begin = 48.0
	_env.fog_depth_end = 230.0
	_env.fog_aerial_perspective = 0.10
	# A little sky fog softens the horizon; too much turns the whole dome grey
	# and throws away the sunset.
	_env.fog_sky_affect = 0.10
	_env.fog_depth_curve = 1.2

func _build_moon() -> DirectionalLight3D:
	var m := DirectionalLight3D.new()
	m.name = "Moon"
	m.light_color = Color("#B9C8F4")
	m.light_energy = 0.0
	m.shadow_enabled = false
	m.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY
	add_child(m)
	return m

func _build_wet_ground(parent: Node3D) -> void:
	_wet_ground = MeshInstance3D.new()
	_wet_ground.name = "WetGround"
	var plane := PlaneMesh.new()
	plane.size = Vector2(192.0, 110.0)
	plane.subdivide_width = 24
	plane.subdivide_depth = 16
	_wet_ground.mesh = plane
	_wet_material = ShaderMaterial.new()
	_wet_material.shader = load("res://shaders/rain_ground.gdshader")
	_wet_ground.material_override = _wet_material
	_wet_ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_wet_ground.position = Vector3(0.0, 0.055, 0.0)
	_wet_ground.visible = false
	parent.add_child(_wet_ground)

func _build_rain(parent: Node3D) -> void:
	# A compact box around the player: the same particle budget spread over a
	# 44 m field is invisible, while a 14 m field reads as real rain without
	# turning into a white curtain.
	_rain = _make_rain_emitter("Rain", 2100, Vector2(0.040, 0.66), 0.55, 18.0, Color(0.95, 0.98, 1.0, 0.78), 7.0, 1.2)
	parent.add_child(_rain)
	_rain_fill = _make_rain_emitter("RainFar", 1200, Vector2(0.032, 0.48), 0.30, 22.0, Color(0.92, 0.96, 1.0, 0.50), 16.0, 1.6)
	_rain_fill.position = Vector3(0.0, 2.0, 0.0)
	parent.add_child(_rain_fill)

func _make_rain_emitter(node_name: String, amount: int, quad_size: Vector2, alpha: float, speed: float, tint: Color, box: float, life: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = node_name
	p.amount = amount
	p.lifetime = life
	p.visibility_aabb = AABB(Vector3(-box - 8.0, -24.0, -box - 8.0), Vector3(box * 2.0 + 16.0, 40.0, box * 2.0 + 16.0))
	p.emitting = false
	p.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(box, 1, box)
	pm.direction = Vector3(0.10, -1.0, 0.04)
	pm.spread = 2.5
	pm.initial_velocity_min = speed * 0.85
	pm.initial_velocity_max = speed * 1.15
	pm.gravity = Vector3(0.0, -6.0, 0.0)
	pm.scale_min = 0.85
	pm.scale_max = 1.15
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = quad_size
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = Style.texture("rain_streak.png")
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	# Rain must never paint over the UI or swallow the scene in a wall of
	# streaks; a thin, mostly transparent streak reads as weather.
	m.disable_receive_shadows = true
	q.material = m
	p.draw_pass_1 = q
	return p

func _build_flash(parent: Node3D) -> void:
	_flash_light = OmniLight3D.new()
	_flash_light.name = "LightningFlash"
	_flash_light.light_color = Color("#C9A8FF")
	_flash_light.light_energy = 0.0
	_flash_light.omni_range = 90.0
	_flash_light.shadow_enabled = false
	_flash_light.visible = false
	parent.add_child(_flash_light)
	_build_bolts(parent)
	for i in 2:
		var s := SpotLight3D.new()
		s.name = "LightningBoltLight_%d" % i
		s.light_color = Color("#B98CFF")
		s.light_energy = 0.0
		s.spot_range = 120.0
		s.spot_angle = 35.0
		s.shadow_enabled = false
		s.visible = false
		parent.add_child(s)
		_flash_spots.append(s)

## Visible bolts. Each is a billboard ribbon rebuilt into a fresh zigzag on
## every strike, with a bright core inside a wide purple glow.
func _build_bolts(parent: Node3D) -> void:
	var core_shader := load("res://shaders/lightning_bolt.gdshader") as Shader
	for i in 3:
		var bolt := Node3D.new()
		bolt.name = "LightningBolt_%d" % i
		bolt.visible = false
		parent.add_child(bolt)
		for layer in 2:
			var mi := MeshInstance3D.new()
			mi.name = "BoltCore" if layer == 0 else "BoltGlow"
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var mat := ShaderMaterial.new()
			mat.shader = core_shader
			# Mixed, not additive: over the lit storm sky an additive bolt washes
			# out to white, so the ribbon carries its own purple albedo and the
			# shader fades it at the edges and tips instead.
			mat.set_shader_parameter("core_color", Color("#EAD9FF") if layer == 0 else Color("#8B4DFF"))
			mat.set_shader_parameter("intensity", 1.0 if layer == 0 else 0.85)
			mat.set_shader_parameter("glow", 1.15 if layer == 0 else 1.0)
			# A narrow ribbon is only a couple of pixels wide, so a wide soft
			# edge would feather the whole bolt out of existence.
			mat.set_shader_parameter("edge_softness", 0.12 if layer == 0 else 0.75)
			mi.material_override = mat
			bolt.add_child(mi)
		_bolts.append(bolt)

## Ribbon of triangles along a jagged path. Width tapers toward the ground.
func _bolt_mesh(height: float, width: float, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var tol := rng.randf_range(2.2, 4.2)
	var steps := 18
	var pts: Array[Vector2] = []
	var x := 0.0
	for i in steps + 1:
		var t := float(i) / float(steps)
		# Alternating kicks with a random size give the classic forked zigzag;
		# a smooth sine just reads as a bent wire.
		var kick := rng.randf_range(0.35, 1.0) * tol
		if i % 2 == 0:
			kick = -kick
		x += kick * 0.55
		x = clampf(x, -tol * 2.2, tol * 2.2)
		x *= 0.86
		pts.append(Vector2(x, -height * t))
	# One fork near the middle, because a single line reads as a wire.
	var fork_at := rng.randi_range(5, 10)
	var fork := Vector2(pts[fork_at].x + rng.randf_range(-1.0, 1.0) * (6.0 + tol), pts[fork_at].y - height * 0.24)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var last := pts.size() - 1
	for i in pts.size():
		var w := width * lerpf(1.0, 0.35, float(i) / float(last))
		var p := pts[i]
		verts.append(Vector3(p.x - w, p.y, 0.0))
		verts.append(Vector3(p.x + w, p.y, 0.0))
		var v := float(i) / float(last)
		uvs.append(Vector2(0.0, v))
		uvs.append(Vector2(1.0, v))
		if i < last:
			var b := i * 2
			indices.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	# Fork: a narrow ribbon from the kink down and out.
	var fw := width * 0.42
	var base := verts.size()
	verts.append(Vector3(pts[fork_at].x - fw, pts[fork_at].y, 0.0))
	verts.append(Vector3(fork.x + fw * 0.3, fork.y, 0.0))
	verts.append(Vector3(fork.x - fw * 0.3, fork.y, 0.0))
	uvs.append(Vector2(0.0, float(fork_at) / float(last)))
	uvs.append(Vector2(1.0, 0.98))
	uvs.append(Vector2(0.0, 1.0))
	indices.append_array([base, base + 1, base + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

## Rain needs its own bed: the chapters own the ambience player, so the
## shower fades in and out on a private looping player wired to the same bus.
func _build_weather_audio() -> void:
	_rain_audio = AudioStreamPlayer.new()
	_rain_audio.name = "RainAmbience"
	_rain_audio.bus = "Ambience"
	_rain_audio.stream = AudioManager.stream("ambience_rain")
	_rain_audio.volume_db = -60.0
	add_child(_rain_audio)

func _build_breeze(parent: Node3D) -> void:
	_breeze_root = Node3D.new()
	_breeze_root.name = "Breeze"
	parent.add_child(_breeze_root)
	# Two pivot levels: the outer one leans the whole scene, the inner one
	# sways at a second frequency, so nothing moves in a straight line.
	_breeze = Node3D.new()
	_breeze.name = "BreezeLean"
	_breeze_root.add_child(_breeze)
	_breeze_pivot = Node3D.new()
	_breeze_pivot.name = "BreezeSway"
	_breeze.add_child(_breeze_pivot)

## The layer is parented to the atmosphere itself, not to the tree root: a
## root-parented CanvasLayer outlives the scene that made it, and a reloaded
## world used to leave a frozen flare painted over the classroom.
func _build_flare() -> void:
	_flare_layer = CanvasLayer.new()
	_flare_layer.name = "SunFlare"
	_flare_layer.layer = 3
	# A ColorRect, not a bare Control: only a node that actually draws runs its
	# canvas_item material, and the flare is entirely shader-drawn.
	var flare := ColorRect.new()
	_flare = flare
	_flare.name = "Flare"
	flare.color = Color(1, 1, 1, 1)
	_flare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flare.anchor_right = 1.0
	_flare.anchor_bottom = 1.0
	_flare.visible = false
	_flare_material = ShaderMaterial.new()
	_flare_material.shader = load("res://shaders/sun_flare.gdshader")
	_flare.material = _flare_material
	_flare_layer.add_child(_flare)
	add_child(_flare_layer)

func _exit_tree() -> void:
	if _flare_layer != null and is_instance_valid(_flare_layer):
		_flare_layer.queue_free()
		_flare_layer = null

# ---------------------------------------------------------------------------
# Story API
# ---------------------------------------------------------------------------

## Interiors hide weather, lightning and the wet ground; the exterior brings
## them back for whatever moment the story is currently holding.
func set_exterior_visible(value: bool) -> void:
	_exterior_visible = value
	if value:
		_weather_apply()
	else:
		for node in [_rain, _rain_fill, _wet_ground, _flash_light]:
			if node != null:
				node.visible = false
		for s in _flash_spots:
			s.visible = false
		for b in _bolts:
			b.visible = false
		if _flare != null:
			_flare.visible = false

## Current breeze weight (0 = still, 1 = storm wind). The builder uses it to
## speed up the painted clouds.
func wind() -> float:
	return _blend_wind

func has_moment(id: String) -> bool:
	return MOMENTS.has(id) or ALIASES.has(id)

## Starts a blend towards [param id]. A story time jump uses the slow minutes-
## long arc; a quick mood change keeps the sun where it is and only repaints.
func set_moment(id: String, seconds: float = -1.0, arc_minutes: float = -1.0) -> void:
	var resolved_id := id
	if ALIASES.has(resolved_id):
		resolved_id = String(ALIASES[resolved_id])
	if not MOMENTS.has(resolved_id):
		push_warning("Atmosphere: unknown moment " + id)
		return
	var next: Dictionary = MOMENTS[resolved_id]
	if seconds == 0.0:
		# Instant cut: used by the screenshot harness and by a chapter restore
		# that must not animate a sky the player never saw.
		moment = resolved_id
		_target = next
		_from = next
		_phase = Phase.HOLD
		_apply(next)
		return
	var dur := seconds
	if dur < 0.0:
		dur = TRANSITION_FAST if _is_same_sky_as_current(next) else TRANSITION_SLOW
	moment = resolved_id
	_from = _capture()
	_target = next
	_phase = Phase.ARC
	_elapsed = 0.0
	_duration = maxf(0.05, dur)
	_arc_hold = 0.0
	var minutes := arc_minutes
	if minutes < 0.0:
		minutes = 180.0 if _target_noon_is_later(next) else 40.0
	_arc_hold = maxf(0.0, minutes)

## Sun flare --------------------------------------------------------------
func set_low_quality(value: bool) -> void:
	_low_quality = value
	if _sun != null:
		_sun.shadow_enabled = value == false
	if _low_quality:
		_rain_fill.emitting = false
		for s in _flash_spots:
			s.visible = false

# ---------------------------------------------------------------------------
# Frame update
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	_camera = get_viewport().get_camera_3d()
	if _phase != Phase.HOLD:
		_advance(delta)
	_breeze_tick(delta)
	_weather_tick(delta)
	_flare_tick()

func _advance(delta: float) -> void:
	_elapsed = minf(_elapsed + delta, _duration)
	var t := _elapsed / _duration
	var k := smoothstep(0.0, 1.0, t)
	if _arc_hold > 0.0:
		# Story time jump: the arc itself is the star, the paint breathes in
		# afterwards, so a two-hour skip reads as the sun crossing the sky.
		var arc_t := smoothstep(0.0, 1.0, minf(1.0, t / 0.75))
		_apply_arc(_from, _target, arc_t)
		_apply_paint(_from, _target, smoothstep(0.55, 1.0, t))
	else:
		_apply_arc(_from, _target, k)
		_apply_paint(_from, _target, k)
	if t >= 1.0:
		_phase = Phase.HOLD
		_apply(_target)

func _capture() -> Dictionary:
	return {
		"noon": _day,
		"moon": _night,
		"sun_on": _blend_sun_on,
		"moon_on": _blend_moon_on,
		"z": _sky_material.get_shader_parameter("zenith_color"),
		"h": _sky_material.get_shader_parameter("horizon_color"),
		"lh": _sky_material.get_shader_parameter("lower_horizon_color"),
		"g": _sky_material.get_shader_parameter("ground_color"),
		"cl": _sky_material.get_shader_parameter("cloud_light"),
		"cd": _sky_material.get_shader_parameter("cloud_dark"),
		"cover": _blend_cover,
		"amb": _env.ambient_light_color,
		"amb_e": _env.ambient_light_energy,
		"fog": _env.fog_light_color,
		"fog_d": _env.fog_density,
		"sun_l": _sun.light_color,
		"sun_e": _sun.light_energy,
		"moon_e": _moon.light_energy,
		"stars": _blend_stars,
		"rain": _blend_rain,
		"storm": _blend_storm,
		"wet": _blend_wet,
		"flare": _blend_flare,
		"exp": _env.tonemap_exposure,
		"wind": _blend_wind,
	}

func _apply(m: Dictionary) -> void:
	_apply_arc(m, m, 1.0)
	_apply_paint(m, m, 1.0)

func _apply_arc(a: Dictionary, b: Dictionary, k: float) -> void:
	_day = lerpf(_num(a, "noon"), _num(b, "noon"), k)
	_night = lerpf(_num(a, "moon"), _num(b, "moon"), k)
	_blend_sun_on = lerpf(_num(a, "sun_on"), _num(b, "sun_on"), k)
	_blend_moon_on = lerpf(_num(a, "moon_on"), _num(b, "moon_on"), k)
	_place_light(_sun, _day)
	_place_light(_moon, _night)
	var sun_up := clampf(sin(_day * PI) * 2.2, 0.0, 1.0)
	var moon_up := clampf(sin(_night * PI) * 2.2, 0.0, 1.0)
	_sun.visible = _blend_sun_on > 0.001 and sun_up > 0.001
	_moon.visible = _blend_moon_on > 0.001 and moon_up > 0.001

## Puts a directional light on the shared arc. Fraction 0 = rise (screen
## left), 0.5 = overhead, 1 = set (screen right). The lights point at the
## origin of the arc, so their -Z axis holds the light direction the sky
## shader uses for its discs.
func _place_light(light: DirectionalLight3D, fraction: float) -> void:
	if light == null:
		return
	var dir := arc_direction(fraction)
	var pos := dir * SKY_RADIUS
	# DirectionalLight3D shines along its own -Z, so the basis must point -Z
	# back at the sky position. That keeps LIGHT0_DIRECTION in the sky shader
	# equal to the same direction, and the painted disc lands on the light.
	var up := Vector3.UP if absf(dir.y) < 0.98 else Vector3.FORWARD
	var basis := Basis.looking_at(-dir, up)
	light.transform = Transform3D(basis, pos)

## Unit direction to the arc body at [param fraction]: 0 = rise (left of the
## north view), 0.5 = overhead, 1 = set (right of the north view).
static func arc_direction(fraction: float) -> Vector3:
	var f := clampf(fraction, 0.0, 1.0)
	var az := deg_to_rad(ARC_AZ_START + ARC_AZ_SWEEP * f)
	var el := deg_to_rad(ARC_ELEVATION_PEAK * sin(f * PI))
	var flat := cos(el)
	return Vector3(sin(az) * flat, sin(el), -cos(az) * flat)

func _apply_paint(a: Dictionary, b: Dictionary, k: float) -> void:
	_sky_material.set_shader_parameter("zenith_color", _col(a, b, "z", k))
	_sky_material.set_shader_parameter("horizon_color", _col(a, b, "h", k))
	_sky_material.set_shader_parameter("lower_horizon_color", _col(a, b, "lh", k))
	_sky_material.set_shader_parameter("ground_color", _col(a, b, "g", k))
	_sky_material.set_shader_parameter("cloud_light", _col(a, b, "cl", k))
	_sky_material.set_shader_parameter("cloud_dark", _col(a, b, "cd", k))
	_blend_cover = lerpf(_num(a, "cover"), _num(b, "cover"), k)
	_sky_material.set_shader_parameter("cloud_cover", _blend_cover)
	_sky_material.set_shader_parameter("sun_visible", _blend_sun_on * clampf(sin(_day * PI) * 3.0, 0.0, 1.0))
	_sky_material.set_shader_parameter("moon_visible", _blend_moon_on * clampf(sin(_night * PI) * 3.0, 0.0, 1.0))
	var sun_tint := _col(a, b, "sun_l", k)
	_sky_material.set_shader_parameter("sun_color", sun_tint.lerp(Color.WHITE, 0.30))
	_sky_material.set_shader_parameter("sun_glow_color", sun_tint)
	_sky_material.set_shader_parameter("moon_color", Color("#EAF0FF"))
	_blend_stars = lerpf(_num(a, "stars"), _num(b, "stars"), k)
	_sky_material.set_shader_parameter("star_visibility", _blend_stars)
	_blend_storm = lerpf(_num(a, "storm"), _num(b, "storm"), k)
	_sky_material.set_shader_parameter("flash_color", Color("#B58CFF").lerp(Color("#E6D2FF"), _blend_storm))

	_env.ambient_light_color = _col(a, b, "amb", k)
	_env.ambient_light_energy = lerpf(_num(a, "amb_e"), _num(b, "amb_e"), k)
	_env.fog_light_color = _col(a, b, "fog", k)
	_env.fog_density = lerpf(_num(a, "fog_d"), _num(b, "fog_d"), k)
	_env.tonemap_exposure = lerpf(_num(a, "exp"), _num(b, "exp"), k)
	# Storms desaturate the village without turning it grey mush.
	_env.adjustment_saturation = lerpf(1.0, 0.74, _blend_storm)
	_env.adjustment_contrast = lerpf(1.05, 1.12, _blend_storm)
	_sun.light_color = _col(a, b, "sun_l", k)
	_sun.light_energy = lerpf(_num(a, "sun_e"), _num(b, "sun_e"), k)
	_moon.light_energy = lerpf(_num(a, "moon_e"), _num(b, "moon_e"), k)
	_blend_rain = lerpf(_num(a, "rain"), _num(b, "rain"), k)
	_blend_wet = lerpf(_num(a, "wet"), _num(b, "wet"), k)
	_blend_flare = lerpf(_num(a, "flare"), _num(b, "flare"), k)
	_blend_wind = lerpf(_num(a, "wind"), _num(b, "wind"), k)
	_weather_apply()

func _weather_apply() -> void:
	var rain_on := _blend_rain > 0.01 and _exterior_visible
	if _rain != null:
		_rain.emitting = rain_on
		_rain.amount_ratio = clampf(_blend_rain, 0.0, 1.0)
		_rain.visible = rain_on
	if _rain_fill != null:
		var fill_on := rain_on and _blend_rain > 0.35 and not _low_quality
		_rain_fill.emitting = fill_on
		_rain_fill.amount_ratio = clampf((_blend_rain - 0.3) / 0.7, 0.0, 1.0)
		_rain_fill.visible = fill_on
	if _wet_ground != null:
		_wet_ground.visible = _blend_wet > 0.01 and _exterior_visible
		_wet_material.set_shader_parameter("rain_amount", _blend_wet)
	if _sun != null:
		var shadows := not _low_quality and _blend_sun_on > 0.3 and _blend_rain < 0.35 and _exterior_visible
		_sun.shadow_enabled = shadows
	if _rain_audio != null:
		var rain_level := clampf(_blend_rain, 0.0, 1.0)
		# Fade the bed with the shower instead of switching it, so a drizzle
		# creeping in never announces itself with a click.
		_rain_audio.volume_db = lerpf(-48.0, -9.0, rain_level)
		if rain_on:
			if not _rain_audio.playing:
				_rain_audio.play()
		elif _rain_audio.playing and _blend_rain <= 0.01:
			_rain_audio.stop()

func _breeze_tick(delta: float) -> void:
	if _breeze == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var w := _blend_wind
	_breeze.rotation = Vector3(0.0, 0.0, sin(t * 0.37) * 0.0035 * w)
	_breeze_pivot.rotation = Vector3(sin(t * 0.23 + 1.7) * 0.0022 * w, 0.0, cos(t * 0.31) * 0.0022 * w)

func _weather_tick(delta: float) -> void:
	# Interiors keep the storm: the bolt and the rain are hidden outside the
	# windows, but the sky flash still paints them and the thunder still
	# arrives. Only the outdoor-only bits below are skipped.
	var interior := not _exterior_visible
	if interior and _flash_light != null and _flash_light.visible:
		_flash_light.visible = false
	# Lightning: one bolt every few seconds near the storm peak, each felt as
	# a purple flash plus a rumble.
	if _blend_storm > 0.55:
		_bolt_timer -= delta * _blend_storm
		if _bolt_timer <= 0.0:
			_bolt_timer = _rng.randf_range(3.2, 6.4)
			strike()
	if not _flash_queue.is_empty():
		_flash_wait -= delta
		if _flash_wait <= 0.0:
			_flash_value = _flash_queue.pop_front()
			_flash_wait = 0.10 if _flash_value < 0.5 else 0.08
	else:
		_flash_value = maxf(0.0, _flash_value - delta * 2.6)
	var flash := clampf(_flash_value, 0.0, 1.5)
	for b in _bolts:
		if b.visible:
			b.visible = flash > 0.12 and not interior
	if _sky_material != null:
		_sky_material.set_shader_parameter("flash", flash)
	if interior:
		return
	if _flash_light != null:
		_flash_light.visible = flash > 0.01
		_flash_light.light_energy = flash * 5.5
		move_flash_light()
	for s in _flash_spots:
		s.light_energy = flash * 9.0
		s.visible = flash > 0.01
	# Move the rain volume with the player so the shower never runs out.
	if _rain != null and _rain.visible:
		var p := _follow_point()
		_rain.global_position = Vector3(p.x, p.y + 12.0, p.z)
		_rain_fill.global_position = Vector3(p.x, p.y + 16.0, p.z)

## Purple lightning bolts on the horizon, alternating left/right of the road.
func strike(strength: float = 1.0) -> void:
	var target := _follow_point()
	var side := 1.0 if _rng.randf() > 0.5 else -1.0
	var t := Time.get_ticks_msec() / 1000.0
	# Kept inside the default camera's cone: a bolt the player never sees is
	# just an expensive flash.
	var place := target + Vector3(side * _rng.randf_range(8.0, 34.0), 0.0, _rng.randf_range(-100.0, -72.0))
	for i in _flash_spots.size():
		var s := _flash_spots[i]
		s.global_position = place + Vector3((float(i) - 0.5) * 34.0, 40.0, _rng.randf_range(-12.0, 12.0))
		s.look_at(place, Vector3.UP)
	_show_bolt(place)
	# A strike is a short strobe: bright, dimmer, bright again, fade.
	_flash_queue.clear()
	_flash_queue.append(1.0 * strength)
	_flash_queue.append(0.7)
	_flash_queue.append(1.0 * strength)
	_flash_queue.append(0.55)
	_flash_queue.append(0.25)
	_flash_wait = 0.0
	flash_emitted.emit(strength)
	var delay := _rng.randf_range(0.7, 1.9)
	var tree := get_tree()
	if tree != null:
		tree.create_timer(delay).timeout.connect(_thunder, CONNECT_ONE_SHOT)
		if _rng.randf() > 0.45:
			tree.create_timer(delay + _rng.randf_range(0.35, 0.9)).timeout.connect(_thunder_distant, CONNECT_ONE_SHOT)

## Puts one bolt in the sky at [param place], rebuilt with a new zigzag so no
## two strikes look alike, and turns the node to face the camera.
func _show_bolt(place: Vector3) -> void:
	if _bolts.is_empty() or _low_quality:
		return
	_bolt_active = (_bolt_active + 1) % _bolts.size()
	var bolt := _bolts[_bolt_active]
	var cam := _camera
	var toward := (place - cam.global_position) if cam != null else Vector3.FORWARD
	toward.y = 0.0
	if toward.length_squared() < 0.01:
		toward = Vector3.FORWARD
	# The ribbon hangs from the cloud at node height down to the ground. Kept
	# under the frame height at its distance, so the whole bolt is seen.
	var height := 26.0
	bolt.global_position = Vector3(place.x, height, place.z)
	bolt.global_rotation = Vector3(0.0, atan2(toward.x, toward.z), 0.0)
	var meshes := bolt.get_children()
	if meshes.size() < 2:
		return
	# Same seed for both layers, so the glow wraps exactly around the core.
	var shape := _bolts_rng.randi()
	(meshes[0] as MeshInstance3D).mesh = _bolt_mesh(height, 1.15, shape)
	(meshes[1] as MeshInstance3D).mesh = _bolt_mesh(height, 7.00, shape)
	for b in _bolts:
		b.visible = b == bolt

func _thunder() -> void:
	AudioManager.play_sfx("sfx_thunder.wav", -3.0, _rng.randf_range(0.88, 1.08))

func _thunder_distant() -> void:
	AudioManager.play_sfx("sfx_thunder_distant.wav", -11.0, _rng.randf_range(0.82, 1.05))

func move_flash_light() -> void:
	if _flash_light == null:
		return
	var p := _follow_point()
	_flash_light.global_position = Vector3(p.x, p.y + 18.0, p.z)

func _follow_point() -> Vector3:
	if _camera != null:
		return _camera.global_position
	var p := get_tree().get_first_node_in_group("player") as Node3D
	return p.global_position if p != null else Vector3.ZERO

# ---------------------------------------------------------------------------
# Morning flare
# ---------------------------------------------------------------------------

func _flare_tick() -> void:
	if _flare == null or _flare_material == null:
		return
	var amount := _blend_flare
	var cam := _camera
	if amount <= 0.01 or cam == null or _low_quality or not _exterior_visible:
		_flare.visible = false
		return
	var forward := -cam.global_transform.basis.z
	# The sky shader draws the sun from the light's direction, so the flare has
	# to aim the same way: a directional light's node position is not the sun.
	var to_sun := _sun.global_transform.basis.z.normalized()
	var facing := forward.dot(to_sun)
	# Only the low morning sun flares: once it climbs toward noon the flare
	# fades out by itself, exactly as the brief asks.
	var height := clampf(to_sun.y / 0.55, 0.0, 1.0)
	var low := 1.0 - smoothstep(0.15, 0.85, height)
	var aim := smoothstep(0.15, 0.75, facing)
	var strength := amount * low * aim
	if strength <= 0.02:
		_flare.visible = false
		return
	# Occlusion: the flare must sit on the sun, not shine through a roof. The
	# probe is throttled, since it costs a physics query per frame otherwise.
	var now_ms := Time.get_ticks_msec()
	if now_ms - _flare_los_ms > 90:
		_flare_los_ms = now_ms
		_flare_los = _sun_in_view(cam, to_sun)
	if not _flare_los:
		_flare.visible = false
		return
	var p := cam.unproject_position(cam.global_position + to_sun * 600.0)
	var size := _flare.size
	if size.x < 4.0 or size.y < 4.0:
		size = get_viewport().get_visible_rect().size
	if size.x < 4.0 or size.y < 4.0:
		return
	var uv := Vector2(p.x / size.x, p.y / size.y)
	# The flare never paints across the middle of the road: it fades out when
	# the sun is behind the player's back or far off to the side.
	var offscreen := maxf(absf(uv.x - 0.5) - 0.5, absf(uv.y - 0.5) - 0.5)
	strength *= 1.0 - smoothstep(0.0, 0.12, offscreen)
	if strength <= 0.02:
		_flare.visible = false
		return
	_flare.visible = true
	_flare_material.set_shader_parameter("intensity", strength)
	_flare_material.set_shader_parameter("sun_uv", uv)
	_flare_material.set_shader_parameter("aspect", size.x / maxf(size.y, 1.0))
	_flare_material.set_shader_parameter("wheel_rotation", 0.27 + Time.get_ticks_msec() * 0.00002)
	_flare_material.set_shader_parameter("core_color", _sky_material.get_shader_parameter("sun_color"))

## True when nothing solid stands between the camera and the sun. The player
## capsule is skipped, otherwise the rig's own body would block every shot.
func _sun_in_view(cam: Camera3D, to_sun: Vector3) -> bool:
	var world := cam.get_world_3d()
	if world == null:
		return true
	var space := world.direct_space_state
	if space == null:
		return true
	var from := cam.global_position
	var query := PhysicsRayQueryParameters3D.create(from, from + to_sun * 140.0, 0x00000003)
	query.collide_with_areas = false
	var player := get_tree().get_first_node_in_group("player")
	if player is CollisionObject3D and is_instance_valid(player):
		query.exclude = [(player as CollisionObject3D).get_rid()]
	return space.intersect_ray(query).is_empty()

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _resolve(id: String) -> Dictionary:
	var key := String(ALIASES.get(id, id))
	return MOMENTS.get(key, MOMENTS["ch1_morning"])

func _is_same_sky_as_current(next: Dictionary) -> bool:
	return absf(_num(next, "noon") - _day) < 0.08 and absf(_num(next, "rain") - _blend_rain) < 0.2

func _target_noon_is_later(next: Dictionary) -> bool:
	return _num(next, "noon") >= _day

func _num(d: Dictionary, key: String, fallback: float = 0.0) -> float:
	return float(d.get(key, fallback))

func _col(a: Dictionary, b: Dictionary, key: String, k: float, fallback := false) -> Color:
	var default_col := Color.WHITE if fallback else Color.BLACK
	var col_a := _as_color(a.get(key, default_col))
	var col_b := _as_color(b.get(key, default_col))
	return col_a.lerp(col_b, clampf(k, 0.0, 1.0))

func _as_color(value: Variant) -> Color:
	if value is Color:
		return value
	if value is String:
		return Color(value)
	return Color.BLACK

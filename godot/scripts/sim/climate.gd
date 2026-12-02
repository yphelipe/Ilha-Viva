extends RefCounted
## Deterministic Blue Ridge climate. Native port of Campo 20 us_world.weather.
## NOAA NCEI USW00003812 normals 1991-2020 (Asheville); anomalies are synthetic.
const STATION_TEMP_F=[38.7,42.1,48.4,57.0,64.8,71.8,75.1,74.0,68.3,57.9,47.8,41.4]
const STATION_PRECIP_IN=[4.13,3.46,3.80,4.17,4.13,4.79,4.67,5.04,4.13,3.37,3.72,4.18]
const WET_DAYS=[10.5,9.8,11.9,10.6,11.5,13.4,13.9,13.1,9.2,7.8,8.8,10.0]
const MONTH_DAYS=[31,28,31,30,31,30,31,31,30,31,30,31]
const LATITUDE=35.4319
const STATION_ELEVATION_M=645.3
const CELL_M=10.0
const SEASONS=["Primavera","Verão","Outono","Inverno"]
const MONTHS=["jan","fev","mar","abr","mai","jun","jul","ago","set","out","nov","dez"]
const U32=0xFFFFFFFF

static func temp_c(m: int) -> float:
	return (STATION_TEMP_F[m]-32.0)*5.0/9.0

static func precip_mm(m: int) -> float:
	return STATION_PRECIP_IN[m]*25.4

static func annual_rain_mm() -> float:
	var total=0.0
	for m in range(12):
		total+=precip_mm(m)
	return total

## Math.imul on unsigned 32-bit operands. GDScript int64 wraps; low bits stay exact.
static func imul(a: int,b: int) -> int:
	return ((a&U32)*(b&U32))&U32

static func hash01(seed: int,x: int,y: int) -> float:
	var n: int=(seed^imul(x+1,374761393)^imul(y+1,668265263))&U32
	n=imul(n^(n>>13),1274126177)
	return float((n^(n>>16))&U32)/4294967296.0

static func daylight_hours(day: int,latitude: float=LATITUDE) -> float:
	var declination=0.409*sin(2.0*PI*float(posmod(day,365)+1)/365.0-1.39)
	var cosine=-tan(latitude*PI/180.0)*tan(declination)
	return 24.0/PI*acos(maxf(-1.0,minf(1.0,cosine)))

static func month_of(day: int) -> Array:
	var d: int=posmod(day,365)
	var m: int=0
	while d>=MONTH_DAYS[m]:
		d-=MONTH_DAYS[m]
		m+=1
	return [m,d]

static func weather(day: int,seed: int) -> Dictionary:
	var md: Array=month_of(day)
	var m: int=md[0]
	var probability: float=WET_DAYS[m]/MONTH_DAYS[m]
	var rain: float=0.0
	if hash01(seed,day,1)<probability:
		rain=precip_mm(m)/WET_DAYS[m]*(0.3+1.4*hash01(seed,day,2))
	var hours=daylight_hours(day)
	return {"tempC":temp_c(m)+(hash01(seed,day,3)-0.5)*14.0,"light":hours/24.0,"daylightHours":hours,"rainMm":rain,"month":m}

## M15: ondas de frio persistentes no inverno (dez-fev). A estação meteorológica fornece só a média mensal e o ruído diário é independente, então nunca há "frio duradouro";
## o gelo de rios e lagos depende da DURAÇÃO do frio. Em janelas de 11 dias do inverno, com probabilidade ~0,5, ocorre uma onda de 5-9 dias de -4 a -10 °C (perfil suave).
static func cold_snap(day: int,seed: int) -> float:
	var doy: int=posmod(day,365)
	var shifted: int=posmod(doy+31,365)          # 0 = 1 dez
	if shifted>=90:
		return 0.0
	var year: int=int(floor(float(day)/365.0))
	var w: int=shifted/11
	var pos: int=shifted%11
	if hash01(seed,year*100+w,77)>=0.5:
		return 0.0
	var length: int=5+int(floor(hash01(seed,year*100+w,78)*5.0))
	var start: int=int(floor(hash01(seed,year*100+w,79)*float(11-length+1)))
	if pos<start or pos>=start+length:
		return 0.0
	var amp: float=4.0+6.0*hash01(seed,year*100+w,80)
	return -amp*sin(PI*(float(pos-start)+0.5)/float(length))

static func season_index(month: int) -> int:
	if month<2 or month==11:
		return 3
	if month<5:
		return 0
	if month<8:
		return 1
	return 2

## Sun elevation proxy in [-1,1] for a minute of the day; 0 at sunrise/sunset.
static func sun_height(day: int,minute: float) -> float:
	var hours=daylight_hours(day)
	var noon=12.0*60.0
	var half=hours*30.0
	var t=(minute-noon)/maxf(half,1.0)
	if absf(t)<=1.0:
		return cos(t*PI*0.5)
	var night_half=(1440.0-2.0*half)*0.5
	var beyond=(absf(minute-noon)-half)/maxf(night_half,1.0)
	return -sin(clampf(beyond,0.0,1.0)*PI*0.5)

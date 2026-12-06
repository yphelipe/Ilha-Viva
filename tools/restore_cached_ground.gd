extends SceneTree
## Recover only the four approved base-ground images from the verified APK's
## imported textures. No art is generated, and existing PNGs are never replaced.
## godot --headless --path godot -s <repo>/tools/restore_cached_ground.gd --
##   [--destination-dir=<folder>] [--output-dir=<manifest-folder>]
const EXPECTED_SIZE=Vector2i(1536,784)
var errors: Array=[]
var records: Array=[]

func _initialize() -> void:
	run.call_deferred()

func fail(message: String) -> void:
	errors.append(message)
	push_error("PF41_GROUND_CACHE: "+message)

func rgba_hash(image: Image) -> String:
	var context: HashingContext=HashingContext.new()
	if context.start(HashingContext.HASH_SHA256)!=OK: return ""
	if context.update(image.get_data())!=OK: return ""
	return context.finish().hex_encode()

func rgba_image(image: Image) -> Image:
	if image==null or image.is_empty(): return null
	if image.is_compressed() and image.decompress()!=OK: return null
	image.convert(Image.FORMAT_RGBA8)
	return image

func ensure_directory(path: String) -> bool:
	if FileAccess.file_exists(path):
		fail("destination is a file: "+path)
		return false
	if DirAccess.make_dir_recursive_absolute(path)!=OK:
		fail("cannot create directory: "+path)
		return false
	return true

func recover(season: int,destination: String) -> void:
	var filename: String="ground_orig_s%d.png" % season
	var resource: String="res://data/"+filename
	var texture=ResourceLoader.load(resource,"Texture2D")
	if not texture is Texture2D:
		fail("missing imported texture: "+resource)
		return
	var source: Image=rgba_image(texture.get_image())
	if source==null or source.get_size()!=EXPECTED_SIZE:
		fail("invalid source image or size: "+resource)
		return
	var source_hash: String=rgba_hash(source)
	if source_hash=="":
		fail("cannot hash source RGBA pixels: "+resource)
		return
	var target: String=destination.path_join(filename)
	var action: String="unchanged"
	var verified_hash: String=""
	if FileAccess.file_exists(target):
		var existing: Image=rgba_image(Image.load_from_file(target))
		verified_hash=rgba_hash(existing) if existing!=null else ""
		if existing==null or existing.get_size()!=EXPECTED_SIZE or verified_hash!=source_hash:
			fail("existing PNG differs; refusing to overwrite: "+target)
			return
	else:
		var temporary: String=target+".pf41-"+str(OS.get_process_id())+".png"
		if FileAccess.file_exists(temporary) or DirAccess.dir_exists_absolute(temporary):
			fail("temporary output already exists: "+temporary)
			return
		if source.save_png(temporary)!=OK:
			if FileAccess.file_exists(temporary): DirAccess.remove_absolute(temporary)
			fail("cannot save recovered PNG: "+temporary)
			return
		var roundtrip: Image=rgba_image(Image.load_from_file(temporary))
		verified_hash=rgba_hash(roundtrip) if roundtrip!=null else ""
		if roundtrip==null or roundtrip.get_size()!=EXPECTED_SIZE or verified_hash!=source_hash:
			DirAccess.remove_absolute(temporary)
			fail("PNG roundtrip changed RGBA pixels: "+resource)
			return
		# Do not replace a source file that appeared after the initial check.
		if FileAccess.file_exists(target) or DirAccess.dir_exists_absolute(target):
			DirAccess.remove_absolute(temporary)
			fail("destination appeared during recovery: "+target)
			return
		if DirAccess.rename_absolute(temporary,target)!=OK:
			DirAccess.remove_absolute(temporary)
			fail("cannot finalize recovered PNG: "+target)
			return
		action="created"
	records.append({"season":season,"source_resource":resource,"destination":target,"width":EXPECTED_SIZE.x,"height":EXPECTED_SIZE.y,"rgba_sha256":source_hash,"roundtrip_rgba_sha256":verified_hash,"png_sha256":FileAccess.get_sha256(target),"action":action})

func run() -> void:
	var destination: String=ProjectSettings.globalize_path("res://data")
	var output: String=""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--destination-dir="): destination=ProjectSettings.globalize_path(arg.trim_prefix("--destination-dir="))
		elif arg.begins_with("--output-dir="): output=ProjectSettings.globalize_path(arg.trim_prefix("--output-dir="))
	if destination=="": fail("empty destination directory")
	elif ensure_directory(destination):
		for season in range(4): recover(season,destination)
	if records.size()!=4 and errors.is_empty(): fail("incomplete four-season recovery")
	var report: Dictionary={"engine":Engine.get_version_info().string,"source":"verified_apk_import_cache","operation":"lossless_RGBA_recovery","existing_pngs_replaced":false,"records":records,"errors":errors,"passed":errors.is_empty() and records.size()==4}
	if output!="" and ensure_directory(output):
		var file=FileAccess.open(output.path_join("pf41_ground_cache.json"),FileAccess.WRITE)
		if file==null: fail("cannot open manifest")
		else:
			file.store_string(JSON.stringify(report,"\t")+"\n")
			file.flush()
			if file.get_error()!=OK: fail("cannot write manifest")
			file.close()
	report.passed=errors.is_empty() and records.size()==4
	print("PF41_GROUND_CACHE ",JSON.stringify(report))
	if report.passed: print("PF41_GROUND_CACHE_OK")
	quit(0 if report.passed else 23)

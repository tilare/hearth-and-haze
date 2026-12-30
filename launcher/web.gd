extends RefCounted
## Fetches files over the web. Blocks, so it is called on a thread. Follows the detours GitHub sends
## one on, and can ask for a part of a file only.

const AGENT: String = "User-Agent: HearthAndHazeLauncher"
## Seconds without a single byte before a connection counts as dead.
const PATIENCE: float = 20.0
const DETOURS: int = 5

## Set from another thread to break off.
var stopped: bool = false


## The bytes at an address, or a part of them. Keys: ok, code (0 without any answer), body.
## "arrived" is told how many bytes came with every piece.
func fetch(address: String, from: int = 0, length: int = -1, arrived: Callable = Callable()) -> Dictionary:
	for detour: int in DETOURS + 1:
		var answer: Dictionary = _ask(address, from, length, arrived)
		if not answer.has("detour"):
			return answer
		# Never from a safe address to an unsafe one.
		if address.begins_with("https://") and not str(answer.detour).begins_with("https://"):
			break
		address = answer.detour
	return _nothing()


func _ask(address: String, from: int, length: int, arrived: Callable) -> Dictionary:
	var safe: bool = address.begins_with("https://")
	if not safe and not address.begins_with("http://"):
		return _nothing()
	var rest: String = address.get_slice("://", 1)
	var cut: int = rest.find("/")
	if cut == -1:
		return _nothing()
	var host: String = rest.left(cut)
	var port: int = 443 if safe else 80
	if host.contains(":"):
		port = host.get_slice(":", 1).to_int()
		host = host.get_slice(":", 0)
	var client: HTTPClient = HTTPClient.new()
	client.read_chunk_size = 262144
	if client.connect_to_host(host, port, TLSOptions.client() if safe else null) != OK:
		return _nothing()
	if not _wait(client, [HTTPClient.STATUS_RESOLVING, HTTPClient.STATUS_CONNECTING]) \
			or client.get_status() != HTTPClient.STATUS_CONNECTED:
		return _nothing()
	var headers: PackedStringArray = [AGENT, "Accept: */*"]
	if length > 0:
		headers.append("Range: bytes=%d-%d" % [from, from + length - 1])
	if client.request(HTTPClient.METHOD_GET, rest.substr(cut), headers) != OK:
		return _nothing()
	if not _wait(client, [HTTPClient.STATUS_REQUESTING]) or not client.has_response():
		return _nothing()
	var code: int = client.get_response_code()
	if code in [301, 302, 303, 307, 308]:
		var there: String = _header(client, "location")
		return _nothing(code) if there.is_empty() else {detour = there}
	if code != (206 if length > 0 else 200):
		return _nothing(code)
	var body: PackedByteArray = []
	var expected: int = client.get_response_body_length()
	var heard: int = Time.get_ticks_msec()
	while client.get_status() == HTTPClient.STATUS_BODY:
		if stopped or client.poll() != OK:
			return _nothing()
		var piece: PackedByteArray = client.read_response_body_chunk()
		if piece.is_empty():
			if Time.get_ticks_msec() - heard > PATIENCE * 1000.0:
				return _nothing()
			OS.delay_msec(2)
			continue
		heard = Time.get_ticks_msec()
		body.append_array(piece)
		if arrived.is_valid():
			arrived.call(piece.size())
	if length > 0 and body.size() != length or expected >= 0 and body.size() != expected:
		return _nothing()
	return {ok = true, code = code, body = body}


## Waits until the connection is past these stages.
func _wait(client: HTTPClient, stages: Array[HTTPClient.Status]) -> bool:
	var began: int = Time.get_ticks_msec()
	while client.get_status() in stages:
		if stopped or client.poll() != OK or Time.get_ticks_msec() - began > PATIENCE * 1000.0:
			return false
		OS.delay_msec(5)
	return true


static func _header(client: HTTPClient, name: String) -> String:
	for line: String in client.get_response_headers():
		if line.to_lower().begins_with(name + ":"):
			return line.substr(name.length() + 1).strip_edges()
	return ""


static func _nothing(code: int = 0) -> Dictionary:
	return {ok = false, code = code, body = PackedByteArray()}

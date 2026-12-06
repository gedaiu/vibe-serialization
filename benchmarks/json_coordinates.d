/+ dub.sdl:
	name "json_coordinates"
	dependency "vibe-serialization" path="../"
+/
// dub run --single benchmarks/json_coordinates.d -b release --compiler=ldc2 -- [geometry.geojson ...]
module json_coordinates;

import core.memory : GC;
import std.array : replicate;
import std.datetime.stopwatch : AutoStart, StopWatch;
import std.file : readText;
import std.stdio : writefln;
import vibe.data.json : parseJsonString;

void measure(string name, string document)
{
	const iterations = document.length > 100_000 ? 10 : 200;
	size_t sink;
	foreach (_; 0 .. 3) sink += parseJsonString(document).length;
	GC.collect();
	auto timer = StopWatch(AutoStart.yes);
	foreach (_; 0 .. iterations) sink += parseJsonString(document).length;
	auto elapsed = timer.peek.total!"nsecs";
	writefln("%s: %.3f ms/parse (%s parses, checksum %s)", name,
		cast(double)elapsed / iterations / 1_000_000, iterations, sink);
}

void main(string[] args)
{
	if (args.length == 1) {
		enum point = "[-8.72851017499994,51.72316820400005]";
		measure("LineString, 10000 points", `{"type":"LineString","coordinates":[`
			~ (point ~ ",").replicate(9999) ~ point ~ "]}");
	} else foreach (path; args[1 .. $]) measure(path, readText(path));
}

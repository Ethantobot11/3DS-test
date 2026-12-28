package citro;

import haxe.Json;
import sys.FileSystem;
import sys.io.File;

/**
 * Wii U save system. Stores save data on the SD card at
 * fs:/vol/external01/Deltarune/save.json.
 */
class CitroSave {
	public static var basePath:String = "fs:/vol/external01/Deltarune/";

	public var data:Dynamic = {};

	public function new() {
		try {
			final dir = haxe.io.Path.directory(basePath);
			if (dir != null && dir != "") ensureDir(dir);
			if (FileSystem.exists(basePath)) {
				// directory exists
			} else {
				FileSystem.createDirectory(basePath);
			}
			loadSaveData();
		} catch (e:Dynamic) {
			trace("Error: Failed to init save: " + e);
		}
	}

	static function ensureDir(path:String):Bool {
		if (path == null || path == "") return false;
		try {
			if (sys.FileSystem.exists(path)) return true;
			final parent = haxe.io.Path.directory(path);
			if (parent != null && parent != "" && parent != path) ensureDir(parent);
			sys.FileSystem.createDirectory(path);
			return true;
		} catch (e:Dynamic) {
			return false;
		}
	}

	private function loadSaveData():Void {
		var savePath = basePath + "save.json";
		if (FileSystem.exists(savePath)) {
			try {
				data = Json.parse(File.getContent(savePath));
			} catch (error) {
				trace('Failed to parse save.json, deleting corrupted file.');
				FileSystem.deleteFile(savePath);
				data = {};
			}
		}
	}

	public function flush():Bool {
		try {
			var savePath = basePath + "save.json";
			File.saveContent(savePath, Json.stringify(data));
			return true;
		} catch(e) {
			trace('Failed to flush save data: ' + e);
			return false;
		}
	}

	public function delete(alsoResetData:Bool = true):Bool {
		if (alsoResetData) data = {};
		try {
			var savePath = basePath + "save.json";
			if (FileSystem.exists(savePath)) {
				FileSystem.deleteFile(savePath);
			}
			return true;
		} catch(_) {
			return false;
		}
	}
}

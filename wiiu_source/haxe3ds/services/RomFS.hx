package haxe3ds.services;

/**
 * Wii U RomFS shim - no-op on Wii U (assets come from WUHB content via fs:/vol/content/).
 */
class RomFS {
	public static function init():Void {}
}
